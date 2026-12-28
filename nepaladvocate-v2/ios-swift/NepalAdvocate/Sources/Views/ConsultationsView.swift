import SwiftUI

public struct ConsultationsView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var appointments: [AppointmentItem] = []
    @State private var selectedFilter: String = "All"
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    private let filters = ["All", "Pending", "Confirmed", "Completed", "Cancelled"]

    public init() {}

    private var filteredAppointments: [AppointmentItem] {
        if selectedFilter == "All" { return appointments }
        return appointments.filter { $0.status.lowercased() == selectedFilter.lowercased() }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(filters, id: \.self) { filter in
                            let isSelected = selectedFilter == filter
                            Button {
                                selectedFilter = filter
                            } label: {
                                Text(filter)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(isSelected ? colors.primary : colors.cardBackground)
                                    .foregroundColor(isSelected ? colors.textInverse : colors.textSecondary)
                                    .cornerRadius(AppTheme.cornerRadiusPill)
                                    .overlay(
                                        Capsule().stroke(isSelected ? colors.primary : colors.cardBorder, lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.spacingMD)
                    .padding(.vertical, 10)
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        if isLoading && appointments.isEmpty {
                            ProgressView("Loading consultations...")
                                .padding(.top, 48)
                        } else if let errorMessage, appointments.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "exclamationmark.triangle")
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
                            .padding(.top, 48)
                        } else if filteredAppointments.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.textMuted)
                                Text("No \(selectedFilter == "All" ? "" : selectedFilter) Consultations")
                                    .font(.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Book a verified advocate from the Lawyers tab to get started.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 56)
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
                    await fetchAppointments()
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
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateStatus(id: String, status: String) async {
        do {
            let response = try await APIService.shared.updateAppointmentStatus(id: id, status: status)
            if let updated = response.data,
               let idx = appointments.firstIndex(where: { $0.id == id }) {
                appointments[idx] = updated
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

    private var statusLower: String { appointment.status.lowercased() }

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        let statusColor: Color = {
            switch statusLower {
            case "confirmed", "completed": return colors.success
            case "cancelled": return colors.error
            default: return colors.warning
            }
        }()

        let statusSoft: Color = {
            switch statusLower {
            case "confirmed", "completed": return colors.successSoft
            case "cancelled": return colors.errorSoft
            default: return colors.warningSoft
            }
        }()

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(isLawyer ? appointment.clientName : appointment.lawyerName)
                        .font(.headline)
                        .foregroundColor(colors.textPrimary)
                    Text(appointment.specialization)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                }

                Spacer()

                Text(appointment.status.uppercased())
                    .font(.caption2.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(statusSoft)
                    .foregroundColor(statusColor)
                    .cornerRadius(AppTheme.cornerRadiusPill)
            }

            HStack(spacing: 16) {
                Label(appointment.date, systemImage: "calendar")
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)

                Label(appointment.timeSlot, systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)

                Spacer()

                Text("NPR \(Int(appointment.fee))")
                    .font(.caption.bold())
                    .foregroundColor(colors.primary)
            }

            if let notes = appointment.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(colors.inputBackground)
                    .cornerRadius(10)
            }

            HStack(spacing: 8) {
                Text("\(appointment.paymentMethod) • \(appointment.paymentStatus)")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(colors.textMuted)

                Spacer()

                if let zoom = appointment.zoomMeetingUrl, let url = URL(string: zoom) {
                    Link(destination: url) {
                        Label("Join Video", systemImage: "video.fill")
                            .font(.caption.bold())
                            .foregroundColor(colors.textInverse)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(colors.accent)
                            .cornerRadius(AppTheme.cornerRadiusButton)
                    }
                }
            }

            if statusLower == "pending" || statusLower == "confirmed" {
                Divider().background(colors.divider)

                HStack(spacing: 10) {
                    if isLawyer && statusLower == "pending" {
                        Button("Confirm") {
                            onUpdateStatus("CONFIRMED")
                        }
                        .font(.caption.bold())
                        .foregroundColor(colors.textInverse)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(colors.success)
                        .cornerRadius(AppTheme.cornerRadiusButton)
                    }

                    if isLawyer && statusLower == "confirmed" {
                        Button("Mark Completed") {
                            onUpdateStatus("COMPLETED")
                        }
                        .font(.caption.bold())
                        .foregroundColor(colors.textInverse)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(colors.primary)
                        .cornerRadius(AppTheme.cornerRadiusButton)
                    }

                    Spacer()

                    Button("Cancel") {
                        onUpdateStatus("CANCELLED")
                    }
                    .font(.caption.bold())
                    .foregroundColor(colors.error)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(colors.errorSoft)
                    .cornerRadius(AppTheme.cornerRadiusButton)
                }
            }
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
