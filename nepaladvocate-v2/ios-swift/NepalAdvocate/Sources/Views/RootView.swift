import SwiftUI

public struct RootView: View {
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        Group {
            if authManager.isAuthenticated {
                MainTabView()
                    .transition(.opacity)
            } else if let pendingEmail = authManager.pendingVerificationEmail, !pendingEmail.isEmpty {
                NavigationStack {
                    OTPVerificationView(email: pendingEmail, purpose: "registration")
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                NavigationStack {
                    LoginView()
                }
                .transition(.opacity)
            }
        }
        .background(colors.background.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: authManager.isAuthenticated)
        .animation(.easeInOut(duration: 0.25), value: authManager.pendingVerificationEmail)
        .task {
            if authManager.isAuthenticated {
                await authManager.refreshUser()
            }
        }
    }
}
