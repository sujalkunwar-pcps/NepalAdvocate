import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
#if canImport(UIKit)
import UIKit
#endif

public struct ProfileView: View {
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var showEditProfile: Bool = false
    @State private var showLogoutConfirm: Bool = false
    @State private var showChangePassword: Bool = false
    @State private var showVerifyEmail: Bool = false
    @State private var showCredentialImporter: Bool = false
    @State private var activeInfoSheet: ProfileInfoTopic?
    @State private var verificationStatus: VerificationStatusData?
    @State private var verificationMessage: String?
    @State private var isSubmittingVerification: Bool = false
    @State private var myLawyers: [MyLawyerEntry] = []
    @State private var myLawyersLoading = false
    @State private var conversations: [ChatConversation] = []
    @State private var selectedConversation: ChatConversation?
    @State private var payments: [PaymentEntry] = []

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let user = authManager.currentUser

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.spacingMD) {
                // Hero Identity Card
                VStack(spacing: 14) {
                    AvatarBadgeView(
                        imageURL: user?.profilePicture,
                        initials: user?.initials ?? "NA",
                        size: 92,
                        isVerified: user?.isEmailVerified == true
                    )

                    VStack(spacing: 4) {
                        Text(user?.fullName ?? "NepalAdvocate User")
                            .font(AppTypography.title)
                            .foregroundColor(colors.textPrimary)

                        Text(user?.email ?? "")
                            .font(.subheadline)
                            .foregroundColor(colors.textSecondary)
                    }

                    HStack(spacing: 8) {
                        let isLawyer = user?.isLawyer ?? false
                        StatusPillBadge(
                            title: isLawyer ? "ADVOCATE" : "CLIENT",
                            icon: isLawyer ? "scale.3d" : "person.fill",
                            foreground: isLawyer ? colors.roleBadgeLawyerText : colors.roleBadgeClientText,
                            background: isLawyer ? colors.roleBadgeLawyerBg : colors.roleBadgeClientBg
                        )

                        if user?.isEmailVerified == true {
                            StatusPillBadge(
                                title: "EMAIL VERIFIED",
                                icon: "checkmark.seal.fill",
                                foreground: colors.success,
                                background: colors.successSoft
                            )
                        }
                    }

                    Button {
                        showEditProfile = true
                    } label: {
                        Label("Edit Profile & Photo", systemImage: "pencil")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.textInverse)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 10)
                            .background(
                                LinearGradient(
                                    colors: [colors.gradientStart, colors.gradientEnd],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity)
                .elevatedCard(colors: colors, padding: 22)

                // Account Info
                VStack(alignment: .leading, spacing: 12) {
                    Text("ACCOUNT DETAILS")
                        .font(AppTypography.micro)
                        .tracking(0.8)
                        .foregroundColor(colors.textMuted)

                    ProfileRow(label: "Phone", value: (user?.phone?.isEmpty == false ? user?.phone : nil) ?? "Not set")
                    ProfileRow(label: "Account Status", value: (user?.isActive ?? true) ? "Active" : "Inactive")
                    ProfileRow(
                        label: "Email Verification",
                        value: (user?.isEmailVerified ?? false) ? "Verified" : "Unverified"
                    )

                    if user?.isEmailVerified != true {
                        Button {
                            showVerifyEmail = true
                        } label: {
                            Label("Verify Email Now", systemImage: "envelope.badge.shield.half.filled")
                                .font(.caption.bold())
                                .foregroundColor(colors.textInverse)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(colors.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }
                }
                .elevatedCard(colors: colors, padding: 16)

                // My Lawyers (clients only) — derived from real appointment data
                if let user = authManager.currentUser, !user.isLawyer {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MY LAWYERS")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        if myLawyersLoading && myLawyers.isEmpty {
                            ProgressView("Loading your lawyers...")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                        } else if myLawyers.isEmpty {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(colors.primarySoft)
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "person.2.slash")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                }
                                Text("No Lawyers Yet")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Browse advocates to start working with one.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(myLawyers) { entry in
                                    MyLawyerRow(
                                        entry: entry,
                                        onMessage: {
                                            Task {
                                                if let convo = conversations.first(where: { $0.lawyerId == entry.lawyerId }) {
                                                    selectedConversation = convo
                                                } else if let created = try? await APIService.shared.createConversation(lawyerId: entry.lawyerId).data {
                                                    conversations.insert(created, at: 0)
                                                    selectedConversation = created
                                                }
                                            }
                                        }
                                    )
                                }
                            }
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)
                }

                // Payments — clients only, derived from real appointment data
                if let user = authManager.currentUser, !user.isLawyer {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("PAYMENTS")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        if payments.isEmpty {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(colors.primarySoft)
                                        .frame(width: 64, height: 64)
                                    Image(systemName: "banknote.fill")
                                        .font(.title2)
                                        .foregroundColor(colors.primary)
                                }
                                Text("No Payments Yet")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                                Text("Payments for your consultations will appear here.")
                                    .font(.caption)
                                    .foregroundColor(colors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 32)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(payments) { payment in
                                    PaymentRow(entry: payment)
                                }
                            }
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)
                }

                // Lawyer Details & Bar Verification Card (if advocate)
                if let lp = user?.lawyerProfile {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("ADVOCATE CREDENTIALS")
                                .font(AppTypography.micro)
                                .tracking(0.8)
                                .foregroundColor(colors.textMuted)
                            Spacer()
                            let verStatus = verificationStatus?.verificationRequest?.status
                                ?? ((verificationStatus?.isVerified == true || lp.isVerified == true) ? "APPROVED" : "NOT SUBMITTED")
                            StatusPillBadge(
                                title: verStatus,
                                icon: verStatus == "APPROVED" ? "checkmark.seal.fill" : "clock.fill",
                                foreground: verStatus == "APPROVED" ? colors.success : colors.warning,
                                background: verStatus == "APPROVED" ? colors.successSoft : colors.warningSoft
                            )
                        }

                        ProfileRow(label: "Specialization", value: lp.specialization)
                        ProfileRow(label: "Bar License", value: lp.barLicenseNumber ?? lp.barNumber ?? "—")
                        ProfileRow(label: "Experience", value: "\(lp.experience) years")
                        ProfileRow(label: "Hourly Rate", value: "NPR \(Int(lp.hourlyRate))")
                        ProfileRow(label: "Office", value: lp.officeLocation)

                        if let verificationMessage {
                            Text(verificationMessage)
                                .font(.caption)
                                .foregroundColor(colors.primary)
                        }

                        if verificationStatus?.isVerified != true && lp.isVerified != true {
                            HStack(spacing: 10) {
                                Button {
                                    showCredentialImporter = true
                                } label: {
                                    Label("Upload Bar ID", systemImage: "doc.badge.plus")
                                        .font(.caption.bold())
                                        .foregroundColor(colors.primary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(colors.primarySoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .buttonStyle(.plain)

                                Button {
                                    Task { await submitVerification() }
                                } label: {
                                    Label(isSubmittingVerification ? "Submitting..." : "Request Verification", systemImage: "checkmark.shield")
                                        .font(.caption.bold())
                                        .foregroundColor(colors.textInverse)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(colors.primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                }
                                .disabled(isSubmittingVerification)
                            }
                        }
                    }
                    .elevatedCard(colors: colors, padding: 16)
                }

                // Security & Biometrics
                VStack(alignment: .leading, spacing: 12) {
                    Text("SECURITY & BIOMETRICS")
                        .font(AppTypography.micro)
                        .tracking(0.8)
                        .foregroundColor(colors.textMuted)

                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(colors.primarySoft)
                                .frame(width: 38, height: 38)
                            Image(systemName: authManager.biometricDisplayName == "Face ID" ? "faceid" : "touchid")
                                .font(.title3.weight(.semibold))
                                .foregroundColor(colors.primary)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(authManager.biometricDisplayName) Unlock")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(colors.textPrimary)

                            Text(
                                authManager.canUseBiometrics
                                    ? "Use \(authManager.biometricDisplayName) for quick sign-in"
                                    : "Biometrics unavailable on this device"
                            )
                            .font(.caption)
                            .foregroundColor(colors.textSecondary)
                        }

                        Spacer()

                        Toggle("", isOn: $authManager.biometricEnabled)
                            .labelsHidden()
                            .tint(colors.primary)
                            .disabled(!authManager.canUseBiometrics)
                    }

                    Divider().background(colors.divider)

                    Button {
                        showChangePassword = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "key.fill")
                                .font(.subheadline)
                                .foregroundColor(colors.primary)
                                .frame(width: 20)
                            Text("Change / Reset Password")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(colors.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(colors.textMuted)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
                .elevatedCard(colors: colors, padding: 16)

                // Appearance Settings
                VStack(alignment: .leading, spacing: 12) {
                    Text("APPEARANCE")
                        .font(AppTypography.micro)
                        .tracking(0.8)
                        .foregroundColor(colors.textMuted)

                    Picker("Theme", selection: $themeManager.mode) {
                        ForEach(AppThemeMode.allCases) { mode in
                            Label(mode.displayName, systemImage: mode.iconName).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .elevatedCard(colors: colors, padding: 16)

                // Help & Information
                VStack(alignment: .leading, spacing: 12) {
                    Text("HELP & INFORMATION")
                        .font(AppTypography.micro)
                        .tracking(0.8)
                        .foregroundColor(colors.textMuted)

                    HelpRow(title: "Help & Support", icon: "questionmark.circle") {
                        activeInfoSheet = .support
                    }
                    HelpRow(title: "FAQ", icon: "text.bubble") {
                        activeInfoSheet = .faq
                    }
                    HelpRow(title: "Terms & Conditions", icon: "doc.text") {
                        activeInfoSheet = .terms
                    }
                    HelpRow(title: "Privacy Policy", icon: "hand.raised") {
                        activeInfoSheet = .privacy
                    }
                    HelpRow(title: "About NepalAdvocate", icon: "info.circle") {
                        activeInfoSheet = .about
                    }
                }
                .elevatedCard(colors: colors, padding: 16)

                // Sign Out
                Button(role: .destructive) {
                    showLogoutConfirm = true
                } label: {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                        .font(.headline)
                        .foregroundColor(colors.error)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(colors.errorSoft)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
                }
                .buttonStyle(ScalePressButtonStyle())
            }
            .padding(AppTheme.spacingMD)
            .task { await loadMyLawyers() }
        }
        .background(colors.background.ignoresSafeArea())
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showEditProfile) {
            EditProfileSheet()
        }
        .alert("Sign Out", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Sign Out", role: .destructive) {
                authManager.logout()
            }
        } message: {
            Text("Are you sure you want to sign out of NepalAdvocate?")
        }
        .sheet(item: $selectedConversation) { convo in
            ClientConversationDetailView(conversation: convo)
        }
        .sheet(isPresented: $showChangePassword) {
            ChangePasswordSheet(email: authManager.currentUser?.email ?? "")
        }
        .sheet(isPresented: $showVerifyEmail) {
            NavigationStack {
                OTPVerificationView(email: authManager.currentUser?.email ?? "")
            }
        }
        .sheet(item: $activeInfoSheet) { topic in
            ProfileInfoSheet(topic: topic)
        }
        .fileImporter(
            isPresented: $showCredentialImporter,
            allowedContentTypes: [.pdf, .image],
            allowsMultipleSelection: false
        ) { result in
            Task { await handleCredentialUpload(result) }
        }
    }

    private func submitVerification() async {
        isSubmittingVerification = true
        defer { isSubmittingVerification = false }
        do {
            let resp = try await APIService.shared.submitVerificationRequest()
            verificationMessage = resp.message ?? "Verification request submitted."
            if let status = try? await APIService.shared.getVerificationStatus().data {
                verificationStatus = status
            }
        } catch let error as APIError {
            verificationMessage = error.errorDescription
        } catch {
            verificationMessage = error.localizedDescription
        }
    }

    private func handleCredentialUpload(_ result: Result<[URL], Error>) async {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            verificationMessage = "Could not read selected file."
            return
        }
        let mime = url.pathExtension.lowercased() == "pdf" ? "application/pdf" : "image/jpeg"
        do {
            let resp = try await APIService.shared.uploadVerificationDocument(
                fileData: data,
                filename: url.lastPathComponent,
                mimeType: mime
            )
            verificationMessage = resp.message ?? "Credential document uploaded."
        } catch let error as APIError {
            verificationMessage = error.errorDescription
        } catch {
            verificationMessage = error.localizedDescription
        }
    }

    private func loadMyLawyers() async {
        myLawyersLoading = true
        defer { myLawyersLoading = false }

        if authManager.currentUser?.isLawyer == true {
            if let status = try? await APIService.shared.getVerificationStatus().data {
                self.verificationStatus = status
            }
        }

        do {
            async let aptResp = APIService.shared.getMyAppointments()
            async let convResp = APIService.shared.getConversations()
            let (appointments, conversationsResp) = try await (aptResp, convResp)
            self.conversations = conversationsResp.data ?? []

            let byLawyer = Dictionary(grouping: appointments.data ?? []) { $0.lawyerId }
            var entries: [MyLawyerEntry] = []
            for (lawyerId, apts) in byLawyer {
                let sorted = apts.sorted { a, b in
                    (a.createdAt ?? "") > (b.createdAt ?? "")
                }
                let latest = sorted[0]
                entries.append(MyLawyerEntry(
                    id: lawyerId,
                    lawyerId: lawyerId,
                    name: latest.lawyerName,
                    specialization: latest.specialization,
                    lastConsultation: latest.date,
                    status: latest.status
                ))
            }
            self.myLawyers = entries

            // Payments derived from real appointment data (paid consultations)
            let paid = (appointments.data ?? []).filter { $0.paymentStatus == "PAID" }
            self.payments = paid.map { apt in
                PaymentEntry(
                    id: apt.id,
                    date: apt.createdAt ?? "",
                    amount: apt.fee,
                    status: apt.paymentStatus,
                    method: apt.paymentMethod,
                    lawyerName: apt.lawyerName
                )
            }
        } catch {
            // Silent failure — never break the profile screen
        }
    }
}

private struct MyLawyerEntry: Identifiable {
    let id: String
    let lawyerId: String
    let name: String
    let specialization: String
    let lastConsultation: String
    let status: String
}

private struct PaymentEntry: Identifiable {
    let id: String
    let date: String
    let amount: Double
    let status: String
    let method: String
    let lawyerName: String
}

private struct MyLawyerRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let entry: MyLawyerEntry
    let onMessage: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 12) {
            AvatarBadgeView(
                imageURL: nil,
                initials: String(entry.name.prefix(2)).uppercased(),
                size: 44
            )
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(colors.textPrimary)
                    .lineLimit(1)
                Text(entry.specialization)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(1)
                Text("Last: \(entry.lastConsultation) • \(entry.status)")
                    .font(.caption2)
                    .foregroundColor(colors.textMuted)
            }
            Spacer()
            Button {
                onMessage()
            } label: {
                Label("Message", systemImage: "bubble.right.fill")
                    .font(.caption2.bold())
                    .foregroundColor(colors.textInverse)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(colors.primary)
                    .clipShape(Capsule())
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }
}

private struct PaymentRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let entry: PaymentEntry

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(colors.successSoft)
                    .frame(width: 44, height: 44)
                Image(systemName: "banknote.fill")
                    .font(.title3)
                    .foregroundColor(colors.success)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(entry.lawyerName)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(colors.textPrimary)
                        .lineLimit(1)
                    Spacer()
                    Text("NPR \(Int(entry.amount))")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(colors.success)
                }
                Text(entry.method)
                    .font(.caption)
                    .foregroundColor(colors.textSecondary)
                    .lineLimit(1)
                Text("\(entry.date) • \(entry.status)")
                    .font(.caption2)
                    .foregroundColor(colors.textMuted)
            }
        }
        .elevatedCard(colors: colors, padding: 14)
    }
}

private struct HelpRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(colors.textSecondary)
                    .frame(width: 20)
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(colors.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(colors.textMuted)
            }
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

private struct ProfileRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let label: String
    let value: String

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(colors.textSecondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundColor(colors.textPrimary)
        }
    }
}

public struct EditProfileSheet: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var phone: String = ""
    @State private var specialization: String = ""
    @State private var officeLocation: String = ""
    @State private var hourlyRateText: String = ""
    @State private var experienceText: String = ""
    @State private var bio: String = ""

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var localPreviewDataURL: String?

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let isLawyer = authManager.currentUser?.isLawyer ?? false
        let displayImage = localPreviewDataURL ?? authManager.currentUser?.profilePicture

        NavigationStack {
            Form {
                if let error = authManager.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(colors.error)
                            .font(.footnote)
                    }
                }

                Section {
                    VStack(spacing: 12) {
                        AvatarBadgeView(
                            imageURL: displayImage,
                            initials: authManager.currentUser?.initials ?? "NA",
                            size: 86,
                            isVerified: authManager.currentUser?.isEmailVerified == true
                        )

                        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                            Label("Choose Profile Photo", systemImage: "photo.on.rectangle.angled")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(colors.accent)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                Section("Personal Information") {
                    TextField("First Name", text: $firstName)
                    TextField("Last Name", text: $lastName)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                }

                if isLawyer {
                    Section("Advocate Profile") {
                        TextField("Specialization", text: $specialization)
                        TextField("Office Location", text: $officeLocation)
                        TextField("Hourly Rate (NPR)", text: $hourlyRateText)
                            .keyboardType(.numberPad)
                        TextField("Experience (Years)", text: $experienceText)
                            .keyboardType(.numberPad)
                        TextField("Bio", text: $bio, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(authManager.isLoading)
                }
            }
            .onChange(of: selectedPhotoItem) { newItem in
                Task { await loadPickedPhoto(newItem) }
            }
            .onAppear {
                authManager.clearMessages()
                if let user = authManager.currentUser {
                    firstName = user.firstName
                    lastName = user.lastName
                    phone = user.phone ?? ""
                    if let lp = user.lawyerProfile {
                        specialization = lp.specialization
                        officeLocation = lp.officeLocation
                        hourlyRateText = "\(Int(lp.hourlyRate))"
                        experienceText = "\(lp.experience)"
                        bio = lp.bio ?? ""
                    }
                }
            }
        }
    }

    private func loadPickedPhoto(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let rawData = try? await item.loadTransferable(type: Data.self) {
            #if canImport(UIKit)
            if let uiImage = UIImage(data: rawData) {
                let maxDim: CGFloat = 512
                let scale = min(1.0, maxDim / max(uiImage.size.width, uiImage.size.height))
                let targetSize = CGSize(width: uiImage.size.width * scale, height: uiImage.size.height * scale)
                let renderer = UIGraphicsImageRenderer(size: targetSize)
                let resized = renderer.image { _ in
                    uiImage.draw(in: CGRect(origin: .zero, size: targetSize))
                }
                if let jpeg = resized.jpegData(compressionQuality: 0.75) {
                    selectedImageData = jpeg
                    localPreviewDataURL = "data:image/jpeg;base64,\(jpeg.base64EncodedString())"
                    return
                }
            }
            #endif
            selectedImageData = rawData
        }
    }

    private func save() async {
        if let imageData = selectedImageData {
            let avatarOk = await authManager.uploadAvatar(imageData: imageData)
            if !avatarOk { return }
        }

        let isLawyer = authManager.currentUser?.isLawyer ?? false
        let payload = UpdateProfileRequest(
            firstName: firstName.isEmpty ? nil : firstName,
            lastName: lastName.isEmpty ? nil : lastName,
            phone: phone.isEmpty ? nil : phone,
            specialization: isLawyer && !specialization.isEmpty ? specialization : nil,
            officeLocation: isLawyer && !officeLocation.isEmpty ? officeLocation : nil,
            hourlyRate: isLawyer ? Double(hourlyRateText) : nil,
            experience: isLawyer ? Int(experienceText) : nil,
            bio: isLawyer && !bio.isEmpty ? bio : nil
        )

        let ok = await authManager.updateProfile(payload)
        if ok {
            dismiss()
        }
    }
}

// MARK: - Profile Info & Change Password Sheets

private enum ProfileInfoTopic: String, Identifiable {
    case support, faq, terms, privacy, about
    var id: String { rawValue }

    var title: String {
        switch self {
        case .support: return "Help & Support"
        case .faq: return "Frequently Asked Questions"
        case .terms: return "Terms & Conditions"
        case .privacy: return "Privacy Policy"
        case .about: return "About NepalAdvocate"
        }
    }

    var sections: [(heading: String, body: String)] {
        switch self {
        case .support:
            return [
                ("Contact Support", "Need help with consultations, payments, or advocate verification? Reach us at sujalkunwar22@gmail.com or open the Legal AI tab for instant statutory guidance."),
                ("Response Hours", "Support inquiries are reviewed daily from 9:00 AM to 6:00 PM NPT.")
            ]
        case .faq:
            return [
                ("How do I book an advocate?", "Open the Advocates tab, filter by specialization or fee, choose a date and time slot, and confirm with eSewa, Khalti, or Cash."),
                ("How does Legal AI work?", "NepalAdvocate Legal AI combines Nepal statutory RAG (Muluki Ain, Constitution of Nepal, Electronic Transactions Act, Labour Act) with cloud LLM reasoning."),
                ("How do Advocates message clients?", "Advocates have a dedicated Messages tab showing all active clients, unread chats, and consultation status controls.")
            ]
        case .terms:
            return [
                ("Informational Guidance", "Legal AI responses provide statutory information under Nepalese law and do not constitute formal legal representation unless you retain a verified advocate."),
                ("Consultations & Fees", "Advocate consultation fees are set transparently in NPR per session. Cancellations should be made before the scheduled slot.")
            ]
        case .privacy:
            return [
                ("Data Protection", "Your account credentials, uploaded vault documents, and client-lawyer messages are transmitted over HTTPS and protected by JWT + Keychain security."),
                ("Biometric Unlock", "Face ID and Touch ID authentication stays entirely on your device via Apple LocalAuthentication and iOS Keychain.")
            ]
        case .about:
            return [
                ("NepalAdvocate v1.0", "A modern legal-tech platform connecting citizens and verified advocates across Nepal with bilingual Legal AI counsel, encrypted document vault, and seamless booking."),
                ("Backend", "Powered by Render Cloud API, Firebase Authentication, and Nepal Legal RAG.")
            ]
        }
    }
}

private struct ProfileInfoSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    let topic: ProfileInfoTopic

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(topic.sections.enumerated()), id: \.offset) { _, section in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(section.heading)
                                .font(.headline)
                                .foregroundColor(colors.textPrimary)
                            Text(section.body)
                                .font(.subheadline)
                                .foregroundColor(colors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .elevatedCard(colors: colors, padding: 16)
                    }
                }
                .padding(AppTheme.spacingMD)
            }
            .background(colors.background.ignoresSafeArea())
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct ChangePasswordSheet: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    let email: String
    @State private var otp: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    @State private var codeRequested: Bool = false
    @State private var isLoading: Bool = false
    @State private var statusMsg: String?
    @State private var errorMsg: String?

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        NavigationStack {
            Form {
                if let errorMsg {
                    Section {
                        Text(errorMsg).foregroundColor(colors.error).font(.footnote)
                    }
                }
                if let statusMsg {
                    Section {
                        Text(statusMsg).foregroundColor(colors.success).font(.footnote)
                    }
                }

                Section("Account") {
                    Text(email).foregroundColor(colors.textSecondary)
                    Button(codeRequested ? "Resend Reset Code" : "Send Reset Code") {
                        Task { await requestCode() }
                    }
                    .disabled(isLoading || email.isEmpty)
                }

                if codeRequested {
                    Section("Reset Password") {
                        TextField("6-digit OTP Code", text: $otp)
                            .keyboardType(.numberPad)
                        SecureField("New Password (min 6 chars)", text: $newPassword)
                        SecureField("Confirm New Password", text: $confirmPassword)

                        Button("Update Password") {
                            Task { await submitReset() }
                        }
                        .disabled(isLoading || otp.count < 4 || newPassword.count < 6)
                    }
                }
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func requestCode() async {
        isLoading = true
        errorMsg = nil
        statusMsg = nil
        defer { isLoading = false }
        let ok = await authManager.forgotPassword(email: email)
        if ok {
            codeRequested = true
            statusMsg = authManager.statusMessage ?? "Reset code sent."
        } else {
            errorMsg = authManager.errorMessage ?? "Could not send reset code."
        }
    }

    private func submitReset() async {
        guard newPassword == confirmPassword else {
            errorMsg = "Passwords do not match."
            return
        }
        isLoading = true
        errorMsg = nil
        statusMsg = nil
        defer { isLoading = false }
        let ok = await authManager.resetPassword(email: email, otp: otp, newPassword: newPassword)
        if ok {
            statusMsg = "Password updated successfully."
            try? await Task.sleep(nanoseconds: 900_000_000)
            dismiss()
        } else {
            errorMsg = authManager.errorMessage ?? "Failed to reset password."
        }
    }
}
