import SwiftUI

public struct LawyersView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var lawyers: [LawyerItem] = []
    @State private var searchText: String = ""
    @State private var selectedSpecialization: String = "All"
    @State private var verifiedOnly: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var selectedLawyerForBooking: LawyerItem?

    private let specializations = [
        "All",
        "Criminal Law",
        "Corporate Law",
        "Family Law",
        "Property & Land",
        "Cyber Law",
        "Labor Law"
    ]

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                // Filter Strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button {
                            verifiedOnly.toggle()
                            Task { await fetchLawyers() }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: verifiedOnly ? "checkmark.seal.fill" : "checkmark.seal")
                                Text("Verified")
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(verifiedOnly ? colors.successSoft : colors.cardBackground)
                            .foregroundColor(verifiedOnly ? colors.success : colors.textSecondary)
                            .cornerRadius(AppTheme.cornerRadiusPill)
                            .overlay(
                                Capsule().stroke(verifiedOnly ? colors.success : colors.cardBorder, lineWidth: 1)
                            )
                        }

                        ForEach(specializations, id: \.self) { spec in
                            let isSelected = selectedSpecialization == spec
                            Button {
                                selectedSpecialization = spec
                                Task { await fetchLawyers() }
                            } label: {
                                Text(spec)
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 12)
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

                // Content List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        if isLoading && lawyers.isEmpty {
                            ProgressView("Finding verified advocates...")
                                .padding(.top, 48)
                        } else if let errorMessage, lawyers.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "wifi.exclamationmark")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.warning)
                                Text(errorMessage)
                                    .font(.subheadline)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                                Button("Retry") {
                                    Task { await fetchLawyers() }
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .padding(.top, 48)
                        } else if lawyers.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "person.2.slash")
                                    .font(.largeTitle)
                                    .foregroundColor(colors.textMuted)
                                Text("No Advocates Found")
                                    .font(.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Try adjusting your search or specialization filter.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                            }
                            .padding(.top, 56)
                        } else {
                            ForEach(lawyers) { lawyer in
                                LawyerCard(lawyer: lawyer) {
                                    selectedLawyerForBooking = lawyer
                                }
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .refreshable {
                    await fetchLawyers()
                }
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Advocates")
            .searchable(text: $searchText, prompt: "Search name, location, or law...")
            .onSubmit(of: .search) {
                Task { await fetchLawyers() }
            }
            .onChange(of: searchText) { newValue in
                if newValue.isEmpty {
                    Task { await fetchLawyers() }
                }
            }
            .task {
                if lawyers.isEmpty {
                    await fetchLawyers()
                }
            }
            .sheet(item: $selectedLawyerForBooking) { lawyer in
                BookConsultationSheet(lawyer: lawyer)
            }
        }
    }

    private func fetchLawyers() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.getLawyers(
                search: searchText,
                specialization: selectedSpecialization,
                verifiedOnly: verifiedOnly
            )
            lawyers = response.data ?? []
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct LawyerCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let lawyer: LawyerItem
    let onBook: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(colors.primarySoft)
                        .frame(width: 52, height: 52)
                    Text(String(lawyer.name.prefix(2)).uppercased())
                        .font(.headline.bold())
                        .foregroundColor(colors.primary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(lawyer.name)
                            .font(.headline)
                            .foregroundColor(colors.textPrimary)
                        if lawyer.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.subheadline)
                                .foregroundColor(colors.success)
                        }
                    }

                    Text(lawyer.specialization)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(colors.primarySoft)
                        .foregroundColor(colors.primary)
                        .cornerRadius(AppTheme.cornerRadiusPill)
                }

                Spacer()
            }

            if let bio = lawyer.bio, !bio.isEmpty {
                Text(bio)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(2)
            }

            HStack(spacing: 14) {
                Label(String(format: "%.1f", lawyer.rating), systemImage: "star.fill")
                    .font(.caption.bold())
                    .foregroundColor(colors.warning)

                Label("\(lawyer.experience) yrs", systemImage: "briefcase")
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)

                Label(lawyer.officeLocation, systemImage: "mappin.and.ellipse")
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(1)
            }

            Divider().background(colors.divider)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Consultation Fee")
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
                    Text("NPR \(Int(lawyer.hourlyRate)) / hr")
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textPrimary)
                }

                Spacer()

                Button(action: onBook) {
                    Text("Book Session")
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textInverse)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(colors.primary)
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

public struct BookConsultationSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    public let lawyer: LawyerItem

    @State private var selectedDate: Date = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    @State private var selectedTimeSlot: String = "10:00 AM"
    @State private var paymentMethod: String = "ESEWA"
    @State private var notes: String = ""
    @State private var isSubmitting: Bool = false
    @State private var errorMessage: String?
    @State private var bookingConfirmed: Bool = false

    private let timeSlots = ["10:00 AM", "11:30 AM", "02:00 PM", "04:00 PM"]
    private let paymentMethods = ["ESEWA", "KHALTI", "CASH"]

    public init(lawyer: LawyerItem) {
        self.lawyer = lawyer
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.spacingMD) {
                    // Lawyer summary
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(colors.primarySoft)
                                .frame(width: 48, height: 48)
                            Text(String(lawyer.name.prefix(2)).uppercased())
                                .font(.headline)
                                .foregroundColor(colors.primary)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lawyer.name)
                                .font(.headline)
                                .foregroundColor(colors.textPrimary)
                            Text("\(lawyer.specialization) • Bar #\(lawyer.barNumber)")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(colors.cardBackground)
                    .cornerRadius(AppTheme.cornerRadiusCard)

                    if bookingConfirmed {
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 48))
                                .foregroundColor(colors.success)
                            Text("Consultation Requested!")
                                .font(.title3.bold())
                                .foregroundColor(colors.textPrimary)
                            Text("Your booking with \(lawyer.name) has been submitted. Track it in the Bookings tab.")
                                .font(.subheadline)
                                .foregroundColor(colors.textSecondary)
                                .multilineTextAlignment(.center)
                            Button("Done") {
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(24)
                        .background(colors.cardBackground)
                        .cornerRadius(AppTheme.cornerRadiusCard)
                    } else {
                        if let errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(colors.error)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(colors.errorSoft)
                                .cornerRadius(AppTheme.cornerRadiusButton)
                        }

                        DatePicker("Select Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .padding(12)
                            .background(colors.cardBackground)
                            .cornerRadius(AppTheme.cornerRadiusCard)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Time Slot")
                                .font(.subheadline.bold())
                                .foregroundColor(colors.textPrimary)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(timeSlots, id: \.self) { slot in
                                    let selected = selectedTimeSlot == slot
                                    Button {
                                        selectedTimeSlot = slot
                                    } label: {
                                        Text(slot)
                                            .font(.subheadline.weight(.semibold))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(selected ? colors.primary : colors.cardBackground)
                                            .foregroundColor(selected ? colors.textInverse : colors.textPrimary)
                                            .cornerRadius(AppTheme.cornerRadiusButton)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                                                    .stroke(selected ? colors.primary : colors.cardBorder, lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Payment Method")
                                .font(.subheadline.bold())
                                .foregroundColor(colors.textPrimary)

                            Picker("Payment Method", selection: $paymentMethod) {
                                ForEach(paymentMethods, id: \.self) { method in
                                    Text(method).tag(method)
                                }
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Case Summary / Notes")
                                .font(.subheadline.bold())
                                .foregroundColor(colors.textPrimary)

                            TextField("Briefly describe your legal issue...", text: $notes, axis: .vertical)
                                .lineLimit(3...5)
                                .padding(12)
                                .background(colors.cardBackground)
                                .cornerRadius(AppTheme.cornerRadiusButton)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                                        .stroke(colors.cardBorder, lineWidth: 1)
                                )
                        }

                        Button {
                            Task { await submitBooking() }
                        } label: {
                            HStack {
                                if isSubmitting {
                                    ProgressView().tint(colors.textInverse)
                                }
                                Text("Confirm Booking • NPR \(Int(lawyer.hourlyRate))")
                                    .font(.headline)
                                    .foregroundColor(colors.textInverse)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(colors.primary)
                            .cornerRadius(AppTheme.cornerRadiusButton)
                        }
                        .disabled(isSubmitting)
                    }
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Book Consultation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func submitBooking() async {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateStr = formatter.string(from: selectedDate)

        let payload = BookAppointmentRequest(
            lawyerId: lawyer.id,
            date: dateStr,
            timeSlot: selectedTimeSlot,
            notes: notes.isEmpty ? nil : notes,
            paymentMethod: paymentMethod
        )

        do {
            _ = try await APIService.shared.createAppointment(payload)
            bookingConfirmed = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
