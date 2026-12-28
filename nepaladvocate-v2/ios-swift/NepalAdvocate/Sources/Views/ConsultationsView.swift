import SwiftUI

public struct ConsultationsView: View {
    @EnvironmentObject private var authManager: AuthManager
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

    private func count(for filter: String) -> Int {
        if filter == "All" { return appointments.count }
        return appointments.filter { $0.status.lowercased() == filter.lowercased() }.count
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                // Filter Strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { filter in
                            let isSelected = selectedFilter == filter
                            let badgeCount = count(for: filter)
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    selectedFilter = filter
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Text(filter)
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
                    .padding(.vertical, 10)
                }
                .background(colors.surface)

                Divider().background(colors.divider)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        if isLoading && appointments.isEmpty {
                            ProgressView("Loading consultations...")
                                .padding(.top, 56)
                        } else if let errorMessage, appointments.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.warning)
                                Text(errorMessage)
                                    .font(.subheadline)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                                Button("Retry") {
                                    Task { await fetchAppointments() }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .padding(.top, 56)
                        } else if filteredAppointments.isEmpty {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(colors.primarySoft)
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "calendar.badge.exclamationmark")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                }
                                Text("No \(selectedFilter == "All" ? "" : selectedFilter) Consultations")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Book a verified advocate from the Advocates tab to schedule your consultation.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 24)
                            }
                            .padding(.top, 64)
                        } else {
                            ForEach(filteredAppointments) { item in
                                AppointmentCard(
                                    appointment: item,
                                    isLawyer: authManager.currentUser?.isLawyer ?? false
                                ) { newStatus in
                                    Task { await updateStatus(id: item.id, status: newStatus) }
                                }
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .refreshable {
                    await Task { await fetchAppointments() }.value
                }
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Consultations")
            .task {
                if appointments.isEmpty {
                    await fetchAppointments()
                }
            }
        }
    }

    private func fetchAppointments() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.getMyAppointments()
            appointments = response.data ?? []
        } catch is CancellationError {
            // Ignore SwiftUI refresh/task cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateStatus(id: String, status: String) async {
        do {
            let response = try await APIService.shared.updateAppointmentStatus(id: id, status: status)
            if let updated = response.data,
               let idx = appointments.firstIndex(where: { $0.id == id }) {
                withAnimation {
                    appointments[idx] = updated
                }
            } else {
                await fetchAppointments()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct AppointmentCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let appointment: AppointmentItem
    let isLawyer: Bool
    let onUpdateStatus: (String) -> Void

    @State private var showCancelConfirm: Bool = false

    private var statusLower: String { appointment.status.lowercased() }

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let counterpartName = isLawyer ? appointment.clientName : appointment.lawyerName

        let statusColor: Color = {
            switch statusLower {
            case "confirmed", "completed": return colors.success
            case "upcoming": return colors.accent
            case "cancelled", "rejected": return colors.error
            default: return colors.warning
            }
        }()

        let statusSoft: Color = {
            switch statusLower {
            case "confirmed", "completed": return colors.successSoft
            case "upcoming": return colors.primarySoft
            case "cancelled", "rejected": return colors.errorSoft
            default: return colors.warningSoft
            }
        }()

        let statusIcon: String = {
            switch statusLower {
            case "confirmed", "completed": return "checkmark.circle.fill"
            case "upcoming": return "clock.badge.checkmark"
            case "cancelled", "rejected": return "xmark.circle.fill"
            default: return "hourglass"
            }
        }()

        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                AvatarBadgeView(
                    imageURL: nil,
                    initials: String(counterpartName.prefix(2)).uppercased(),
                    size: 46
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(counterpartName)
                        .font(AppTypography.headline)
                        .foregroundColor(colors.textPrimary)
                        .lineLimit(1)
                    Text(appointment.specialization)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                        .lineLimit(1)
                }

                Spacer()

                StatusPillBadge(
                    title: appointment.status.uppercased(),
                    icon: statusIcon,
                    foreground: statusColor,
                    background: statusSoft
                )
            }

            // Schedule & Fee Bar
            HStack(spacing: 12) {
                Label(appointment.date, systemImage: "calendar")
                    .font(.caption.weight(.medium))
                    .foregroundColor(colors.textSecondary)

                Label(appointment.timeSlot, systemImage: "clock")
                    .font(.caption.weight(.medium))
                    .foregroundColor(colors.textSecondary)

                Spacer()

                Text("NPR \(Int(appointment.fee))")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(colors.primarySoft)
                    .foregroundColor(colors.primary)
                    .clipShape(Capsule())
            }
            .padding(10)
            .background(colors.elevatedSurface)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            if let notes = appointment.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(colors.inputBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            HStack(spacing: 8) {
                Label("\(appointment.paymentMethod) • \(appointment.paymentStatus)", systemImage: "creditcard")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(colors.textMuted)

                Spacer()

                if let zoom = appointment.zoomMeetingUrl, let url = URL(string: zoom) {
                    Link(destination: url) {
                        Label("Join Video", systemImage: "video.fill")
                            .font(.caption.bold())
                            .foregroundColor(colors.textInverse)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(colors.accent)
                            .clipShape(Capsule())
                    }
                }
            }

            if statusLower == "pending" || statusLower == "confirmed" || statusLower == "upcoming" {
                Divider().background(colors.divider)

                HStack(spacing: 10) {
                    if isLawyer && statusLower == "pending" {
                        Button {
                            onUpdateStatus("CONFIRMED")
                        } label: {
                            Label("Confirm", systemImage: "checkmark")
                                .font(.caption.bold())
                                .foregroundColor(colors.textInverse)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(colors.success)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }

                    if isLawyer && (statusLower == "confirmed" || statusLower == "upcoming") {
                        Button {
                            onUpdateStatus("COMPLETED")
                        } label: {
                            Label("Complete", systemImage: "checkmark.seal.fill")
                                .font(.caption.bold())
                                .foregroundColor(colors.textInverse)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(colors.primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }

                    Spacer()

                    Button {
                        showCancelConfirm = true
                    } label: {
                        Text("Cancel")
                            .font(.caption.bold())
                            .foregroundColor(colors.error)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(colors.errorSoft)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(ScalePressButtonStyle())
                }
            }
        }
        .elevatedCard(colors: colors, padding: 16)
        .alert("Cancel Consultation?", isPresented: $showCancelConfirm) {
            Button("Keep Booking", role: .cancel) {}
            Button("Cancel Session", role: .destructive) {
                onUpdateStatus("CANCELLED")
            }
        } message: {
            Text("Are you sure you want to cancel this consultation with \(counterpartName)?")
        }
    }
}
