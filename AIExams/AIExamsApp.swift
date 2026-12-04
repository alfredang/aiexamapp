import SwiftUI

@main
struct AIExamsApp: App {
    @StateObject private var session = SessionStore()
    @StateObject private var launcher = ExamLauncher()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .lockOverlay()
                .tint(Theme.primary)
                .environmentObject(session)
                .environmentObject(launcher)
                .fullScreenCover(item: $launcher.active, onDismiss: { launcher.closed() }) { route in
                    AttemptFlowView(attemptId: route.id, showResults: route.showResults)
                        .lockOverlay()
                        .environmentObject(session)
                        .environmentObject(launcher)
                }
                .alert("Couldn't start the exam", isPresented: Binding(get: { launcher.errorMessage != nil }, set: { if !$0 { launcher.errorMessage = nil } })) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(launcher.errorMessage ?? "")
                }
                #if DEBUG
                .task { await ScreenshotAutomation.run(session: session, launcher: launcher) }
                #endif
                .onOpenURL { url in
                    Task {
                        if await session.handleLink(url) {
                            launcher.active = nil
                            launcher.closed() // reload My Exams for the account just signed in
                        }
                    }
                }
                .alert("Couldn't sign you in", isPresented: Binding(get: { session.linkError != nil }, set: { if !$0 { session.linkError = nil } })) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(session.linkError ?? "")
                }
                .onChange(of: scenePhase) { _, phase in session.scenePhaseChanged(to: phase) }
                .onChange(of: session.isSignedIn) { _, signedIn in
                    if !signedIn { launcher.active = nil }
                }
        }
    }
}
