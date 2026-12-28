import SwiftUI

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

        ScrollView {
            VStack(spacing: AppTheme.spacingMD) {
                // Identity Card
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [colors.gradientStart, colors.gradientEnd],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 82, height: 82)
                        Text(user?.initials ?? "NA")
                            .font(.title.bold())
                            .foregroundColor(colors.textInverse)
                    }

                    Text(user?.fullName ?? "NepalAdvocate User")
                        .font(.title3.bold())
                        .foregroundColor(colors.textPrimary)

                    Text(user?.email ?? "")
                        .font(.subheadline)
                        .foregroundColor(colors.textSecondary)

                    HStack(spacing: 8) {
                        let isLawyer = user?.isLawyer ?? false
                        Text(isLawyer ? "ADVOCATE" : "CLIENT")
                            .font(.caption2.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(isLawyer ? colors.roleBadgeLawyerBg : colors.roleBadgeClientBg)
                            .foregroundColor(isLawyer ? colors.roleBadgeLawyerText : colors.roleBadgeClientText)
                            .cornerRadius(AppTheme.cornerRadiusPill)

                        if user?.isEmailVerified == true {
                            Label("Email Verified", systemImage: "checkmark.seal.fill")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(colors.successSoft)
                                .foregroundColor(colors.success)
                                .cornerRadius(AppTheme.cornerRadiusPill)
                        }
                    }

                    Button {
                        showEditProfile = true
                    } label: {
                        Label("Edit Profile", systemImage: "pencil")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.primary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 9)
                            .background(colors.primarySoft)
                            .cornerRadius(AppTheme.cornerRadiusPill)
                    }
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity)
                .padding(20)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )

                // Lawyer Details Card (if advocate)
                if let lp = user?.lawyerProfile {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Advocate Credentials")
                            .font(.headline)
                            .foregroundColor(colors.textPrimary)

                        ProfileRow(label: "Specialization", value: lp.specialization)
                        ProfileRow(label: "Bar License", value: lp.barLicenseNumber ?? lp.barNumber ?? "—")
                        ProfileRow(label: "Experience", value: "\(lp.experience) years")
                        ProfileRow(label: "Hourly Rate", value: "NPR \(Int(lp.hourlyRate))")
                        ProfileRow(label: "Office", value: lp.officeLocation)
                    }
                    .padding(16)
                    .background(colors.cardBackground)
                    .cornerRadius(AppTheme.cornerRadiusCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                            .stroke(colors.cardBorder, lineWidth: 1)
                    )
                }

                // Appearance Settings
                VStack(alignment: .leading, spacing: 12) {
                    Text("Appearance")
                        .font(.headline)
                        .foregroundColor(colors.textPrimary)

                    Picker("Theme", selection: $themeManager.mode) {
                        ForEach(AppThemeMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(16)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )

                // API Environment
                VStack(alignment: .leading, spacing: 10) {
                    Text("API Environment")
                        .font(.headline)
                        .foregroundColor(colors.textPrimary)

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
                .padding(16)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )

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
                        .cornerRadius(AppTheme.cornerRadiusButton)
                }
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

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let isLawyer = authManager.currentUser?.isLawyer ?? false

        NavigationStack {
            Form {
                if let error = authManager.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(colors.error)
                            .font(.footnote)
                    }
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

    private func save() async {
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
