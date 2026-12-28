import SwiftUI
import PhotosUI
#if canImport(UIKit)
import UIKit
#endif

public struct ProfileView: View {
    @EnvironmentObject private var authManager: AuthManager
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var showEditProfile: Bool = false
    @State private var showLogoutConfirm: Bool = false
    @State private var useLocalServer: Bool = APIService.shared.baseURL == APIService.localSimulatorURL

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
                }
                .elevatedCard(colors: colors, padding: 16)

                // Lawyer Details Card (if advocate)
                if let lp = user?.lawyerProfile {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("ADVOCATE CREDENTIALS")
                            .font(AppTypography.micro)
                            .tracking(0.8)
                            .foregroundColor(colors.textMuted)

                        ProfileRow(label: "Specialization", value: lp.specialization)
                        ProfileRow(label: "Bar License", value: lp.barLicenseNumber ?? lp.barNumber ?? "—")
                        ProfileRow(label: "Experience", value: "\(lp.experience) years")
                        ProfileRow(label: "Hourly Rate", value: "NPR \(Int(lp.hourlyRate))")
                        ProfileRow(label: "Office", value: lp.officeLocation)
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

                // API Environment
                VStack(alignment: .leading, spacing: 10) {
                    Text("API ENVIRONMENT")
                        .font(AppTypography.micro)
                        .tracking(0.8)
                        .foregroundColor(colors.textMuted)

                    Picker("Server", selection: $useLocalServer) {
                        Text("Render Production").tag(false)
                        Text("Local Simulator").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: useLocalServer) { isLocal in
                        if isLocal {
                            APIService.shared.useLocalSimulator()
                        } else {
                            APIService.shared.useProduction()
                        }
                    }

                    Text(APIService.shared.baseURL)
                        .font(.caption2)
                        .foregroundColor(colors.textMuted)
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
            if let uiImage = UIImage(data: rawData),
               let jpeg = uiImage.jpegData(compressionQuality: 0.78) {
                selectedImageData = jpeg
                localPreviewDataURL = "data:image/jpeg;base64,\(jpeg.base64EncodedString())"
                return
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
