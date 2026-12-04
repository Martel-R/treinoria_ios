import SwiftUI

@main
struct TreinorIAApp: App {
    @StateObject private var sessionManager = SessionManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if !sessionManager.isAuthenticated {
                    LoginView()
                } else if !sessionManager.isBiometricUnlocked {
                    BiometricLockView()
                } else {
                    MainTabView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
