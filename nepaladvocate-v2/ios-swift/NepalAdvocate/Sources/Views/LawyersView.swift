import SwiftUI

private enum LawyerSortOption: String, CaseIterable, Identifiable {
    case topRated = "Top Rated"
    case lowestFee = "Lowest Fee"
    case mostExperienced = "Most Experienced"

    var id: String { rawValue }
}

public struct LawyersView: View {
    @Environment(\.colorScheme) private var colorScheme

    @State private var lawyers: [LawyerItem] = []
    @State private var searchText: String = ""
    @State private var selectedSpecialization: String = "All"
    @State private var verifiedOnly: Bool = false
    @State private var sortOption: LawyerSortOption = .topRated
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var selectedLawyerForDetail: LawyerItem?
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

    private var sortedLawyers: [LawyerItem] {
        switch sortOption {
        case .topRated:
            return lawyers.sorted { $0.rating > $1.rating }
        case .lowestFee:
            return lawyers.sorted { $0.hourlyRate < $1.hourlyRate }
        case .mostExperienced:
            return lawyers.sorted { $0.experience > $1.experience }
        }
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            VStack(spacing: 0) {
                // Filter Strip
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                verifiedOnly.toggle()
                            }
                            Task { await fetchLawyers() }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: verifiedOnly ? "checkmark.seal.fill" : "checkmark.seal")
                                Text("Verified")
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(verifiedOnly ? colors.successSoft : colors.cardBackground)
                            .foregroundColor(verifiedOnly ? colors.success : colors.textSecondary)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(verifiedOnly ? colors.success : colors.cardBorder, lineWidth: 1)
                            )
                        }
                        .buttonStyle(ScalePressButtonStyle())

                        ForEach(specializations, id: \.self) { spec in
                            let isSelected = selectedSpecialization == spec
                            Button {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    selectedSpecialization = spec
                                }
                                Task { await fetchLawyers() }
                            } label: {
                                Text(spec)
                                    .font(.caption.weight(.semibold))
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

                // Content List
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        if !lawyers.isEmpty {
                            HStack {
                                Text("\(sortedLawyers.count) Advocates Available")
                                    .font(.caption.bold())
                                    .foregroundColor(colors.textMuted)
                                Spacer()
                                Menu {
                                    ForEach(LawyerSortOption.allCases) { option in
                                        Button {
                                            withAnimation { sortOption = option }
                                        } label: {
                                            HStack {
                                                Text(option.rawValue)
                                                if sortOption == option {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "arrow.up.arrow.down")
                                        Text(sortOption.rawValue)
                                    }
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(colors.accent)
                                }
                            }
                        }

                        if isLoading && lawyers.isEmpty {
                            ProgressView("Finding verified advocates...")
                                .padding(.top, 56)
                        } else if let errorMessage, lawyers.isEmpty {
                            VStack(spacing: 12) {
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
                            .padding(.top, 56)
                        } else if sortedLawyers.isEmpty {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(colors.primarySoft)
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "person.2.slash")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                }
                                Text("No Advocates Found")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Try adjusting your search or specialization filter.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                            }
                            .padding(.top, 64)
                        } else {
                            ForEach(sortedLawyers) { lawyer in
                                LawyerCard(
                                    lawyer: lawyer,
                                    onInspect: {
                                        selectedLawyerForDetail = lawyer
                                    },
                                    onBook: {
                                        selectedLawyerForBooking = lawyer
                                    }
                                )
                            }
                        }
                    }
                    .padding(AppTheme.spacingMD)
                }
                .refreshable {
                    await Task { await fetchLawyers() }.value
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
            .sheet(item: $selectedLawyerForDetail) { lawyer in
                LawyerDetailSheet(lawyer: lawyer) {
                    selectedLawyerForDetail = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                        selectedLawyerForBooking = lawyer
                    }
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
        } catch is CancellationError {
            // Ignore SwiftUI refresh/task cancellation
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct LawyerCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let lawyer: LawyerItem
    let onInspect: () -> Void
    let onBook: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        VStack(alignment: .leading, spacing: 14) {
            Button(action: onInspect) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        AvatarBadgeView(
                            imageURL: lawyer.image,
                            initials: String(lawyer.name.prefix(2)).uppercased(),
                            size: 56,
                            isVerified: lawyer.isVerified
                        )

                        VStack(alignment: .leading, spacing: 5) {
                            Text(lawyer.name)
                                .font(AppTypography.headline)
                                .foregroundColor(colors.textPrimary)
                                .lineLimit(1)

                            StatusPillBadge(
                                title: lawyer.specialization.uppercased(),
                                foreground: colors.primary,
                                background: colors.primarySoft
                            )
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundColor(colors.textMuted)
                    }

                    if let bio = lawyer.bio, !bio.isEmpty {
                        Text(bio)
                            .font(.caption)
                            .foregroundColor(colors.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }

                    // 3-Column Stats Strip
                    HStack(spacing: 12) {
                        Label(String(format: "%.1f", lawyer.rating), systemImage: "star.fill")
                            .font(.caption.bold())
                            .foregroundColor(colors.gold)

                        Label("\(lawyer.experience) yrs", systemImage: "briefcase.fill")
                            .font(.caption.weight(.medium))
                            .foregroundColor(colors.textSecondary)

                        Label(lawyer.officeLocation, systemImage: "mappin.and.ellipse")
                            .font(.caption.weight(.medium))
                            .foregroundColor(colors.textSecondary)
                            .lineLimit(1)

                        Spacer()
                    }
                    .padding(10)
                    .background(colors.elevatedSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .buttonStyle(.plain)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("CONSULTATION FEE")
                        .font(AppTypography.micro)
                        .foregroundColor(colors.textMuted)
                    Text("NPR \(Int(lawyer.hourlyRate)) / hr")
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textPrimary)
                }

                Spacer()

                Button(action: onBook) {
                    HStack(spacing: 6) {
                        Text("Book Session")
                        Image(systemName: "arrow.right")
                            .font(.caption.bold())
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(colors.textInverse)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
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
            }
        }
        .elevatedCard(colors: colors, padding: 16)
    }
}

private struct LawyerDetailSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let lawyer: LawyerItem
    let onBookTapped: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppTheme.spacingMD) {
                    // Profile Header
                    VStack(spacing: 12) {
                        AvatarBadgeView(
                            imageURL: lawyer.image,
                            initials: String(lawyer.name.prefix(2)).uppercased(),
                            size: 84,
                            isVerified: lawyer.isVerified
                        )

                        Text(lawyer.name)
                            .font(AppTypography.title)
                            .foregroundColor(colors.textPrimary)

                        StatusPillBadge(
                            title: lawyer.specialization.uppercased(),
                            icon: "scale.3d",
                            foreground: colors.primary,
                            background: colors.primarySoft
                        )

                        HStack(spacing: 20) {
                            VStack(spacing: 2) {
                                Text(String(format: "%.1f ★", lawyer.rating))
                                    .font(.headline.bold())
                                    .foregroundColor(colors.gold)
                                Text("Rating")
                                    .font(.caption2)
                                    .foregroundColor(colors.textMuted)
                            }
                            Divider().frame(height: 28)
                            VStack(spacing: 2) {
                                Text("\(lawyer.experience) yrs")
                                    .font(.headline.bold())
                                    .foregroundColor(colors.textPrimary)
                                Text("Experience")
                                    .font(.caption2)
                                    .foregroundColor(colors.textMuted)
                            }
                            Divider().frame(height: 28)
                            VStack(spacing: 2) {
                                Text("NPR \(Int(lawyer.hourlyRate))")
                                    .font(.headline.bold())
                                    .foregroundColor(colors.primary)
                                Text("Per Hour")
                                    .font(.caption2)
                                    .foregroundColor(colors.textMuted)
                            }
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity)
                    .elevatedCard(colors: colors, padding: 20)

                    // Credentials
                    VStack(alignment: .leading, spacing: 10) {
                        Text("CREDENTIALS & OFFICE")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        HStack {
                            Label("Bar License", systemImage: "checkmark.shield.fill")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                            Spacer()
                            Text(lawyer.barLicenseNumber ?? lawyer.barNumber)
                                .font(.caption.bold())
                                .foregroundColor(colors.textPrimary)
                        }

                        HStack {
                            Label("Office Location", systemImage: "mappin.and.ellipse")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                            Spacer()
                            Text(lawyer.officeLocation)
                                .font(.caption.bold())
                                .foregroundColor(colors.textPrimary)
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)

                    if let bio = lawyer.bio, !bio.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("ABOUT ADVOCATE")
                                .font(AppTypography.micro)
                                .tracking(0.8)
                                .foregroundColor(colors.textMuted)

                            Text(bio)
                                .font(AppTypography.body)
                                .lineSpacing(4)
                                .foregroundColor(colors.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .elevatedCard(colors: colors, padding: 16)
                    }

                    Button(action: onBookTapped) {
                        Label("Book Consultation • NPR \(Int(lawyer.hourlyRate))", systemImage: "calendar.badge.plus")
                            .font(.headline)
                            .foregroundColor(colors.textInverse)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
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
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle("Advocate Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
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
    @State private var esewaSession: EsewaInitiateData?
    @State private var esewaAppointmentId: String?
    @State private var isVerifyingEsewa: Bool = false

    private let timeSlots = ["10:00 AM", "11:30 AM", "02:00 PM", "04:00 PM"]
    private let paymentOptions: [(id: String, title: String, subtitle: String, icon: String)] = [
        ("ESEWA", "eSewa", "Instant wallet", "wallet.pass.fill"),
        ("KHALTI", "Khalti", "Digital pay", "creditcard.fill"),
        ("CASH", "Cash", "Pay at office", "banknote.fill")
    ]

    public init(lawyer: LawyerItem) {
        self.lawyer = lawyer
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: AppTheme.spacingMD) {
                    // Lawyer summary
                    HStack(spacing: 12) {
                        AvatarBadgeView(
                            imageURL: lawyer.image,
                            initials: String(lawyer.name.prefix(2)).uppercased(),
                            size: 50,
                            isVerified: lawyer.isVerified
                        )
                        VStack(alignment: .leading, spacing: 3) {
                            Text(lawyer.name)
                                .font(AppTypography.headline)
                                .foregroundColor(colors.textPrimary)
                            Text("\(lawyer.specialization) • Bar #\(lawyer.barNumber)")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                        }
                        Spacer()
                    }
                    .elevatedCard(colors: colors, padding: 14)

                    if bookingConfirmed {
                        VStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(colors.successSoft)
                                    .frame(width: 76, height: 76)
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 46))
                                    .foregroundColor(colors.success)
                            }
                            Text("Consultation Requested!")
                                .font(AppTypography.title)
                                .foregroundColor(colors.textPrimary)
                            Text("Your booking with \(lawyer.name) for \(selectedTimeSlot) has been submitted. Track it anytime in the Bookings tab.")
                                .font(.subheadline)
                                .foregroundColor(colors.textSecondary)
                                .multilineTextAlignment(.center)
                            Button("Done") {
                                dismiss()
                            }
                            .font(.headline)
                            .foregroundColor(colors.textInverse)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(colors.primary)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                        }
                        .frame(maxWidth: .infinity)
                        .elevatedCard(colors: colors, padding: 24)
                    } else if let esewa = esewaSession {
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(colors.successSoft)
                                    .frame(width: 68, height: 68)
                                Image(systemName: "wallet.pass.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(colors.success)
                            }

                            VStack(spacing: 4) {
                                Text("Complete eSewa Payment")
                                    .font(AppTypography.title)
                                    .foregroundColor(colors.textPrimary)
                                Text("Amount: NPR \(esewa.total_amount) • Ref: \(esewa.transaction_uuid)")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                    .multilineTextAlignment(.center)
                            }

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.footnote)
                                    .foregroundColor(colors.error)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(colors.errorSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                            }

                            if let payURL = APIService.shared.esewaPayPageURL(transactionUuid: esewa.transaction_uuid) ?? URL(string: esewa.paymentUrl) {
                                Link(destination: payURL) {
                                    Label("Pay with eSewa", systemImage: "arrow.up.right.square.fill")
                                        .font(.headline)
                                        .foregroundColor(colors.textInverse)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(colors.success)
                                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                                }
                            }

                            Button {
                                Task { await verifyEsewa(esewa) }
                            } label: {
                                HStack(spacing: 8) {
                                    if isVerifyingEsewa {
                                        ProgressView().tint(colors.textInverse)
                                    }
                                    Text("Verify eSewa Payment")
                                        .font(.subheadline.bold())
                                        .foregroundColor(colors.textInverse)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 13)
                                .background(colors.primary)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                            }
                            .disabled(isVerifyingEsewa)

                            Button("Pay Later & View in Bookings") {
                                withAnimation(.spring()) {
                                    bookingConfirmed = true
                                }
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundColor(colors.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .elevatedCard(colors: colors, padding: 20)
                    } else {
                        if let errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(colors.error)
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(colors.errorSoft)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                        }

                        DatePicker("Select Date", selection: $selectedDate, in: Date()..., displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .elevatedCard(colors: colors, padding: 12)

                        VStack(alignment: .leading, spacing: 10) {
                            Text("SELECT TIME SLOT")
                                .font(AppTypography.micro)
                                .tracking(0.8)
                                .foregroundColor(colors.textMuted)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(timeSlots, id: \.self) { slot in
                                    let selected = selectedTimeSlot == slot
                                    Button {
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            selectedTimeSlot = slot
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "clock")
                                                .font(.caption)
                                            Text(slot)
                                                .font(.subheadline.weight(.semibold))
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(selected ? colors.primary : colors.cardBackground)
                                        .foregroundColor(selected ? colors.textInverse : colors.textPrimary)
                                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                                                .stroke(selected ? colors.primary : colors.cardBorder, lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(ScalePressButtonStyle())
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("PAYMENT METHOD")
                                .font(AppTypography.micro)
                                .tracking(0.8)
                                .foregroundColor(colors.textMuted)

                            HStack(spacing: 10) {
                                ForEach(paymentOptions, id: \.id) { option in
                                    let selected = paymentMethod == option.id
                                    Button {
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            paymentMethod = option.id
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            Image(systemName: option.icon)
                                                .font(.headline)
                                            Text(option.title)
                                                .font(.caption.bold())
                                            Text(option.subtitle)
                                                .font(.caption2)
                                                .opacity(0.8)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(selected ? colors.primarySoft : colors.cardBackground)
                                        .foregroundColor(selected ? colors.primary : colors.textSecondary)
                                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                                                .stroke(selected ? colors.primary : colors.cardBorder, lineWidth: selected ? 1.5 : 1)
                                        )
                                    }
                                    .buttonStyle(ScalePressButtonStyle())
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("CASE SUMMARY / NOTES")
                                .font(AppTypography.micro)
                                .tracking(0.8)
                                .foregroundColor(colors.textMuted)

                            TextField("Briefly describe your legal issue...", text: $notes, axis: .vertical)
                                .lineLimit(3...5)
                                .padding(12)
                                .background(colors.cardBackground)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                                        .stroke(colors.cardBorder, lineWidth: 1)
                                )
                        }

                        // Fee Summary
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Total Consultation Fee")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                                Text("Includes 1-hour session & case review")
                                    .font(.caption2)
                                    .foregroundColor(colors.textMuted)
                            }
                            Spacer()
                            Text("NPR \(Int(lawyer.hourlyRate))")
                                .font(AppTypography.sectionTitle)
                                .foregroundColor(colors.primary)
                        }
                        .elevatedCard(colors: colors, padding: 14)

                        Button {
                            Task { await submitBooking() }
                        } label: {
                            HStack(spacing: 8) {
                                if isSubmitting {
                                    ProgressView().tint(colors.textInverse)
                                }
                                Text("Confirm Booking • NPR \(Int(lawyer.hourlyRate))")
                                    .font(.headline)
                                    .foregroundColor(colors.textInverse)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [colors.gradientStart, colors.gradientEnd],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                            .shadow(color: colors.primary.opacity(0.25), radius: 10, y: 4)
                        }
                        .disabled(isSubmitting)
                        .buttonStyle(ScalePressButtonStyle())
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
            let appointmentResponse = try await APIService.shared.createAppointment(payload)
            if paymentMethod == "ESEWA" {
                let esewaResponse = try await APIService.shared.initiateEsewaPayment(
                    amount: lawyer.hourlyRate,
                    appointmentId: appointmentResponse.data?.id
                )
                if let esewa = esewaResponse.data {
                    withAnimation(.spring()) {
                        esewaSession = esewa
                        esewaAppointmentId = appointmentResponse.data?.id
                    }
                    return
                }
            }
            withAnimation(.spring()) {
                bookingConfirmed = true
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func verifyEsewa(_ esewa: EsewaInitiateData) async {
        isVerifyingEsewa = true
        errorMessage = nil
        defer { isVerifyingEsewa = false }

        do {
            let response = try await APIService.shared.verifyEsewaPayment(
                transactionUuid: esewa.transaction_uuid,
                totalAmount: esewa.total_amount,
                appointmentId: esewaAppointmentId
            )
            if response.success {
                withAnimation(.spring()) {
                    bookingConfirmed = true
                }
            } else {
                errorMessage = response.message ?? "Payment verification pending. Please complete eSewa checkout first."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
