import Foundation
import LocalAuthentication

/// How long a sign-in lasts on this device, chosen by the user (Account → Security,
/// or on the sign-in screen). Counted from sign-in, or from the moment it is changed.
/// The server token itself lasts 30 days, so 30 days is the longest choice.
enum SessionLength: Int, CaseIterable, Identifiable {
    case oneDay = 1
    case threeDays = 3
    case sevenDays = 7
    case thirtyDays = 30

    static let `default`: SessionLength = .thirtyDays

    var id: Int { rawValue }
    var label: String { rawValue == 1 ? "1 day" : "\(rawValue) days" }
}

/// Pure timing rules for the session and the Face ID lock (unit-tested).
enum SessionPolicy {
    /// The app locks again only after this long in the background, so a quick
    /// switch to another app (or Safari for the privacy policy) doesn't ask again.
    static let relockAfter: TimeInterval = 30

    static func expiry(start: Date, length: SessionLength, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: length.rawValue, to: start)
            ?? start.addingTimeInterval(TimeInterval(length.rawValue) * 86_400)
    }

    static func isExpired(start: Date, length: SessionLength, now: Date = .now) -> Bool {
        now >= expiry(start: start, length: length)
    }

    static func shouldRelock(backgroundedAt: Date, now: Date = .now) -> Bool {
        now.timeIntervalSince(backgroundedAt) >= relockAfter
    }
}

/// Face ID / Touch ID / Optic ID, with the device passcode as fallback.
enum Biometrics {
    enum Kind { case faceID, touchID, opticID, none }

    /// The enrolled biometry, or `.none` when there is none to use.
    static var kind: Kind {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else { return .none }
        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        case .opticID: return .opticID
        default: return .none
        }
    }

    static var isAvailable: Bool { kind != .none }

    /// "Face ID", "Touch ID", "Optic ID", or "Passcode" when no biometry is enrolled.
    static var name: String {
        switch kind {
        case .faceID: "Face ID"
        case .touchID: "Touch ID"
        case .opticID: "Optic ID"
        case .none: "Passcode"
        }
    }

    static var symbol: String {
        switch kind {
        case .faceID: "faceid"
        case .touchID: "touchid"
        case .opticID: "opticid"
        case .none: "lock"
        }
    }

    /// Face ID (or Touch ID / Optic ID), falling back to the device passcode.
    static func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else { return false }
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }
}
