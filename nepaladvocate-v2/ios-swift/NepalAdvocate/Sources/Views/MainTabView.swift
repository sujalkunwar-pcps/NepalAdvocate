import SwiftUI

public struct MainTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTab: Int = 0

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        TabView(selection: $selectedTab) {
            DashboardView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            LawyersView()
                .tabItem {
                    Label("Lawyers", systemImage: "person.2.fill")
                }
                .tag(1)

            AiChatView()
                .tabItem {
                    Label("Legal AI", systemImage: "sparkles")
                }
                .tag(2)

            DocumentsView()
                .tabItem {
                    Label("Vault", systemImage: "doc.text.fill")
                }
                .tag(3)

            ConsultationsView()
                .tabItem {
                    Label("Bookings", systemImage: "calendar")
                }
                .tag(4)
        }
        .tint(colors.primary)
    }
}
