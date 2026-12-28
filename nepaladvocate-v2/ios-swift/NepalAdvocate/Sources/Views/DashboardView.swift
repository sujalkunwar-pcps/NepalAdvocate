import SwiftUI

public struct DashboardView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @Binding var selectedTab: Int

    @State private var dashboard: DashboardData?
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var selectedLawyerForBooking: LawyerItem?
    @State private var previewDocument: DocumentItem?

    public init(selectedTab: Binding<Int>) {
        self._selectedTab = selectedTab
    }

    private var greetingPrefix: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default: return "Namaste"
        }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let activeUser = dashboard?.user ?? authManager.currentUser

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppTheme.spacingLG) {
                    // Editorial Header + Profile Avatar
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(greetingPrefix.uppercased())
                                .font(AppTypography.micro)
                                .tracking(1.1)
                                .foregroundColor(colors.textMuted)

                            Text(activeUser?.firstName ?? "Advocate")
                                .font(AppTypography.display)
                                .foregroundColor(colors.textPrimary)

                            HStack(spacing: 8) {
                                let isLawyer = activeUser?.isLawyer ?? false
                                StatusPillBadge(
                                    title: isLawyer ? "ADVOCATE" : "CLIENT",
                                    icon: isLawyer ? "scale.3d" : "person.fill",
                                    foreground: isLawyer ? colors.roleBadgeLawyerText : colors.roleBadgeClientText,
                                    background: isLawyer ? colors.roleBadgeLawyerBg : colors.roleBadgeClientBg
                                )

                                if activeUser?.isEmailVerified == true {
                                    StatusPillBadge(
                                        title: "VERIFIED",
                                        icon: "checkmark.seal.fill",
                                        foreground: colors.success,
                                        background: colors.successSoft
                                    )
                                }
                            }
                        }

                        Spacer()

                        NavigationLink {
                            ProfileView()
                        } label: {
                            AvatarBadgeView(
                                imageURL: activeUser?.profilePicture,
                                initials: activeUser?.initials ?? "NA",
                                size: 52,
                                isVerified: activeUser?.isEmailVerified == true
                            )
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }

                    // Flagship Hero Legal AI Card
                    Button {
                        selectedTab = 2
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            // Subtle decorative watermark
                            Image(systemName: "scale.3d")
                                .font(.system(size: 110, weight: .ultraLight))
                                .foregroundColor(colors.textInverse.opacity(0.08))
                                .offset(x: 18, y: -12)

                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(Color(hex: "34D399"))
                                            .frame(width: 7, height: 7)
                                        Text("NEPALADVOCATE AI COUNSEL")
                                            .font(AppTypography.micro)
                                            .tracking(0.8)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.white.opacity(0.14))
                                    .foregroundColor(colors.textInverse)
                                    .clipShape(Capsule())

                                    Spacer()

                                    Image(systemName: "sparkles")
                                        .font(.title3)
                                        .foregroundColor(Color(hex: "FDE68A"))
                                }

                                Text("Instant Nepal Law Guidance")
                                    .font(AppTypography.title)
                                    .foregroundColor(colors.textInverse)

                                Text("Ask in English, नेपाली, or Romanized Nepali — grounded in Muluki Samhita 2074 & Supreme Court precedents.")
                                    .font(.caption)
                                    .foregroundColor(colors.textInverse.opacity(0.86))
                                    .lineSpacing(3)
                                    .multilineTextAlignment(.leading)

                                HStack(spacing: 6) {
                                    Text("Start Legal Consultation")
                                        .font(.caption.bold())
                                    Image(systemName: "arrow.right")
                                        .font(.caption.bold())
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.white)
                                .foregroundColor(colors.primaryDark)
                                .clipShape(Capsule())
                                .padding(.top, 2)
                            }
                            .padding(20)
                        }
                        .background(
                            LinearGradient(
                                colors: [colors.gradientStart, colors.gradientEnd],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusXL, style: .continuous))
                        .shadow(color: colors.primary.opacity(0.28), radius: 16, x: 0, y: 8)
                    }
                    .buttonStyle(ScalePressButtonStyle())

                    if let errorMessage {
                        HStack(spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(colors.warning)
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(colors.textPrimary)
                            Spacer()
                            Button("Retry") {
                                Task { await loadDashboard() }
                            }
                            .font(.caption.bold())
                            .foregroundColor(colors.accent)
                        }
                        .padding(12)
                        .background(colors.warningSoft)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                    }

                    // Bento KPI 2x2 Grid
                    if let stats = dashboard?.stats {
                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                            spacing: 12
                        ) {
                            StatCard(
                                title: "Total Bookings",
                                value: "\(stats.totalAppointments)",
                                subtitle: "All sessions",
                                icon: "calendar.badge.clock",
                                tint: colors.primary
                            )
                            StatCard(
                                title: "Active Cases",
                                value: "\(stats.activeCases)",
                                subtitle: "In progress",
                                icon: "briefcase.fill",
                                tint: colors.success
                            )
                            StatCard(
                                title: "Saved Docs",
                                value: "\(stats.savedDocuments)",
                                subtitle: "In Legal Vault",
                                icon: "doc.text.fill",
                                tint: colors.accent
                            )
                            StatCard(
                                title: activeUser?.isLawyer == true ? "Earnings (NPR)" : "Consult Hours",
                                value: activeUser?.isLawyer == true
                                    ? "रु \(Int(stats.totalEarnings ?? 0))"
                                    : "\(stats.consultationHours)h",
                                subtitle: activeUser?.isLawyer == true ? "Total revenue" : "Advocate time",
                                icon: activeUser?.isLawyer == true ? "banknote.fill" : "clock.fill",
                                tint: colors.gold
                            )
                        }
                    } else if isLoading {
                        ProgressView("Loading your legal workspace...")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                    }

                    // Quick Actions
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Quick Actions")

                        HStack(spacing: 10) {
                            QuickActionTile(title: "Advocates", icon: "magnifyingglass", tint: colors.primary) {
                                selectedTab = 1
                            }
                            QuickActionTile(title: "Legal AI", icon: "sparkles", tint: colors.accent) {
                                selectedTab = 2
                            }
                            QuickActionTile(title: "Vault", icon: "folder.fill", tint: colors.success) {
                                selectedTab = 3
                            }
                            QuickActionTile(title: "Bookings", icon: "calendar", tint: colors.gold) {
                                selectedTab = 4
                            }
                        }
                    }

                    // Upcoming Consultations
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Upcoming Consultations", actionTitle: "See All") {
                            selectedTab = 4
                        }

                        let appointments = dashboard?.upcomingAppointments ?? []
                        if appointments.isEmpty {
                            DashboardEmptyCard(
                                icon: "calendar.badge.plus",
                                title: "No upcoming consultations",
                                subtitle: "Browse verified advocates to book your next session.",
                                actionTitle: "Find Advocate"
                            ) {
                                selectedTab = 1
                            }
                        } else {
                            ForEach(appointments.prefix(3)) { item in
                                let counterpart = activeUser?.isLawyer == true ? item.clientName : item.lawyerName
                                HStack(spacing: 12) {
                                    AvatarBadgeView(
                                        imageURL: nil,
                                        initials: String(counterpart.prefix(2)).uppercased(),
                                        size: 44
                                    )

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(counterpart)
                                            .font(AppTypography.headline)
                                            .foregroundColor(colors.textPrimary)
                                            .lineLimit(1)
                                        Text("\(item.date) • \(item.timeSlot)")
                                            .font(.caption)
                                            .foregroundColor(colors.textSecondary)
                                    }

                                    Spacer()

                                    StatusPillBadge(
                                        title: item.status.uppercased(),
                                        icon: nil,
                                        foreground: colors.primary,
                                        background: colors.primarySoft
                                    )
                                }
                                .elevatedCard(colors: colors, padding: 14)
                            }
                        }
                    }

                    // Recommended Advocates Carousel
                    if let lawyers = dashboard?.recommendedLawyers, !lawyers.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeaderView(title: "Recommended Advocates", actionTitle: "Explore") {
                                selectedTab = 1
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(lawyers.prefix(6)) { lawyer in
                                        Button {
                                            selectedLawyerForBooking = lawyer
                                        } label: {
                                            VStack(alignment: .leading, spacing: 10) {
                                                HStack(spacing: 10) {
                                                    AvatarBadgeView(
                                                        imageURL: lawyer.image,
                                                        initials: String(lawyer.name.prefix(2)).uppercased(),
                                                        size: 42,
                                                        isVerified: lawyer.isVerified
                                                    )
                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text(lawyer.name)
                                                            .font(AppTypography.headline)
                                                            .foregroundColor(colors.textPrimary)
                                                            .lineLimit(1)
                                                        Text(lawyer.specialization)
                                                            .font(.caption2.weight(.medium))
                                                            .foregroundColor(colors.textSecondary)
                                                            .lineLimit(1)
                                                    }
                                                }

                                                Divider().background(colors.divider)

                                                HStack {
                                                    Label(String(format: "%.1f", lawyer.rating), systemImage: "star.fill")
                                                        .font(.caption.bold())
                                                        .foregroundColor(colors.gold)
                                                    Spacer()
                                                    Text("NPR \(Int(lawyer.hourlyRate))/hr")
                                                        .font(.caption.bold())
                                                        .foregroundColor(colors.primary)
                                                }
                                            }
                                            .frame(width: 224)
                                            .elevatedCard(colors: colors, padding: 14)
                                        }
                                        .buttonStyle(ScalePressButtonStyle())
                                    }
                                }
                                .padding(.vertical, 2)
                            }
                        }
                    }

                    // Recent Documents
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Recent Documents", actionTitle: "Vault") {
                            selectedTab = 3
                        }

                        let docs = dashboard?.recentDocuments ?? []
                        if docs.isEmpty {
                            DashboardEmptyCard(
                                icon: "doc.badge.plus",
                                title: "No documents in your vault",
                                subtitle: "Create or browse Nepal legal templates in the Vault tab.",
                                actionTitle: "Open Vault"
                            ) {
                                selectedTab = 3
                            }
                        } else {
                            ForEach(docs.prefix(3)) { doc in
                                Button {
                                    previewDocument = doc
                                } label: {
                                    HStack(spacing: 12) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(colors.primarySoft)
                                                .frame(width: 42, height: 42)
                                            Image(systemName: "doc.text.fill")
                                                .foregroundColor(colors.primary)
                                        }

                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(doc.title)
                                                .font(AppTypography.headline)
                                                .foregroundColor(colors.textPrimary)
                                                .lineLimit(1)
                                            Text("\(doc.category) • \(doc.fileSize)")
                                                .font(.caption)
                                                .foregroundColor(colors.textSecondary)
                                        }

                                        Spacer()

                                        StatusPillBadge(
                                            title: doc.status.uppercased(),
                                            foreground: colors.success,
                                            background: colors.successSoft
                                        )
                                    }
                                    .elevatedCard(colors: colors, padding: 14)
                                }
                                .buttonStyle(ScalePressButtonStyle())
                            }
                        }
                    }
                }
                .padding(.horizontal, AppTheme.spacingMD)
                .padding(.vertical, AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .refreshable {
                await Task { await loadDashboard() }.value
            }
            .task {
                await loadDashboard()
            }
            .sheet(item: $selectedLawyerForBooking) { lawyer in
                BookConsultationSheet(lawyer: lawyer)
            }
            .sheet(item: $previewDocument) { doc in
                DocumentPreviewSheet(document: doc)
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
        } catch is CancellationError {
            // Ignore SwiftUI refresh/task cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct StatCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let tint: Color

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(tint.opacity(0.12))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.subheadline.bold())
                        .foregroundColor(tint)
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(AppTypography.title)
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(colors.textSecondary)

                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(colors.textMuted)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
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
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(tint.opacity(0.12))
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.headline)
                        .foregroundColor(tint)
                }
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .elevatedCard(colors: colors, padding: 12, cornerRadius: AppTheme.cornerRadiusButton)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

private struct DashboardEmptyCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let title: String
    let subtitle: String
    let actionTitle: String
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(colors.primarySoft)
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(colors.primary)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppTypography.headline)
                    .foregroundColor(colors.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
            }
            Spacer()
            Button(actionTitle, action: action)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(colors.primarySoft)
                .foregroundColor(colors.primary)
                .clipShape(Capsule())
        }
        .elevatedCard(colors: colors, padding: 14)
    }
}
