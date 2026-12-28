import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

public struct MainTabView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: Int = 0

    public init() {
        #if canImport(UIKit)
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        #endif
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        TabView(selection: $selectedTab) {
            if authManager.currentUser?.isAdmin == true {
                AdminDashboardView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Overview", systemImage: selectedTab == 0 ? "square.grid.2x2.fill" : "square.grid.2x2")
                    }
                    .tag(0)

                AdminVerificationsView()
                    .tabItem {
                        Label("Verify", systemImage: selectedTab == 1 ? "checkmark.shield.fill" : "checkmark.shield")
                    }
                    .tag(1)

                AdminUsersView()
                    .tabItem {
                        Label("Users", systemImage: selectedTab == 2 ? "person.3.fill" : "person.3")
                    }
                    .tag(2)

                AdminAppointmentsView()
                    .tabItem {
                        Label("Bookings", systemImage: selectedTab == 3 ? "calendar.badge.clock" : "calendar")
                    }
                    .tag(3)

                AdminProfileTabView()
                    .tabItem {
                        Label("Profile", systemImage: selectedTab == 4 ? "person.crop.circle.fill" : "person.crop.circle")
                    }
                    .tag(4)
            } else {
                DashboardView(selectedTab: $selectedTab)
                    .tabItem {
                        Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
                    }
                    .tag(0)

                if authManager.currentUser?.isLawyer == true {
                    LawyerMessagesView()
                        .tabItem {
                            Label("Messages", systemImage: selectedTab == 1 ? "bubble.left.and.bubble.right.fill" : "bubble.left.and.bubble.right")
                        }
                        .tag(1)
                } else {
                    LawyersView()
                        .tabItem {
                            Label("Advocates", systemImage: selectedTab == 1 ? "person.2.fill" : "person.2")
                        }
                        .tag(1)
                }

                AiChatView()
                    .tabItem {
                        Label("Legal AI", systemImage: "sparkles")
                    }
                    .tag(2)

                DocumentsView()
                    .tabItem {
                        Label("Vault", systemImage: selectedTab == 3 ? "folder.fill" : "folder")
                    }
                    .tag(3)

                ConsultationsView()
                    .tabItem {
                        Label("Bookings", systemImage: selectedTab == 4 ? "calendar.badge.clock" : "calendar")
                    }
                    .tag(4)
            }
        }
        .tint(colors.primary)
        .animation(.easeInOut(duration: 0.18), value: selectedTab)
    }
}
