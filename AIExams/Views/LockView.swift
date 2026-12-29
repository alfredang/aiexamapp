import SwiftUI

/// Covers the app while it is locked (Face ID unlock is on and the app was just
/// opened, or came back after 30 s or more in the background). Asks for Face ID
/// as soon as it appears; the button asks again; Sign out is always available.
struct LockView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image("LogoMark")
                .resizable()
                .frame(width: 72, height: 72)
                .accessibilityHidden(true)
            Text("TIA Exams is locked")
                .font(.title2.weight(.bold))
                .foregroundStyle(Theme.ink)
            if let email = session.user?.email {
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(Theme.mutedInk)
            }
            Button {
                Task { await session.unlock() }
            } label: {
                Label("Unlock with \(Biometrics.name)", systemImage: Biometrics.symbol)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.top, 12)
            Spacer()
            Button("Sign out") { session.signOut() }
                .frame(minHeight: 44)
        }
        .padding(24)
        .frame(maxWidth: 420)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .task { await session.unlock() }
    }
}

/// Puts `LockView` over a screen while the session is locked. Applied to the root
/// and to the full-screen exam cover, so the lock is above everything.
struct LockOverlay: ViewModifier {
    @EnvironmentObject private var session: SessionStore

    func body(content: Content) -> some View {
        content
            .accessibilityHidden(session.isLocked)
            .overlay {
                if session.isLocked {
                    LockView().transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.2), value: session.isLocked)
    }
}

extension View {
    func lockOverlay() -> some View { modifier(LockOverlay()) }
}
