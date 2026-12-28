import SwiftUI

public struct DashboardView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @Binding var selectedTab: Int

    @State private var dashboard: DashboardData?
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    public init(selectedTab: Binding<Int>) {
        self._selectedTab = selectedTab
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let activeUser = dashboard?.user ?? authManager.currentUser

        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.spacingMD) {
                    // Header Greeting + Profile Link
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Namaste, \(activeUser?.firstName ?? "Advocate")")
                                .font(.title2.bold())
                                .foregroundColor(colors.textPrimary)

                            HStack(spacing: 8) {
                                let isLawyer = activeUser?.isLawyer ?? false
                                Text(isLawyer ? "ADVOCATE" : "CLIENT")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(isLawyer ? colors.roleBadgeLawyerBg : colors.roleBadgeClientBg)
                                    .foregroundColor(isLawyer ? colors.roleBadgeLawyerText : colors.roleBadgeClientText)
                                    .cornerRadius(AppTheme.cornerRadiusPill)

                                if activeUser?.isEmailVerified == true {
                                    Label("Verified", systemImage: "checkmark.seal.fill")
                                        .font(.caption.weight(.medium))
                                        .foregroundColor(colors.success)
                                }
                            }
                        }

                        Spacer()

                        NavigationLink {
                            ProfileView()
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [colors.gradientStart, colors.gradientEnd],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 44, height: 44)
                                Text(activeUser?.initials ?? "NA")
                                    .font(.subheadline.bold())
                                    .foregroundColor(colors.textInverse)
                            }
                        }
                    }

                    // Hero Legal AI Card
                    Button {
                        selectedTab = 2
                    } label: {
                        HStack(spacing: 14) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 6) {
                                    Image(systemName: "sparkles")
                                    Text("NepalAdvocate AI")
                                        .font(.caption.bold())
                                }
                                .foregroundColor(colors.textInverse.opacity(0.9))

                                Text("Instant Nepal Law Guidance")
                                    .font(.headline.bold())
                                    .foregroundColor(colors.textInverse)

                                Text("Ask in English, नेपाली, or Romanized Nepali — backed by Muluki Samhita & Acts.")
                                    .font(.caption)
                                    .foregroundColor(colors.textInverse.opacity(0.85))
                                    .multilineTextAlignment(.leading)
                            }

                            Spacer()

                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title)
                                .foregroundColor(colors.textInverse)
                        }
                        .padding(18)
                        .background(
                            LinearGradient(
                                colors: [colors.gradientStart, colors.gradientEnd],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .cornerRadius(AppTheme.cornerRadiusCard)
                        .shadow(color: colors.primary.opacity(0.22), radius: 12, y: 6)
                    }

                    if let errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(colors.warning)
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(colors.textPrimary)
                            Spacer()
                        }
                        .padding(12)
                        .background(colors.warningSoft)
                        .cornerRadius(AppTheme.cornerRadiusButton)
                    }

                    // Stats 2x2 Grid
                    if let stats = dashboard?.stats {
                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                            spacing: 12
                        ) {
                            StatCard(
                                title: "Total Bookings",
                                value: "\(stats.totalAppointments)",
                                icon: "calendar.badge.clock",
                                tint: colors.primary
                            )
                            StatCard(
                                title: "Active Cases",
                                value: "\(stats.activeCases)",
                                icon: "briefcase.fill",
                                tint: colors.success
                            )
                            StatCard(
                                title: "Saved Docs",
                                value: "\(stats.savedDocuments)",
                                icon: "doc.text.fill",
                                tint: colors.accent
                            )
                            StatCard(
                                title: activeUser?.isLawyer == true ? "Earnings (NPR)" : "Consult Hours",
                                value: activeUser?.isLawyer == true
                                    ? "\(Int(stats.totalEarnings ?? 0))"
                                    : "\(stats.consultationHours)h",
                                icon: activeUser?.isLawyer == true ? "banknote.fill" : "clock.fill",
                                tint: colors.warning
                            )
                        }
                    } else if isLoading {
                        ProgressView("Loading dashboard...")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                    }

                    // Quick Actions
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Actions")
                            .font(.headline)
                            .foregroundColor(colors.textPrimary)

                        HStack(spacing: 10) {
                            QuickActionTile(title: "Find Lawyer", icon: "magnifyingglass", tint: colors.primary) {
                                selectedTab = 1
                            }
                            QuickActionTile(title: "Ask AI", icon: "sparkles", tint: colors.accent) {
                                selectedTab = 2
                            }
                            QuickActionTile(title: "Vault", icon: "folder.fill", tint: colors.success) {
                                selectedTab = 3
                            }
                            QuickActionTile(title: "Bookings", icon: "calendar", tint: colors.warning) {
                                selectedTab = 4
                            }
                        }
                    }

                    // Upcoming Appointments
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Upcoming Consultations")
                                .font(.headline)
                                .foregroundColor(colors.textPrimary)
                            Spacer()
                            Button("See All") {
                                selectedTab = 4
                            }
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(colors.accent)
                        }

                        let appointments = dashboard?.upcomingAppointments ?? []
                        if appointments.isEmpty {
                            DashboardEmptyCard(
                                icon: "calendar.badge.plus",
                                title: "No upcoming consultations",
                                subtitle: "Browse verified advocates to book your next session."
                            )
                        } else {
                            ForEach(appointments.prefix(3)) { item in
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(colors.primarySoft)
                                            .frame(width: 44, height: 44)
                                        Image(systemName: "video.fill")
                                            .foregroundColor(colors.primary)
                                    }

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(activeUser?.isLawyer == true ? item.clientName : item.lawyerName)
                                            .font(.subheadline.bold())
                                            .foregroundColor(colors.textPrimary)
                                        Text("\(item.date) • \(item.timeSlot)")
                                            .font(.caption)
                                            .foregroundColor(colors.textSecondary)
                                    }

                                    Spacer()

                                    Text(item.status.uppercased())
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(colors.primarySoft)
                                        .foregroundColor(colors.primary)
                                        .cornerRadius(AppTheme.cornerRadiusPill)
                                }
                                .padding(14)
                                .background(colors.cardBackground)
                                .cornerRadius(AppTheme.cornerRadiusCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                                        .stroke(colors.cardBorder, lineWidth: 1)
                                )
                            }
                        }
                    }

                    // Recommended Lawyers
                    if let lawyers = dashboard?.recommendedLawyers, !lawyers.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Recommended Advocates")
                                    .font(.headline)
                                    .foregroundColor(colors.textPrimary)
                                Spacer()
                                Button("Explore") {
                                    selectedTab = 1
                                }
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(colors.accent)
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(lawyers.prefix(5)) { lawyer in
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Text(lawyer.name)
                                                    .font(.subheadline.bold())
                                                    .foregroundColor(colors.textPrimary)
                                                    .lineLimit(1)
                                                if lawyer.isVerified {
                                                    Image(systemName: "checkmark.seal.fill")
                                                        .font(.caption)
                                                        .foregroundColor(colors.success)
                                                }
                                            }
                                            Text(lawyer.specialization)
                                                .font(.caption)
                                                .foregroundColor(colors.textSecondary)
                                                .lineLimit(1)
                                            HStack {
                                                Label(String(format: "%.1f", lawyer.rating), systemImage: "star.fill")
                                                    .font(.caption2.bold())
                                                    .foregroundColor(colors.warning)
                                                Spacer()
                                                Text("NPR \(Int(lawyer.hourlyRate))/hr")
                                                    .font(.caption2.bold())
                                                    .foregroundColor(colors.primary)
                                            }
                                        }
                                        .padding(14)
                                        .frame(width: 210)
                                        .background(colors.cardBackground)
                                        .cornerRadius(AppTheme.cornerRadiusCard)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                                                .stroke(colors.cardBorder, lineWidth: 1)
                                        )
                                    }
                                }
                            }
                        }
                    }

                    // Recent Documents
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Recent Documents")
                                .font(.headline)
                                .foregroundColor(colors.textPrimary)
                            Spacer()
                            Button("Vault") {
                                selectedTab = 3
                            }
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(colors.accent)
                        }

                        let docs = dashboard?.recentDocuments ?? []
                        if docs.isEmpty {
                            DashboardEmptyCard(
                                icon: "doc.badge.plus",
                                title: "No documents in your vault",
                                subtitle: "Create or browse Nepal legal templates in the Vault tab."
                            )
                        } else {
                            ForEach(docs.prefix(3)) { doc in
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.text.fill")
                                        .font(.title3)
                                        .foregroundColor(colors.accent)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(doc.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(colors.textPrimary)
                                            .lineLimit(1)
                                        Text("\(doc.category) • \(doc.fileSize)")
                                            .font(.caption)
                                            .foregroundColor(colors.textSecondary)
                                    }
                                    Spacer()
                                    Text(doc.status)
                                        .font(.caption2.bold())
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(colors.successSoft)
                                        .foregroundColor(colors.success)
                                        .cornerRadius(AppTheme.cornerRadiusPill)
                                }
                                .padding(14)
                                .background(colors.cardBackground)
                                .cornerRadius(AppTheme.cornerRadiusCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                                        .stroke(colors.cardBorder, lineWidth: 1)
                                )
                            }
                        }
                    }
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .refreshable {
                await loadDashboard()
            }
            .task {
                await loadDashboard()
            }
        }
    }

    private func loadDashboard() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.getDashboard()
            dashboard = response.data
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct StatCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.subheadline.bold())
                    .foregroundColor(tint)
                    .padding(8)
                    .background(tint.opacity(0.12))
                    .cornerRadius(10)
                Spacer()
            }
            Text(value)
                .font(.title2.bold())
                .foregroundColor(colors.textPrimary)
            Text(title)
                .font(.caption)
                .foregroundColor(colors.textSecondary)
        }
        .padding(14)
        .background(colors.cardBackground)
        .cornerRadius(AppTheme.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct QuickActionTile: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundColor(tint)
                    .frame(width: 40, height: 40)
                    .background(tint.opacity(0.12))
                    .cornerRadius(12)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(colors.cardBackground)
            .cornerRadius(AppTheme.cornerRadiusButton)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                    .stroke(colors.cardBorder, lineWidth: 1)
            )
        }
    }
}

private struct DashboardEmptyCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(colors.textMuted)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(colors.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .background(colors.cardBackground)
        .cornerRadius(AppTheme.cornerRadiusCard)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}
