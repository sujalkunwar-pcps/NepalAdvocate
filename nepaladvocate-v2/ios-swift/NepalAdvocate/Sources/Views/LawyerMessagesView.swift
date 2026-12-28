import SwiftUI

// MARK: - Lawyer Active Clients & Messages View

public struct LawyerMessagesView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var appointments: [AppointmentItem] = []
    @State private var conversations: [ChatConversation] = []
    @State private var isLoading: Bool = false
    @State private var searchText: String = ""
    @State private var selectedFilter: ClientFilter = .all
    @State private var selectedConversation: ChatConversation?
    @State private var selectedAppointmentForChat: AppointmentItem?
    @State private var errorMessage: String?

    private enum ClientFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case active = "Active"
        case pending = "Pending"
        case completed = "Completed"
        var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: AppTheme.spacingMD) {
                    // Summary Strip
                    HStack(spacing: 10) {
                        SummaryStatChip(
                            title: "Active Clients",
                            value: "\(uniqueClientEntries.count)",
                            icon: "person.2.fill",
                            tint: colors.primary,
                            soft: colors.primarySoft
                        )
                        SummaryStatChip(
                            title: "Chats",
                            value: "\(conversations.count)",
                            icon: "bubble.left.and.bubble.right.fill",
                            tint: colors.accent,
                            soft: colors.accent.opacity(0.14)
                        )
                        SummaryStatChip(
                            title: "Pending",
                            value: "\(appointments.filter { $0.status.uppercased() == "PENDING" }.count)",
                            icon: "clock.badge.exclamationmark",
                            tint: colors.warning,
                            soft: colors.warningSoft
                        )
                    }

                    // Search Bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(colors.textMuted)
                        TextField("Search active clients or messages...", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(colors.textMuted)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(colors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(colors.cardBorder, lineWidth: 1))

                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ClientFilter.allCases) { filter in
                                let isSelected = selectedFilter == filter
                                Button {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                                        selectedFilter = filter
                                    }
                                } label: {
                                    Text(filter.rawValue)
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(isSelected ? colors.textInverse : colors.textSecondary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(isSelected ? colors.primary : colors.cardBackground)
                                        .clipShape(Capsule())
                                        .overlay(
                                            Capsule().stroke(isSelected ? Color.clear : colors.cardBorder, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if let errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(colors.error)
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(colors.error)
                            Spacer()
                        }
                        .padding(12)
                        .background(colors.errorSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    if isLoading && uniqueClientEntries.isEmpty && conversations.isEmpty {
                        ProgressView("Loading client messages...")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 48)
                    } else if filteredEntries.isEmpty {
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(colors.primarySoft)
                                    .frame(width: 72, height: 72)
                                Image(systemName: "bubble.left.and.text.bubble.right")
                                    .font(.title)
                                    .foregroundColor(colors.primary)
                            }
                            Text("No Active Clients Found")
                                .font(AppTypography.headline)
                                .foregroundColor(colors.textPrimary)
                            Text("Clients who book consultations with you will appear here so you can message and manage their cases.")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 44)
                        .elevatedCard(colors: colors, padding: 20)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredEntries) { entry in
                                ActiveClientRow(
                                    entry: entry,
                                    onOpenChat: {
                                        Task { await openChat(for: entry) }
                                    },
                                    onUpdateStatus: { newStatus in
                                        if let aptId = entry.latestAppointment?.id {
                                            Task { await updateStatus(appointmentId: aptId, status: newStatus) }
                                        }
                                    }
                                )
                            }
                        }
                    }
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Client Messages")
            .refreshable {
                await Task { await loadData() }.value
            }
            .task {
                await loadData()
            }
            .sheet(item: $selectedConversation) { convo in
                ClientConversationDetailView(
                    conversation: convo,
                    appointment: selectedAppointmentForChat,
                    onStatusUpdated: {
                        Task { await loadData() }
                    }
                )
            }
        }
    }

    private struct ActiveClientEntry: Identifiable {
        let id: String
        let clientId: String
        let clientName: String
        let latestAppointment: AppointmentItem?
        let conversation: ChatConversation?
        var status: String { latestAppointment?.status ?? "ACTIVE" }
    }

    private var uniqueClientEntries: [ActiveClientEntry] {
        var byClientId: [String: ActiveClientEntry] = [:]

        let groupedApts = Dictionary(grouping: appointments) { $0.clientId }
        for (clientId, apts) in groupedApts {
            let sorted = apts.sorted { ($0.createdAt ?? $0.date) > ($1.createdAt ?? $1.date) }
            let latest = sorted.first
            let convo = conversations.first { $0.clientId == clientId }
            byClientId[clientId] = ActiveClientEntry(
                id: clientId,
                clientId: clientId,
                clientName: convo?.clientName ?? latest?.clientName ?? "Client",
                latestAppointment: latest,
                conversation: convo
            )
        }

        for convo in conversations where byClientId[convo.clientId] == nil {
            byClientId[convo.clientId] = ActiveClientEntry(
                id: convo.clientId,
                clientId: convo.clientId,
                clientName: convo.clientName,
                latestAppointment: nil,
                conversation: convo
            )
        }

        return byClientId.values.sorted { a, b in
            let aDate = a.conversation?.lastMessageAt ?? a.latestAppointment?.createdAt ?? ""
            let bDate = b.conversation?.lastMessageAt ?? b.latestAppointment?.createdAt ?? ""
            return aDate > bDate
        }
    }

    private var filteredEntries: [ActiveClientEntry] {
        uniqueClientEntries.filter { entry in
            let matchesFilter: Bool = {
                switch selectedFilter {
                case .all: return true
                case .active:
                    let s = entry.status.uppercased()
                    return s == "CONFIRMED" || s == "UPCOMING" || s == "ACTIVE"
                case .pending:
                    return entry.status.uppercased() == "PENDING"
                case .completed:
                    return entry.status.uppercased() == "COMPLETED"
                }
            }()

            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matchesSearch = q.isEmpty
                || entry.clientName.lowercased().contains(q)
                || (entry.conversation?.lastMessage?.lowercased().contains(q) ?? false)
                || (entry.latestAppointment?.notes?.lowercased().contains(q) ?? false)

            return matchesFilter && matchesSearch
        }
    }

    private func loadData() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            async let aptResp = APIService.shared.getMyAppointments()
            async let convResp = APIService.shared.getConversations()
            let (apts, convs) = try await (aptResp, convResp)
            self.appointments = apts.data ?? []
            self.conversations = convs.data ?? []
        } catch is CancellationError {
            // Ignore SwiftUI refresh/task cancellation
        } catch let error as APIError {
            self.errorMessage = error.errorDescription
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    private func openChat(for entry: ActiveClientEntry) async {
        if let existing = entry.conversation {
            selectedAppointmentForChat = entry.latestAppointment
            selectedConversation = existing
            return
        }
        do {
            let resp = try await APIService.shared.createConversation(
                clientId: entry.clientId,
                appointmentId: entry.latestAppointment?.id
            )
            if let convo = resp.data {
                if !conversations.contains(where: { $0.id == convo.id }) {
                    conversations.insert(convo, at: 0)
                }
                selectedAppointmentForChat = entry.latestAppointment
                selectedConversation = convo
            }
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateStatus(appointmentId: String, status: String) async {
        do {
            _ = try await APIService.shared.updateAppointmentStatus(id: appointmentId, status: status)
            await loadData()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private struct SummaryStatChip: View {
        @Environment(\.colorScheme) private var colorScheme
        let title: String
        let value: String
        let icon: String
        let tint: Color
        let soft: Color

        var body: some View {
            let colors = AppTheme.colors(for: colorScheme)
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.bold())
                    .foregroundColor(tint)
                    .padding(6)
                    .background(soft)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                Text(value)
                    .font(.title3.bold())
                    .foregroundColor(colors.textPrimary)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .elevatedCard(colors: colors, padding: 12)
        }
    }

    private struct ActiveClientRow: View {
        @Environment(\.colorScheme) private var colorScheme
        let entry: ActiveClientEntry
        let onOpenChat: () -> Void
        let onUpdateStatus: (String) -> Void

        var body: some View {
            let colors = AppTheme.colors(for: colorScheme)
            let initials = String(entry.clientName.split(separator: " ").prefix(2).compactMap(\.first)).uppercased()

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    AvatarBadgeView(
                        imageURL: nil,
                        initials: initials.isEmpty ? "CL" : initials,
                        size: 48
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.clientName)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(colors.textPrimary)
                                .lineLimit(1)
                            Spacer()
                            StatusPillBadge(
                                title: entry.status.uppercased(),
                                icon: "circle.fill",
                                foreground: statusColor(colors: colors, status: entry.status),
                                background: statusBg(colors: colors, status: entry.status)
                            )
                        }

                        if let apt = entry.latestAppointment {
                            Text("\(apt.date) • \(apt.timeSlot) • NPR \(Int(apt.fee))")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                                .lineLimit(1)
                        }

                        Text(entry.conversation?.lastMessage ?? entry.latestAppointment?.notes ?? "Tap Message to start chatting with your client")
                            .font(.caption)
                            .foregroundColor(colors.textMuted)
                            .lineLimit(2)
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        onOpenChat()
                    } label: {
                        Label("Open Chat", systemImage: "bubble.right.fill")
                            .font(.caption.bold())
                            .foregroundColor(colors.textInverse)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(
                                LinearGradient(
                                    colors: [colors.gradientStart, colors.gradientEnd],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(ScalePressButtonStyle())

                    if let apt = entry.latestAppointment {
                        Menu {
                            if apt.status.uppercased() == "PENDING" {
                                Button("Confirm Consultation", systemImage: "checkmark.circle") {
                                    onUpdateStatus("CONFIRMED")
                                }
                            }
                            if apt.status.uppercased() != "COMPLETED" {
                                Button("Mark Completed", systemImage: "checkmark.seal") {
                                    onUpdateStatus("COMPLETED")
                                }
                            }
                            if apt.status.uppercased() != "CANCELLED" {
                                Button("Cancel Consultation", systemImage: "xmark.circle", role: .destructive) {
                                    onUpdateStatus("CANCELLED")
                                }
                            }
                        } label: {
                            Label("Manage", systemImage: "slider.horizontal.3")
                                .font(.caption.bold())
                                .foregroundColor(colors.primary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(colors.primarySoft)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
            }
            .elevatedCard(colors: colors, padding: 14)
        }

        private func statusColor(colors: AppColors, status: String) -> Color {
            switch status.uppercased() {
            case "CONFIRMED", "COMPLETED": return colors.success
            case "PENDING": return colors.warning
            case "CANCELLED", "REJECTED": return colors.error
            default: return colors.primary
            }
        }

        private func statusBg(colors: AppColors, status: String) -> Color {
            switch status.uppercased() {
            case "CONFIRMED", "COMPLETED": return colors.successSoft
            case "PENDING": return colors.warningSoft
            case "CANCELLED", "REJECTED": return colors.errorSoft
            default: return colors.primarySoft
            }
        }
    }
}

// MARK: - Shared Client-Lawyer Conversation Detail Sheet

public struct ClientConversationDetailView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    public let conversation: ChatConversation
    public let appointment: AppointmentItem?
    public let onStatusUpdated: (() -> Void)?

    @State private var messages: [ClientChatMessage] = []
    @State private var draftMessage: String = ""
    @State private var isLoading: Bool = false
    @State private var isSending: Bool = false
    @State private var errorMessage: String?

    public init(
        conversation: ChatConversation,
        appointment: AppointmentItem? = nil,
        onStatusUpdated: (() -> Void)? = nil
    ) {
        self.conversation = conversation
        self.appointment = appointment
        self.onStatusUpdated = onStatusUpdated
    }

    private var peerName: String {
        let isLawyer = authManager.currentUser?.isLawyer ?? false
        return isLawyer ? conversation.clientName : conversation.lawyerName
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                if let apt = appointment {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Consultation: \(apt.date) • \(apt.timeSlot)")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textPrimary)
                            Text("Status: \(apt.status.uppercased()) • Fee: NPR \(Int(apt.fee))")
                                .font(.caption2)
                                .foregroundColor(colors.textSecondary)
                        }
                        Spacer()
                        if authManager.currentUser?.isLawyer == true && apt.status.uppercased() == "PENDING" {
                            Button("Confirm") {
                                Task {
                                    _ = try? await APIService.shared.updateAppointmentStatus(id: apt.id, status: "CONFIRMED")
                                    onStatusUpdated?()
                                }
                            }
                            .font(.caption.bold())
                            .foregroundColor(colors.textInverse)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(colors.success)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(colors.cardBackground)
                    .overlay(Divider().background(colors.divider), alignment: .bottom)
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(colors.error)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(colors.errorSoft)
                }

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            if isLoading && messages.isEmpty {
                                ProgressView("Loading messages...")
                                    .padding(.top, 40)
                            } else if messages.isEmpty {
                                VStack(spacing: 8) {
                                    Image(systemName: "bubble.left.and.bubble.right")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                    Text("Start a conversation with \(peerName)")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(colors.textSecondary)
                                }
                                .padding(.top, 60)
                            } else {
                                ForEach(messages) { msg in
                                    let isMine = msg.senderId == authManager.currentUser?.id
                                    HStack {
                                        if isMine { Spacer(minLength: 48) }
                                        VStack(alignment: isMine ? .trailing : .leading, spacing: 4) {
                                            Text(msg.content)
                                                .font(.subheadline)
                                                .foregroundColor(isMine ? colors.textInverse : colors.textPrimary)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(isMine ? colors.primary : colors.cardBackground)
                                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                        .stroke(isMine ? Color.clear : colors.cardBorder, lineWidth: 1)
                                                )
                                            Text(msg.senderName)
                                                .font(.caption2)
                                                .foregroundColor(colors.textMuted)
                                        }
                                        if !isMine { Spacer(minLength: 48) }
                                    }
                                    .id(msg.id)
                                }
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation { proxy.scrollTo(lastId, anchor: .bottom) }
                        }
                    }
                }

                // Composer
                HStack(spacing: 10) {
                    TextField("Write a message...", text: $draftMessage, axis: .vertical)
                        .lineLimit(1...4)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(colors.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(colors.cardBorder, lineWidth: 1))

                    Button {
                        Task { await send() }
                    } label: {
                        Image(systemName: isSending ? "hourglass" : "arrow.up.circle.fill")
                            .font(.system(size: 34))
                            .foregroundColor(
                                draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? colors.textMuted
                                    : colors.primary
                            )
                    }
                    .disabled(isSending || draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(colors.background)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle(peerName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                await loadMessages()
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 4_000_000_000)
                    await loadMessages(silent: true)
                }
            }
        }
    }

    private func loadMessages(silent: Bool = false) async {
        if !silent { isLoading = true }
        defer { if !silent { isLoading = false } }
        do {
            let resp = try await APIService.shared.getChatMessages(conversationId: conversation.id)
            if let list = resp.data {
                messages = list
            }
        } catch let error as APIError {
            if !silent { errorMessage = error.errorDescription }
        } catch {
            if !silent { errorMessage = error.localizedDescription }
        }
    }

    private func send() async {
        let trimmed = draftMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isSending = true
        defer { isSending = false }
        do {
            let resp = try await APIService.shared.sendChatMessage(conversationId: conversation.id, content: trimmed)
            draftMessage = ""
            if let msg = resp.data {
                messages.append(msg)
            } else {
                await loadMessages(silent: true)
            }
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
