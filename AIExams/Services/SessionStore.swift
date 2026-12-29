import Foundation
import SwiftUI

/// Single source of auth truth. The token lives in the Keychain; the user
/// profile (non-secret) in UserDefaults. Tokens from 1.2 and earlier were
/// stored in UserDefaults and are migrated on first launch.
///
/// Also owns the device's sign-in preferences (1.8): how long a sign-in lasts
/// (`sessionLength`, default 30 days) and whether opening the app needs Face ID
/// (`biometricUnlock`, off until the user turns it on).
@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var token: String?
    @Published private(set) var user: User?

    /// True while the Face ID lock screen covers the app.
    @Published private(set) var isLocked = false
    /// Asks once, after the first sign-in on a device with Face ID, whether to turn it on.
    @Published var offerBiometrics = false

    @Published var sessionLength: SessionLength {
        didSet {
            guard sessionLength != oldValue else { return }
            defaults.set(sessionLength.rawValue, forKey: Self.lengthKey)
            if isSignedIn { setSessionStart(.now) } // a change counts from now
        }
    }

    @Published private(set) var biometricUnlock: Bool {
        didSet { defaults.set(biometricUnlock, forKey: Self.unlockKey) }
    }

    @Published private(set) var sessionStart: Date?

    private let tokenKey = "ai-exams-token"
    private let userKey = "ai-exams-user"
    private let sessionStartKey = "ai-exams-session-start"
    private static let lengthKey = "ai-exams-session-length-days"
    private static let unlockKey = "ai-exams-biometric-unlock"
    private let biometricOfferedKey = "ai-exams-biometric-offered"
    private let defaults = UserDefaults.standard

    private var backgroundedAt: Date?
    private var isAuthenticating = false

    var isSignedIn: Bool { token != nil }

    /// When this device's sign-in ends, per the chosen length.
    var sessionExpiry: Date? {
        sessionStart.map { SessionPolicy.expiry(start: $0, length: sessionLength) }
    }

    var api: APIClient {
        APIClient(tokenProvider: { [weak self] in self?.token })
    }

    init() {
        let defaults = UserDefaults.standard
        if Self.isUITesting { defaults.removeObject(forKey: Self.lengthKey) }
        sessionLength = SessionLength(rawValue: defaults.integer(forKey: Self.lengthKey)) ?? .default
        biometricUnlock = defaults.bool(forKey: Self.unlockKey)
        if let legacy = defaults.string(forKey: tokenKey) {
            Keychain.write(legacy, for: tokenKey)
            defaults.removeObject(forKey: tokenKey)
        }
        token = Keychain.read(tokenKey)
        if let data = defaults.data(forKey: userKey) {
            user = try? JSONDecoder().decode(User.self, from: data)
        }
        if token == nil { user = nil }
        sessionStart = defaults.object(forKey: sessionStartKey) as? Date
        if token != nil && sessionStart == nil {
            setSessionStart(.now) // signed in before 1.8: start the clock now
        }
        if !enforceExpiry() && isSignedIn && biometricUnlock && !Self.isUITesting {
            isLocked = true
        }
    }

    func signIn(_ response: AuthResponse) {
        Keychain.write(response.token, for: tokenKey)
        token = response.token
        user = response.user
        if let data = try? JSONEncoder().encode(response.user) {
            defaults.set(data, forKey: userKey)
        }
        setSessionStart(.now)
        isLocked = false
        if !biometricUnlock && !defaults.bool(forKey: biometricOfferedKey) && Biometrics.isAvailable && !Self.suppressOffer {
            defaults.set(true, forKey: biometricOfferedKey)
            offerBiometrics = true
        }
    }

    func signOut() {
        Keychain.delete(tokenKey)
        defaults.removeObject(forKey: userKey)
        defaults.removeObject(forKey: sessionStartKey)
        token = nil
        user = nil
        sessionStart = nil
        isLocked = false
        offerBiometrics = false
    }

    // MARK: Session length and Face ID lock

    /// Called on every scene-phase change: ends an expired session and re-locks
    /// after `SessionPolicy.relockAfter` in the background.
    func scenePhaseChanged(to phase: ScenePhase) {
        switch phase {
        case .background:
            if backgroundedAt == nil { backgroundedAt = .now }
        case .active:
            defer { backgroundedAt = nil }
            if enforceExpiry() { return }
            if isSignedIn && biometricUnlock, let since = backgroundedAt,
               SessionPolicy.shouldRelock(backgroundedAt: since) {
                isLocked = true
            }
        default:
            break
        }
    }

    /// Face ID (or the passcode) to open the app.
    func unlock() async {
        guard isLocked, !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        if await Biometrics.authenticate(reason: "Confirm it's you to open your practice exams") {
            isLocked = false
        }
    }

    /// Turning Face ID on needs one successful check first; turning it off does not.
    func setBiometricUnlock(_ on: Bool) async {
        offerBiometrics = false
        defaults.set(true, forKey: biometricOfferedKey)
        guard on else { biometricUnlock = false; return }
        guard !isAuthenticating else { return }
        isAuthenticating = true
        defer { isAuthenticating = false }
        if await Biometrics.authenticate(reason: "Turn on \(Biometrics.name) to open TIA Exams") {
            biometricUnlock = true
        }
    }

    /// Signs out when the chosen session length has passed. Returns true if it did.
    @discardableResult
    private func enforceExpiry() -> Bool {
        guard isSignedIn, let start = sessionStart,
              SessionPolicy.isExpired(start: start, length: sessionLength) else { return false }
        signOut()
        return true
    }

    private func setSessionStart(_ date: Date) {
        sessionStart = date
        defaults.set(date, forKey: sessionStartKey)
    }

    /// UI tests and screenshot runs drive the app without a person to look at the camera.
    private static var isUITesting: Bool { ProcessInfo.processInfo.arguments.contains("-ui-testing") }
    private static var suppressOffer: Bool {
        #if DEBUG
        if ProcessInfo.processInfo.environment["SHOT_ROUTE"] != nil { return true }
        #endif
        return isUITesting
    }

    /// Set when an aiexams://signin link could not sign in; shown as an alert.
    @Published var linkError: String?

    /// The TC LMS app opens aiexams://signin?ticket=<one-time ticket> ("Open Practice Exam"), so the
    /// learner lands here signed in as the LMS account, replacing any other account signed in on
    /// this device. Returns true when the session changed. Other aiexams:// links just open the app.
    func handleLink(_ url: URL) async -> Bool {
        guard url.scheme == "aiexams", url.host == "signin",
              let ticket = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "ticket" })?.value,
              !ticket.isEmpty else { return false }
        do {
            let response = try await api.redeemTicket(ticket)
            signIn(response)
            return true
        } catch {
            linkError = error.localizedDescription
            return false
        }
    }

    /// Signs out when the server says the token is no longer valid.
    func handle(_ error: Error) -> String {
        if case APIError.unauthorized = error { signOut() }
        if case APIError.missingToken = error { signOut() }
        return error.localizedDescription
    }
}
