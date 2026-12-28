import SwiftUI

// MARK: - 1. Admin Dashboard (Overview)

public struct AdminDashboardView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @Binding var selectedTab: Int

    @State private var stats: AdminStats?
    @State private var pendingVerificationsCount: Int = 0
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showCreateTemplate: Bool = false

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
        let activeUser = authManager.currentUser

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppTheme.spacingLG) {
                    // Editorial Header + Profile Avatar
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(greetingPrefix.uppercased()) · ADMIN CONSOLE")
                                .font(AppTypography.micro)
                                .tracking(1.1)
                                .foregroundColor(colors.textMuted)

                            Text(activeUser?.firstName ?? "Administrator")
                                .font(AppTypography.display)
                                .foregroundColor(colors.textPrimary)

                            HStack(spacing: 8) {
                                StatusPillBadge(
                                    title: "ADMIN",
                                    icon: "shield.checkered",
                                    foreground: colors.gold,
                                    background: colors.goldSoft
                                )

                                if pendingVerificationsCount > 0 {
                                    StatusPillBadge(
                                        title: "\(pendingVerificationsCount) PENDING VERIFY",
                                        icon: "clock.badge.exclamationmark",
                                        foreground: colors.warning,
                                        background: colors.warningSoft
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
                                initials: activeUser?.initials ?? "AD",
                                size: 52,
                                isVerified: activeUser?.isEmailVerified == true
                            )
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }

                    if let errorMessage {
                        ErrorStateBanner(message: errorMessage) {
                            Task { await loadDashboard() }
                        }
                    }

                    // Executive Platform Summary Hero Card
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 112, weight: .ultraLight))
                            .foregroundColor(colors.textInverse.opacity(0.08))
                            .offset(x: 18, y: -12)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(Color(hex: "34D399"))
                                        .frame(width: 7, height: 7)
                                    Text("PLATFORM COMMAND")
                                        .font(AppTypography.micro)
                                        .tracking(0.8)
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.14))
                                .foregroundColor(colors.textInverse)
                                .clipShape(Capsule())

                                Spacer()

                                Button {
                                    selectedTab = 4
                                } label: {
                                    Image(systemName: "gearshape.fill")
                                        .font(.subheadline)
                                        .foregroundColor(colors.textInverse.opacity(0.9))
                                        .padding(8)
                                        .background(Color.white.opacity(0.14))
                                        .clipShape(Circle())
                                }
                            }

                            Text(formattedNPR(stats?.totalRevenue ?? 0))
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundColor(colors.textInverse)

                            Text("Gross consultation revenue across \(stats?.totalAppointments ?? 0) platform bookings and \(stats?.verifiedLawyers ?? 0) verified advocates.")
                                .font(.caption)
                                .foregroundColor(colors.textInverse.opacity(0.86))
                                .lineSpacing(3)

                            HStack(spacing: 10) {
                                Button {
                                    selectedTab = 1
                                } label: {
                                    HStack(spacing: 6) {
                                        Text("Review Queue (\(pendingVerificationsCount))")
                                            .font(.caption.bold())
                                        Image(systemName: "arrow.right")
                                            .font(.caption.bold())
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.white)
                                    .foregroundColor(colors.primaryDark)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(ScalePressButtonStyle())

                                Button {
                                    showCreateTemplate = true
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: "doc.badge.plus")
                                            .font(.caption.bold())
                                        Text("New Template")
                                            .font(.caption.bold())
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.white.opacity(0.18))
                                    .foregroundColor(colors.textInverse)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(ScalePressButtonStyle())
                            }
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

                    // KPI Bento Grid
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Platform Metrics")

                        if isLoading && stats == nil {
                            ProgressView("Loading platform metrics...")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 28)
                        } else {
                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: 12),
                                    GridItem(.flexible(), spacing: 12)
                                ],
                                spacing: 12
                            ) {
                                AdminBentoTile(
                                    title: "Total Users",
                                    value: "\(stats?.totalUsers ?? 0)",
                                    subtitle: "Registered accounts",
                                    icon: "person.3.fill",
                                    tint: colors.primary,
                                    softTint: colors.primarySoft
                                ) {
                                    selectedTab = 2
                                }

                                AdminBentoTile(
                                    title: "Advocates",
                                    value: "\(stats?.totalLawyers ?? 0)",
                                    subtitle: "\(stats?.verifiedLawyers ?? 0) Bar verified",
                                    icon: "scale.3d",
                                    tint: colors.accent,
                                    softTint: colors.primarySoft
                                ) {
                                    selectedTab = 1
                                }

                                AdminBentoTile(
                                    title: "Pending Verify",
                                    value: "\(pendingVerificationsCount)",
                                    subtitle: "Awaiting Bar review",
                                    icon: "checkmark.shield.fill",
                                    tint: colors.warning,
                                    softTint: colors.warningSoft
                                ) {
                                    selectedTab = 1
                                }

                                AdminBentoTile(
                                    title: "Appointments",
                                    value: "\(stats?.totalAppointments ?? 0)",
                                    subtitle: "\(stats?.pendingAppointments ?? 0) pending · \(stats?.completedAppointments ?? 0) done",
                                    icon: "calendar.badge.clock",
                                    tint: colors.success,
                                    softTint: colors.successSoft
                                ) {
                                    selectedTab = 3
                                }

                                AdminBentoTile(
                                    title: "Revenue",
                                    value: formattedCompactNPR(stats?.totalRevenue ?? 0),
                                    subtitle: "Total platform volume",
                                    icon: "banknote.fill",
                                    tint: colors.gold,
                                    softTint: colors.goldSoft
                                ) {
                                    selectedTab = 3
                                }

                                AdminBentoTile(
                                    title: "Documents",
                                    value: "\(stats?.totalDocuments ?? 0)",
                                    subtitle: "\(stats?.totalTemplates ?? 0) official templates",
                                    icon: "folder.fill",
                                    tint: colors.primary,
                                    softTint: colors.primarySoft
                                ) {
                                    showCreateTemplate = true
                                }
                            }
                        }
                    }

                    // Quick Shortcuts
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderView(title: "Quick Shortcuts")

                        VStack(spacing: 10) {
                            AdminShortcutRow(
                                icon: "checkmark.seal.fill",
                                title: "Bar Verification Queue",
                                subtitle: "Approve or reject advocate Bar Council credentials",
                                tint: colors.warning,
                                softTint: colors.warningSoft
                            ) {
                                selectedTab = 1
                            }

                            AdminShortcutRow(
                                icon: "person.badge.key.fill",
                                title: "User & Role Management",
                                subtitle: "Search accounts, promote roles, or suspend access",
                                tint: colors.primary,
                                softTint: colors.primarySoft
                            ) {
                                selectedTab = 2
                            }

                            AdminShortcutRow(
                                icon: "calendar",
                                title: "Consultation Ledger",
                                subtitle: "Monitor booking statuses and payment settlements",
                                tint: colors.success,
                                softTint: colors.successSoft
                            ) {
                                selectedTab = 3
                            }

                            AdminShortcutRow(
                                icon: "doc.text.fill",
                                title: "Publish Legal Template",
                                subtitle: "Add official Nepali or English legal templates to Vault",
                                tint: colors.gold,
                                softTint: colors.goldSoft
                            ) {
                                showCreateTemplate = true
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
            .sheet(isPresented: $showCreateTemplate) {
                AdminTemplatesView {
                    Task { await loadDashboard() }
                }
            }
        }
    }

    private func loadDashboard() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let statsCall = APIService.shared.getAdminStats()
            async let requestsCall = APIService.shared.getAdminVerificationRequests(status: "PENDING")

            let (statsResp, reqResp) = try await (statsCall, requestsCall)
            stats = statsResp.data
            pendingVerificationsCount = reqResp.data?.total ?? reqResp.data?.requests.count ?? 0
        } catch is CancellationError {
            // Ignore SwiftUI refresh/task cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - 2. Admin Verifications View

public struct AdminVerificationsView: View {
    @Environment(\.colorScheme) private var colorScheme

    private enum VerifySection: String, CaseIterable, Identifiable {
        case queue = "Bar Queue"
        case advocates = "All Advocates"
        var id: String { rawValue }
    }

    @State private var section: VerifySection = .queue
    @State private var statusFilter: String = "PENDING"
    @State private var requests: [AdminVerificationRequestItem] = []
    @State private var lawyers: [LawyerItem] = []
    @State private var lawyerSearch: String = ""
    @State private var isLoading: Bool = false
    @State private var actionInFlightId: String?
    @State private var errorMessage: String?

    @State private var approveTarget: AdminVerificationRequestItem?
    @State private var approveRateText: String = ""
    @State private var rejectTarget: AdminVerificationRequestItem?
    @State private var rejectionReasonText: String = ""

    private let statusFilters = ["All", "PENDING", "APPROVED", "REJECTED"]

    public init() {}

    private var filteredRequests: [AdminVerificationRequestItem] {
        if statusFilter == "All" { return requests }
        return requests.filter { $0.status.uppercased() == statusFilter }
    }

    private var filteredLawyers: [LawyerItem] {
        let q = lawyerSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return lawyers }
        return lawyers.filter {
            $0.name.lowercased().contains(q)
                || $0.specialization.lowercased().contains(q)
                || $0.barNumber.lowercased().contains(q)
                || ($0.email?.lowercased().contains(q) ?? false)
        }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    Picker("Section", selection: $section) {
                        ForEach(VerifySection.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, AppTheme.spacingMD)

                    if section == .queue {
                        AdminFilterStrip(
                            items: statusFilters,
                            selected: $statusFilter,
                            countProvider: { filter in
                                if filter == "All" { return requests.count }
                                return requests.filter { $0.status.uppercased() == filter }.count
                            }
                        )
                    } else {
                        AdminSearchBar(text: $lawyerSearch, placeholder: "Search advocates by name, Bar no., specialty...")
                            .padding(.horizontal, AppTheme.spacingMD)
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 10)
                .background(colors.surface)

                Divider().background(colors.divider)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        if let errorMessage {
                            ErrorStateBanner(message: errorMessage) {
                                Task { await loadData() }
                            }
                        }

                        if section == .queue {
                            if isLoading && requests.isEmpty {
                                ProgressView("Loading verification queue...")
                                    .padding(.top, 56)
                            } else if filteredRequests.isEmpty {
                                EmptyStateCard(
                                    icon: "checkmark.shield",
                                    title: "No \(statusFilter == "All" ? "" : statusFilter.lowercased() + " ")requests",
                                    subtitle: "Bar Council verification submissions will appear here."
                                )
                                .padding(.top, 56)
                            } else {
                                ForEach(filteredRequests) { item in
                                    verificationRequestCard(item, colors: colors)
                                }
                            }
                        } else {
                            if isLoading && lawyers.isEmpty {
                                ProgressView("Loading advocates...")
                                    .padding(.top, 56)
                            } else if filteredLawyers.isEmpty {
                                EmptyStateCard(
                                    icon: "person.2.slash",
                                    title: "No Advocates Found",
                                    subtitle: "Try a different search term or pull to refresh."
                                )
                                .padding(.top, 56)
                            } else {
                                ForEach(filteredLawyers) { lawyer in
                                    advocateToggleCard(lawyer, colors: colors)
                                }
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .background(colors.background.ignoresSafeArea())
                .refreshable {
                    await Task { await loadData() }.value
                }
            }
            .navigationTitle("Verifications")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await loadData()
            }
            .sheet(item: $approveTarget) { target in
                ApproveVerificationSheet(
                    request: target,
                    hourlyRateText: $approveRateText,
                    isSubmitting: actionInFlightId == target.id
                ) { rate in
                    Task { await performApprove(target, hourlyRate: rate) }
                }
            }
            .sheet(item: $rejectTarget) { target in
                RejectVerificationSheet(
                    request: target,
                    reasonText: $rejectionReasonText,
                    isSubmitting: actionInFlightId == target.id
                ) { reason in
                    Task { await performReject(target, reason: reason) }
                }
            }
        }
    }

    @ViewBuilder
    private func verificationRequestCard(_ item: AdminVerificationRequestItem, colors: AppColors) -> some View {
        let displayName = item.lawyer?.fullName ?? item.lawyerName ?? "Advocate"
        let displayEmail = item.lawyer?.email ?? item.lawyerEmail ?? ""
        let barNo = item.lawyerProfile?.barLicenseNumber ?? item.lawyerProfile?.barNumber ?? "Not provided"
        let statusUpper = item.status.uppercased()

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarBadgeView(
                    imageURL: item.lawyer?.profilePicture,
                    initials: initialsFrom(displayName),
                    size: 48,
                    isVerified: statusUpper == "APPROVED"
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(displayName)
                        .font(AppTypography.headline)
                        .foregroundColor(colors.textPrimary)
                    if !displayEmail.isEmpty {
                        Text(displayEmail)
                            .font(.caption)
                            .foregroundColor(colors.textSecondary)
                    }
                    Text("Bar No: \(barNo)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(colors.primary)
                }

                Spacer()

                statusBadge(for: statusUpper, colors: colors)
            }

            if let profile = item.lawyerProfile {
                HStack(spacing: 12) {
                    Label(profile.specialization, systemImage: "briefcase.fill")
                    Spacer()
                    Label("\(profile.experience) yrs", systemImage: "clock.fill")
                }
                .font(.caption)
                .foregroundColor(colors.textSecondary)
            }

            if !item.documents.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("SUBMITTED CREDENTIALS (\(item.documents.count))")
                        .font(AppTypography.micro)
                        .tracking(0.6)
                        .foregroundColor(colors.textMuted)

                    ForEach(item.documents) { doc in
                        HStack(spacing: 8) {
                            Image(systemName: "doc.richtext.fill")
                                .font(.caption)
                                .foregroundColor(colors.accent)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(doc.title.isEmpty ? doc.originalName : doc.title)
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(colors.textPrimary)
                                    .lineLimit(1)
                                Text("\(doc.type) · \(ByteCountFormatter.string(fromByteCount: Int64(doc.size), countStyle: .file))")
                                    .font(.caption2)
                                    .foregroundColor(colors.textMuted)
                            }
                            Spacer()
                            if let url = URL(string: doc.url), doc.url.hasPrefix("http") {
                                Link(destination: url) {
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.caption.bold())
                                        .foregroundColor(colors.accent)
                                }
                            }
                        }
                        .padding(8)
                        .background(colors.elevatedSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
            }

            if statusUpper == "REJECTED", let reason = item.rejectionReason, !reason.isEmpty {
                Text("Rejection Reason: \(reason)")
                    .font(.caption)
                    .foregroundColor(colors.error)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(colors.errorSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            if statusUpper == "PENDING" {
                HStack(spacing: 10) {
                    Button {
                        rejectionReasonText = ""
                        rejectTarget = item
                    } label: {
                        Label("Reject", systemImage: "xmark.circle")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(colors.errorSoft)
                            .foregroundColor(colors.error)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(actionInFlightId == item.id)

                    Button {
                        if let rate = item.lawyerProfile?.hourlyRate {
                            approveRateText = String(Int(rate))
                        } else {
                            approveRateText = ""
                        }
                        approveTarget = item
                    } label: {
                        Label("Approve", systemImage: "checkmark.seal.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(colors.success)
                            .foregroundColor(colors.textInverse)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(actionInFlightId == item.id)
                }
            }
        }
        .elevatedCard(colors: colors, padding: 16)
    }

    @ViewBuilder
    private func advocateToggleCard(_ lawyer: LawyerItem, colors: AppColors) -> some View {
        HStack(spacing: 12) {
            AvatarBadgeView(
                imageURL: lawyer.image,
                initials: initialsFrom(lawyer.name),
                size: 48,
                isVerified: lawyer.isVerified
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(lawyer.name)
                    .font(AppTypography.headline)
                    .foregroundColor(colors.textPrimary)
                Text(lawyer.specialization)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                HStack(spacing: 8) {
                    Text("Bar: \(lawyer.barLicenseNumber ?? lawyer.barNumber)")
                    Text("·")
                    Text("NPR \(Int(lawyer.hourlyRate))/hr")
                }
                .font(.caption2)
                .foregroundColor(colors.textMuted)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {
                StatusPillBadge(
                    title: lawyer.isVerified ? "VERIFIED" : "UNVERIFIED",
                    icon: lawyer.isVerified ? "checkmark.seal.fill" : "clock",
                    foreground: lawyer.isVerified ? colors.success : colors.warning,
                    background: lawyer.isVerified ? colors.successSoft : colors.warningSoft
                )

                Button {
                    Task { await toggleAdvocate(lawyer) }
                } label: {
                    if actionInFlightId == lawyer.id {
                        ProgressView().controlSize(.small)
                    } else {
                        Text(lawyer.isVerified ? "Revoke" : "Verify")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(lawyer.isVerified ? colors.errorSoft : colors.primarySoft)
                            .foregroundColor(lawyer.isVerified ? colors.error : colors.primary)
                            .clipShape(Capsule())
                    }
                }
                .buttonStyle(ScalePressButtonStyle())
                .disabled(actionInFlightId == lawyer.id)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }

    private func statusBadge(for status: String, colors: AppColors) -> some View {
        switch status {
        case "APPROVED":
            return StatusPillBadge(title: "APPROVED", icon: "checkmark.seal.fill", foreground: colors.success, background: colors.successSoft)
        case "REJECTED":
            return StatusPillBadge(title: "REJECTED", icon: "xmark.octagon.fill", foreground: colors.error, background: colors.errorSoft)
        default:
            return StatusPillBadge(title: "PENDING", icon: "clock.fill", foreground: colors.warning, background: colors.warningSoft)
        }
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let reqCall = APIService.shared.getAdminVerificationRequests()
            async let lawCall = APIService.shared.getAdminLawyers()

            let (reqResp, lawResp) = try await (reqCall, lawCall)
            requests = reqResp.data?.requests ?? []
            lawyers = lawResp.data ?? []
        } catch is CancellationError {
            // Ignore cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func performApprove(_ item: AdminVerificationRequestItem, hourlyRate: Double?) async {
        actionInFlightId = item.id
        errorMessage = nil
        defer { actionInFlightId = nil }

        do {
            _ = try await APIService.shared.approveVerificationRequest(id: item.id, hourlyRate: hourlyRate)
            approveTarget = nil
            await loadData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func performReject(_ item: AdminVerificationRequestItem, reason: String?) async {
        actionInFlightId = item.id
        errorMessage = nil
        defer { actionInFlightId = nil }

        do {
            let trimmed = reason?.trimmingCharacters(in: .whitespacesAndNewlines)
            _ = try await APIService.shared.rejectVerificationRequest(
                id: item.id,
                rejectionReason: (trimmed?.isEmpty == false) ? trimmed : nil
            )
            rejectTarget = nil
            await loadData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func toggleAdvocate(_ lawyer: LawyerItem) async {
        actionInFlightId = lawyer.id
        errorMessage = nil
        defer { actionInFlightId = nil }

        do {
            let resp = try await APIService.shared.toggleAdminLawyerVerification(
                id: lawyer.id,
                isVerified: !lawyer.isVerified
            )
            if let updated = resp.data, let idx = lawyers.firstIndex(where: { $0.id == lawyer.id }) {
                lawyers[idx] = updated
            } else {
                await loadData()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - 3. Admin Users View

public struct AdminUsersView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var users: [User] = []
    @State private var searchText: String = ""
    @State private var roleFilter: String = "All"
    @State private var isLoading: Bool = false
    @State private var actionUserId: String?
    @State private var errorMessage: String?

    private let roleFilters = ["All", "CLIENT", "LAWYER", "ADMIN"]
    private let assignableRoles = ["CLIENT", "LAWYER", "ADMIN"]

    public init() {}

    private var filteredUsers: [User] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return users.filter { user in
            let matchesRole = roleFilter == "All" || user.role.uppercased() == roleFilter
            let matchesSearch = q.isEmpty
                || user.fullName.lowercased().contains(q)
                || user.email.lowercased().contains(q)
                || (user.phone?.lowercased().contains(q) ?? false)
            return matchesRole && matchesSearch
        }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    AdminSearchBar(text: $searchText, placeholder: "Search users by name, email, phone...")
                        .padding(.horizontal, AppTheme.spacingMD)

                    AdminFilterStrip(
                        items: roleFilters,
                        selected: $roleFilter,
                        countProvider: { filter in
                            if filter == "All" { return users.count }
                            return users.filter { $0.role.uppercased() == filter }.count
                        }
                    )
                }
                .padding(.top, 8)
                .padding(.bottom, 10)
                .background(colors.surface)

                Divider().background(colors.divider)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        if let errorMessage {
                            ErrorStateBanner(message: errorMessage) {
                                Task { await loadUsers() }
                            }
                        }

                        if isLoading && users.isEmpty {
                            ProgressView("Loading users...")
                                .padding(.top, 56)
                        } else if filteredUsers.isEmpty {
                            EmptyStateCard(
                                icon: "person.slash",
                                title: "No Matching Users",
                                subtitle: "Try clearing your search or switching role filters."
                            )
                            .padding(.top, 56)
                        } else {
                            ForEach(filteredUsers) { user in
                                userCard(user, colors: colors)
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .background(colors.background.ignoresSafeArea())
                .refreshable {
                    await Task { await loadUsers() }.value
                }
            }
            .navigationTitle("Users")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await loadUsers()
            }
        }
    }

    @ViewBuilder
    private func userCard(_ user: User, colors: AppColors) -> some View {
        let isCurrentUser = user.id == authManager.currentUser?.id
        let isActive = user.isActive ?? true

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                AvatarBadgeView(
                    imageURL: user.profilePicture,
                    initials: user.initials,
                    size: 46,
                    isVerified: user.isEmailVerified == true
                )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(user.fullName)
                            .font(AppTypography.headline)
                            .foregroundColor(colors.textPrimary)
                        if isCurrentUser {
                            Text("(You)")
                                .font(.caption2.bold())
                                .foregroundColor(colors.accent)
                        }
                    }

                    Text(user.email)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)

                    if let phone = user.phone, !phone.isEmpty {
                        Text(phone)
                            .font(.caption2)
                            .foregroundColor(colors.textMuted)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    roleBadge(for: user.role, colors: colors)
                    StatusPillBadge(
                        title: isActive ? "ACTIVE" : "SUSPENDED",
                        icon: isActive ? "checkmark.circle.fill" : "nosign",
                        foreground: isActive ? colors.success : colors.error,
                        background: isActive ? colors.successSoft : colors.errorSoft
                    )
                }
            }

            Divider().background(colors.divider)

            HStack(spacing: 10) {
                Menu {
                    ForEach(assignableRoles, id: \.self) { role in
                        Button {
                            Task { await changeRole(user, to: role) }
                        } label: {
                            HStack {
                                Text(role)
                                if user.role.uppercased() == role {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "person.badge.shield.checkmark")
                        Text("Role: \(user.role.uppercased())")
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(colors.primarySoft)
                    .foregroundColor(colors.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .disabled(actionUserId == user.id || isCurrentUser)

                Spacer()

                Button {
                    Task { await toggleStatus(user) }
                } label: {
                    if actionUserId == user.id {
                        ProgressView().controlSize(.small)
                    } else {
                        Label(
                            isActive ? "Suspend" : "Activate",
                            systemImage: isActive ? "pause.circle.fill" : "play.circle.fill"
                        )
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isActive ? colors.errorSoft : colors.successSoft)
                        .foregroundColor(isActive ? colors.error : colors.success)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }
                .buttonStyle(ScalePressButtonStyle())
                .disabled(actionUserId == user.id || isCurrentUser)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }

    private func roleBadge(for role: String, colors: AppColors) -> some View {
        switch role.uppercased() {
        case "ADMIN":
            return StatusPillBadge(title: "ADMIN", icon: "shield.checkered", foreground: colors.gold, background: colors.goldSoft)
        case "LAWYER":
            return StatusPillBadge(title: "LAWYER", icon: "scale.3d", foreground: colors.roleBadgeLawyerText, background: colors.roleBadgeLawyerBg)
        default:
            return StatusPillBadge(title: "CLIENT", icon: "person.fill", foreground: colors.roleBadgeClientText, background: colors.roleBadgeClientBg)
        }
    }

    private func loadUsers() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let resp = try await APIService.shared.getAdminUsers()
            users = resp.data ?? []
        } catch is CancellationError {
            // Ignore cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func changeRole(_ user: User, to role: String) async {
        guard user.role.uppercased() != role.uppercased() else { return }
        actionUserId = user.id
        errorMessage = nil
        defer { actionUserId = nil }

        do {
            let resp = try await APIService.shared.updateAdminUserRole(id: user.id, role: role)
            if let updated = resp.data, let idx = users.firstIndex(where: { $0.id == user.id }) {
                users[idx] = updated
            } else {
                await loadUsers()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func toggleStatus(_ user: User) async {
        actionUserId = user.id
        errorMessage = nil
        defer { actionUserId = nil }

        let targetActive = !(user.isActive ?? true)
        do {
            let resp = try await APIService.shared.toggleAdminUserStatus(id: user.id, isActive: targetActive)
            if let updated = resp.data, let idx = users.firstIndex(where: { $0.id == user.id }) {
                users[idx] = updated
            } else {
                await loadUsers()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - 4. Admin Appointments View

public struct AdminAppointmentsView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var appointments: [AppointmentItem] = []
    @State private var selectedFilter: String = "All"
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    private let filters = ["All", "Pending", "Upcoming", "Confirmed", "Completed", "Rejected", "Cancelled"]

    public init() {}

    private var filteredAppointments: [AppointmentItem] {
        if selectedFilter == "All" { return appointments }
        return appointments.filter { $0.status.lowercased() == selectedFilter.lowercased() }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                AdminFilterStrip(
                    items: filters,
                    selected: $selectedFilter,
                    countProvider: { filter in
                        if filter == "All" { return appointments.count }
                        return appointments.filter { $0.status.lowercased() == filter.lowercased() }.count
                    }
                )
                .padding(.vertical, 10)
                .background(colors.surface)

                Divider().background(colors.divider)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        if let errorMessage {
                            ErrorStateBanner(message: errorMessage) {
                                Task { await loadAppointments() }
                            }
                        }

                        if isLoading && appointments.isEmpty {
                            ProgressView("Loading platform bookings...")
                                .padding(.top, 56)
                        } else if filteredAppointments.isEmpty {
                            EmptyStateCard(
                                icon: "calendar.badge.exclamationmark",
                                title: "No \(selectedFilter == "All" ? "" : selectedFilter + " ")Bookings",
                                subtitle: "Platform-wide consultations will appear here."
                            )
                            .padding(.top, 56)
                        } else {
                            ForEach(filteredAppointments) { item in
                                appointmentCard(item, colors: colors)
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .background(colors.background.ignoresSafeArea())
                .refreshable {
                    await Task { await loadAppointments() }.value
                }
            }
            .navigationTitle("Bookings")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await loadAppointments()
            }
        }
    }

    @ViewBuilder
    private func appointmentCard(_ item: AppointmentItem, colors: AppColors) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(item.clientName) → \(item.lawyerName)")
                        .font(AppTypography.headline)
                        .foregroundColor(colors.textPrimary)
                    Text(item.specialization)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                }

                Spacer()

                appointmentStatusBadge(item.status, colors: colors)
            }

            HStack(spacing: 14) {
                Label(item.date, systemImage: "calendar")
                Label(item.timeSlot, systemImage: "clock")
            }
            .font(.caption)
            .foregroundColor(colors.textSecondary)

            Divider().background(colors.divider)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("NPR \(Int(item.fee))")
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textPrimary)
                    Text("Method: \(item.paymentMethod)")
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
                }

                Spacer()

                paymentBadge(item.paymentStatus, colors: colors)
            }

            if let notes = item.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(2)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }

    private func appointmentStatusBadge(_ status: String, colors: AppColors) -> some View {
        switch status.uppercased() {
        case "CONFIRMED", "UPCOMING":
            return StatusPillBadge(title: status.uppercased(), icon: "checkmark.circle.fill", foreground: colors.accent, background: colors.primarySoft)
        case "COMPLETED":
            return StatusPillBadge(title: "COMPLETED", icon: "checkmark.seal.fill", foreground: colors.success, background: colors.successSoft)
        case "CANCELLED", "REJECTED":
            return StatusPillBadge(title: status.uppercased(), icon: "xmark.circle.fill", foreground: colors.error, background: colors.errorSoft)
        default:
            return StatusPillBadge(title: status.uppercased(), icon: "clock.fill", foreground: colors.warning, background: colors.warningSoft)
        }
    }

    private func paymentBadge(_ paymentStatus: String, colors: AppColors) -> some View {
        switch paymentStatus.uppercased() {
        case "PAID", "COMPLETED", "SUCCESS":
            return StatusPillBadge(title: "PAID", icon: "banknote.fill", foreground: colors.success, background: colors.successSoft)
        case "FAILED", "REFUNDED":
            return StatusPillBadge(title: paymentStatus.uppercased(), icon: "exclamationmark.circle.fill", foreground: colors.error, background: colors.errorSoft)
        default:
            return StatusPillBadge(title: paymentStatus.uppercased(), icon: "hourglass", foreground: colors.warning, background: colors.warningSoft)
        }
    }

    private func loadAppointments() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let resp = try await APIService.shared.getAdminAppointments()
            appointments = resp.data ?? []
        } catch is CancellationError {
            // Ignore cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - 5. Admin Templates View & Profile Integration

public struct AdminTemplatesView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    public var onCreated: (() -> Void)?

    @State private var title: String = ""
    @State private var titleNepali: String = ""
    @State private var category: String = "Contracts"
    @State private var contentSnippet: String = ""
    @State private var fileSize: String = ""
    @State private var downloadUrl: String = ""
    @State private var isSubmitting: Bool = false
    @State private var errorMessage: String?
    @State private var createdTemplate: DocumentItem?

    private let categories = ["Contracts", "Property", "Family", "Corporate", "Criminal", "Court Filings", "General"]

    public init(onCreated: (() -> Void)? = nil) {
        self.onCreated = onCreated
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppTheme.spacingMD) {
                    if let errorMessage {
                        ErrorStateBanner(message: errorMessage)
                    }

                    if let createdTemplate {
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(colors.success)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Template Published")
                                    .font(.subheadline.bold())
                                    .foregroundColor(colors.textPrimary)
                                Text("\"\(createdTemplate.title)\" is now available in Legal Vault.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(colors.successSoft)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        Text("TEMPLATE DETAILS")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Title (English) *")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textSecondary)
                            TextField("e.g. Commercial Lease Agreement", text: $title)
                                .padding(12)
                                .background(colors.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Title (Nepali)")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textSecondary)
                            TextField("e.g. व्यावसायिक भाडा सम्झौता", text: $titleNepali)
                                .padding(12)
                                .background(colors.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Category")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textSecondary)
                            Picker("Category", selection: $category) {
                                ForEach(categories, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                            .background(colors.inputBackground)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Content / Snippet")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textSecondary)
                            TextEditor(text: $contentSnippet)
                                .frame(minHeight: 110)
                                .padding(8)
                                .background(colors.inputBackground)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                        }

                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("File Size")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(colors.textSecondary)
                                TextField("e.g. 140 KB", text: $fileSize)
                                    .padding(12)
                                    .background(colors.inputBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Download URL")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(colors.textSecondary)
                                TextField("https://...", text: $downloadUrl)
                                    .keyboardType(.URL)
                                    .textInputAutocapitalization(.never)
                                    .padding(12)
                                    .background(colors.inputBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                            }
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)

                    Button {
                        Task { await submitTemplate() }
                    } label: {
                        HStack(spacing: 8) {
                            if isSubmitting {
                                ProgressView().tint(colors.textInverse)
                            } else {
                                Image(systemName: "doc.badge.plus")
                                Text("Publish Official Template")
                            }
                        }
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textInverse)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [colors.gradientStart, colors.gradientEnd],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(isSubmitting || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Official Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func submitTemplate() async {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        let nepali = titleNepali.trimmingCharacters(in: .whitespacesAndNewlines)
        let snippet = contentSnippet.trimmingCharacters(in: .whitespacesAndNewlines)
        let size = fileSize.trimmingCharacters(in: .whitespacesAndNewlines)
        let url = downloadUrl.trimmingCharacters(in: .whitespacesAndNewlines)

        let payload = CreateAdminTemplateRequest(
            title: trimmedTitle,
            titleNepali: nepali.isEmpty ? nil : nepali,
            category: category,
            contentSnippet: snippet.isEmpty ? nil : snippet,
            fileSize: size.isEmpty ? nil : size,
            downloadUrl: url.isEmpty ? nil : url
        )

        do {
            let resp = try await APIService.shared.createAdminTemplate(payload)
            createdTemplate = resp.data
            title = ""
            titleNepali = ""
            contentSnippet = ""
            fileSize = ""
            downloadUrl = ""
            onCreated?()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

public struct AdminProfileTabView: View {
    @State private var showTemplates: Bool = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ProfileView()
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showTemplates = true
                        } label: {
                            Label("New Template", systemImage: "doc.badge.plus")
                        }
                    }
                }
                .sheet(isPresented: $showTemplates) {
                    AdminTemplatesView()
                }
        }
    }
}

// MARK: - Shared Admin Subcomponents & Helpers

private struct AdminBentoTile: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let tint: Color
    let softTint: Color
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(softTint)
                            .frame(width: 34, height: 34)
                        Image(systemName: icon)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(tint)
                    }
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.caption2.bold())
                        .foregroundColor(colors.textMuted)
                }

                Text(value)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.bold())
                        .foregroundColor(colors.textPrimary)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(colors.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .elevatedCard(colors: colors, padding: 14)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

private struct AdminShortcutRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color
    let softTint: Color
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(softTint)
                        .frame(width: 42, height: 42)
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(tint)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(colors.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundColor(colors.textMuted)
            }
            .elevatedCard(colors: colors, padding: 12)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

private struct AdminSearchBar: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var text: String
    let placeholder: String

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(colors.textMuted)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(colors.textMuted)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(colors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct AdminFilterStrip: View {
    @Environment(\.colorScheme) private var colorScheme
    let items: [String]
    @Binding var selected: String
    let countProvider: (String) -> Int

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    let isSelected = selected == item
                    let badgeCount = countProvider(item)
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            selected = item
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Text(item)
                                .font(.caption.weight(.semibold))
                            if badgeCount > 0 {
                                Text("\(badgeCount)")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 1)
                                    .background(isSelected ? Color.white.opacity(0.22) : colors.primarySoft)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(isSelected ? colors.primary : colors.cardBackground)
                        .foregroundColor(isSelected ? colors.textInverse : colors.textSecondary)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(isSelected ? colors.primary : colors.cardBorder, lineWidth: 1)
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                }
            }
            .padding(.horizontal, AppTheme.spacingMD)
        }
    }
}

private struct ApproveVerificationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let request: AdminVerificationRequestItem
    @Binding var hourlyRateText: String
    let isSubmitting: Bool
    let onApprove: (Double?) -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Approve Bar Council verification for \(request.lawyer?.fullName ?? request.lawyerName ?? "this advocate")?")
                    .font(.subheadline)
                    .foregroundColor(colors.textSecondary)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Hourly Rate (NPR, optional)")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(colors.textSecondary)
                    TextField("e.g. 2500", text: $hourlyRateText)
                        .keyboardType(.decimalPad)
                        .padding(12)
                        .background(colors.inputBackground)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))
                }

                Button {
                    let rate = Double(hourlyRateText.trimmingCharacters(in: .whitespacesAndNewlines))
                    onApprove(rate)
                } label: {
                    HStack {
                        if isSubmitting { ProgressView().tint(colors.textInverse) }
                        Text("Confirm Approval")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(colors.success)
                    .foregroundColor(colors.textInverse)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                }
                .disabled(isSubmitting)

                Spacer()
            }
            .padding(AppTheme.spacingMD)
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Approve Advocate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

private struct RejectVerificationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let request: AdminVerificationRequestItem
    @Binding var reasonText: String
    let isSubmitting: Bool
    let onReject: (String?) -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Provide a clear reason for rejecting \(request.lawyer?.fullName ?? request.lawyerName ?? "this advocate")'s submission.")
                    .font(.subheadline)
                    .foregroundColor(colors.textSecondary)

                TextEditor(text: $reasonText)
                    .frame(minHeight: 100)
                    .padding(8)
                    .background(colors.inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusInput, style: .continuous))

                Button {
                    onReject(reasonText)
                } label: {
                    HStack {
                        if isSubmitting { ProgressView().tint(colors.textInverse) }
                        Text("Confirm Rejection")
                    }
                    .font(.subheadline.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(colors.error)
                    .foregroundColor(colors.textInverse)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                }
                .disabled(isSubmitting)

                Spacer()
            }
            .padding(AppTheme.spacingMD)
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Reject Submission")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

private func formattedNPR(_ amount: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.maximumFractionDigits = 0
    let num = formatter.string(from: NSNumber(value: amount)) ?? "\(Int(amount))"
    return "NPR \(num)"
}

private func formattedCompactNPR(_ amount: Double) -> String {
    if amount >= 1_000_000 {
        return String(format: "NPR %.1fM", amount / 1_000_000)
    } else if amount >= 1_000 {
        return String(format: "NPR %.1fK", amount / 1_000)
    }
    return "NPR \(Int(amount))"
}

private func initialsFrom(_ name: String) -> String {
    let parts = name.split(separator: " ").prefix(2)
    let letters = parts.compactMap { $0.first.map(String.init) }.joined().uppercased()
    return letters.isEmpty ? "NA" : letters
}
