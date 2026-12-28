import SwiftUI

// MARK: - Login View

public struct LoginView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showServerConfig: Bool = false
    @State private var useLocalServer: Bool = APIService.shared.baseURL == APIService.localSimulatorURL

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ScrollView {
            VStack(spacing: AppTheme.spacingLG) {
                // Hero Header
                VStack(spacing: AppTheme.spacingSM) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [colors.gradientStart, colors.gradientEnd],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 76, height: 76)
                            .shadow(color: colors.primary.opacity(0.28), radius: 14, y: 8)

                        Image(systemName: "scale.3d")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundColor(colors.textInverse)
                    }

                    Text("NepalAdvocate")
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundColor(colors.textPrimary)

                    Text("Verified Nepal Lawyers & Legal AI Counsel")
                        .font(.subheadline)
                        .foregroundColor(colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 28)

                // Status / Error Banner
                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                }

                // Login Card
                VStack(spacing: AppTheme.spacingMD) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email Address")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(colors.textSecondary)

                        AuthInputField(
                            icon: "envelope.fill",
                            placeholder: "you@example.com",
                            text: $email,
                            keyboardType: .emailAddress
                        )
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(colors.textSecondary)

                        AuthSecureInputField(
                            icon: "lock.fill",
                            placeholder: "Enter your password",
                            text: $password
                        )
                    }

                    HStack {
                        Spacer()
                        NavigationLink {
                            ForgotPasswordView()
                        } label: {
                            Text("Forgot Password?")
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(colors.accent)
                        }
                    }

                    Button {
                        Task {
                            await authManager.login(
                                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                password: password
                            )
                        }
                    } label: {
                        AuthPrimaryButtonLabel(
                            title: "Sign In",
                            isLoading: authManager.isLoading
                        )
                    }
                    .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)

                    AuthDividerRow(text: "or continue with")

                    VStack(spacing: 10) {
                        Button {
                            Task {
                                await authManager.signInWithGoogle()
                            }
                        } label: {
                            GoogleAuthButtonLabel(title: "Continue with Google", isLoading: authManager.isLoading)
                        }
                        .disabled(authManager.isLoading)

                        Button {
                            Task {
                                await authManager.loginWithFirebase(
                                    email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                    password: password
                                )
                            }
                        } label: {
                            FirebaseAuthButtonLabel(title: "Sign In with Firebase", isLoading: authManager.isLoading)
                        }
                        .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)
                    }
                }
                .padding(20)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )

                // Register Link
                HStack(spacing: 6) {
                    Text("New to NepalAdvocate?")
                        .font(.subheadline)
                        .foregroundColor(colors.textSecondary)

                    NavigationLink {
                        RegisterView()
                    } label: {
                        Text("Create Account")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(colors.accent)
                    }
                }

                // Server Environment Switcher
                VStack(spacing: 8) {
                    Button {
                        withAnimation { showServerConfig.toggle() }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "server.rack")
                                .font(.caption2)
                            Text(useLocalServer ? "Server: Local Simulator" : "Server: Render Production")
                                .font(.caption.weight(.medium))
                        }
                        .foregroundColor(colors.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(colors.cardBackground)
                        .cornerRadius(AppTheme.cornerRadiusPill)
                        .overlay(
                            Capsule().stroke(colors.cardBorder, lineWidth: 1)
                        )
                    }

                    if showServerConfig {
                        Picker("API Server", selection: $useLocalServer) {
                            Text("Production").tag(false)
                            Text("Localhost").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: useLocalServer) { isLocal in
                            if isLocal {
                                APIService.shared.useLocalSimulator()
                            } else {
                                APIService.shared.useProduction()
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, AppTheme.spacingMD)
            .padding(.bottom, 32)
        }
        .background(colors.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .onAppear {
            authManager.clearMessages()
        }
    }
}

// MARK: - Register View

public struct RegisterView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var role: String = "CLIENT"
    @State private var firstName: String = ""
    @State private var lastName: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    // Lawyer-specific fields
    @State private var barLicenseNumber: String = ""
    @State private var specialization: String = "Corporate & Civil Law"
    @State private var experienceText: String = "3"
    @State private var hourlyRateText: String = "2500"
    @State private var officeLocation: String = "Kathmandu, Nepal"
    @State private var bio: String = ""

    @State private var acceptedTerms: Bool = true
    @State private var localValidationError: String?

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ScrollView {
            VStack(spacing: AppTheme.spacingMD) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Create Account")
                        .font(.title.bold())
                        .foregroundColor(colors.textPrimary)
                    Text("Join NepalAdvocate as a client or verified legal practitioner.")
                        .font(.subheadline)
                        .foregroundColor(colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)

                // Role Picker
                HStack(spacing: 10) {
                    RoleOptionButton(
                        title: "Client",
                        subtitle: "Seek legal help",
                        icon: "person.fill",
                        isSelected: role == "CLIENT"
                    ) {
                        role = "CLIENT"
                    }

                    RoleOptionButton(
                        title: "Advocate",
                        subtitle: "Provide counsel",
                        icon: "briefcase.fill",
                        isSelected: role == "LAWYER"
                    ) {
                        role = "LAWYER"
                    }
                }

                if let error = localValidationError ?? authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                }

                VStack(spacing: AppTheme.spacingMD) {
                    HStack(spacing: AppTheme.spacingSM) {
                        AuthInputField(icon: "person", placeholder: "First Name", text: $firstName)
                        AuthInputField(icon: "person", placeholder: "Last Name", text: $lastName)
                    }

                    AuthInputField(
                        icon: "envelope",
                        placeholder: "Email Address",
                        text: $email,
                        keyboardType: .emailAddress
                    )

                    AuthInputField(
                        icon: "phone",
                        placeholder: "Phone (optional, e.g. +977...)",
                        text: $phone,
                        keyboardType: .phonePad
                    )

                    AuthSecureInputField(icon: "lock", placeholder: "Password (min 6 chars)", text: $password)
                    AuthSecureInputField(icon: "lock.shield", placeholder: "Confirm Password", text: $confirmPassword)

                    if role == "LAWYER" {
                        Divider().background(colors.divider)

                        Text("Advocate Credentials")
                            .font(.subheadline.bold())
                            .foregroundColor(colors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        AuthInputField(icon: "number", placeholder: "Nepal Bar License No.", text: $barLicenseNumber)
                        AuthInputField(icon: "books.vertical", placeholder: "Specialization", text: $specialization)

                        HStack(spacing: AppTheme.spacingSM) {
                            AuthInputField(
                                icon: "clock",
                                placeholder: "Years Exp.",
                                text: $experienceText,
                                keyboardType: .numberPad
                            )
                            AuthInputField(
                                icon: "banknote",
                                placeholder: "Rate (NPR/hr)",
                                text: $hourlyRateText,
                                keyboardType: .numberPad
                            )
                        }

                        AuthInputField(icon: "mappin.and.ellipse", placeholder: "Office Location", text: $officeLocation)
                        AuthInputField(icon: "text.alignleft", placeholder: "Short Bio", text: $bio)
                    }

                    Toggle(isOn: $acceptedTerms) {
                        Text("I agree to the Terms of Service and Privacy Policy")
                            .font(.footnote)
                            .foregroundColor(colors.textSecondary)
                    }
                    .tint(colors.primary)

                    Button {
                        submitRegistration()
                    } label: {
                        AuthPrimaryButtonLabel(title: "Continue & Verify Email", isLoading: authManager.isLoading)
                    }
                    .disabled(authManager.isLoading)

                    AuthDividerRow(text: "or register faster")

                    Button {
                        submitGoogleRegistration()
                    } label: {
                        GoogleAuthButtonLabel(
                            title: role == "LAWYER" ? "Continue with Google (Advocate)" : "Continue with Google",
                            isLoading: authManager.isLoading
                        )
                    }
                    .disabled(authManager.isLoading)
                }
                .padding(18)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )
            }
            .padding(AppTheme.spacingMD)
        }
        .background(colors.background.ignoresSafeArea())
        .navigationTitle("Register")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            authManager.clearMessages()
        }
    }

    private func submitRegistration() {
        localValidationError = nil

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !firstName.isEmpty, !lastName.isEmpty, !trimmedEmail.isEmpty else {
            localValidationError = "Please fill in your name and email address."
            return
        }
        guard password.count >= 6 else {
            localValidationError = "Password must be at least 6 characters."
            return
        }
        guard password == confirmPassword else {
            localValidationError = "Passwords do not match."
            return
        }
        guard acceptedTerms else {
            localValidationError = "Please accept the Terms of Service and Privacy Policy."
            return
        }
        if role == "LAWYER" && barLicenseNumber.trimmingCharacters(in: .whitespaces).isEmpty {
            localValidationError = "Bar license number is required for advocates."
            return
        }

        let payload = RegisterRequest(
            email: trimmedEmail,
            password: password,
            firstName: firstName.trimmingCharacters(in: .whitespaces),
            lastName: lastName.trimmingCharacters(in: .whitespaces),
            role: role,
            phone: phone.isEmpty ? nil : phone,
            acceptedTerms: true,
            acceptedPrivacy: true,
            barLicenseNumber: role == "LAWYER" ? barLicenseNumber : nil,
            specialization: role == "LAWYER" ? specialization : nil,
            experience: role == "LAWYER" ? Int(experienceText) : nil,
            hourlyRate: role == "LAWYER" ? Double(hourlyRateText) : nil,
            officeLocation: role == "LAWYER" ? officeLocation : nil,
            bio: role == "LAWYER" && !bio.isEmpty ? bio : nil
        )

        Task {
            await authManager.register(payload)
        }
    }

    private func submitGoogleRegistration() {
        localValidationError = nil
        guard acceptedTerms else {
            localValidationError = "Please accept the Terms of Service and Privacy Policy."
            return
        }

        if role == "LAWYER" {
            let trimmedLicense = barLicenseNumber.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedLicense.isEmpty else {
                localValidationError = "Bar license number is required for advocates."
                return
            }
            let details = GoogleLawyerRegistration(
                barLicenseNumber: trimmedLicense,
                specialization: specialization.isEmpty ? "Corporate & Civil Law" : specialization,
                experience: Int(experienceText),
                hourlyRate: Double(hourlyRateText),
                officeLocation: officeLocation.isEmpty ? "Kathmandu, Nepal" : officeLocation,
                bio: bio.isEmpty ? nil : bio
            )
            Task {
                await authManager.signInWithGoogle(role: "LAWYER", lawyerDetails: details)
            }
        } else {
            Task {
                await authManager.signInWithGoogle(role: "CLIENT")
            }
        }
    }
}

// MARK: - OTP Verification View

public struct OTPVerificationView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    public let email: String
    public let purpose: String

    @State private var otp: String = ""

    public init(email: String, purpose: String = "registration") {
        self.email = email
        self.purpose = purpose
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ScrollView {
            VStack(spacing: AppTheme.spacingLG) {
                ZStack {
                    Circle()
                        .fill(colors.primarySoft)
                        .frame(width: 80, height: 80)
                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 34))
                        .foregroundColor(colors.primary)
                }
                .padding(.top, 32)

                VStack(spacing: 8) {
                    Text("Verify Your Email")
                        .font(.title2.bold())
                        .foregroundColor(colors.textPrimary)

                    Text("We sent a 6-digit verification code to")
                        .font(.subheadline)
                        .foregroundColor(colors.textSecondary)

                    Text(email)
                        .font(.subheadline.bold())
                        .foregroundColor(colors.primary)
                }
                .multilineTextAlignment(.center)

                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                }

                VStack(spacing: AppTheme.spacingMD) {
                    AuthInputField(
                        icon: "key.fill",
                        placeholder: "Enter 6-digit OTP",
                        text: $otp,
                        keyboardType: .numberPad
                    )

                    Button {
                        Task {
                            await authManager.verifyOTP(
                                email: email,
                                otp: otp.trimmingCharacters(in: .whitespacesAndNewlines),
                                purpose: purpose
                            )
                        }
                    } label: {
                        AuthPrimaryButtonLabel(title: "Verify & Continue", isLoading: authManager.isLoading)
                    }
                    .disabled(authManager.isLoading || otp.trimmingCharacters(in: .whitespaces).count < 4)

                    HStack(spacing: 16) {
                        Button {
                            Task {
                                await authManager.resendOTP(email: email, purpose: purpose)
                            }
                        } label: {
                            Text("Resend Code")
                                .font(.footnote.weight(.semibold))
                                .foregroundColor(colors.accent)
                        }
                        .disabled(authManager.isLoading)

                        Spacer()

                        Button {
                            authManager.logout()
                        } label: {
                            Text("Use Another Account")
                                .font(.footnote.weight(.medium))
                                .foregroundColor(colors.textSecondary)
                        }
                    }
                }
                .padding(20)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )
            }
            .padding(AppTheme.spacingMD)
        }
        .background(colors.background.ignoresSafeArea())
        .navigationTitle("Verification")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Forgot Password View

public struct ForgotPasswordView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    @State private var email: String = ""
    @State private var otp: String = ""
    @State private var newPassword: String = ""
    @State private var codeSent: Bool = false
    @State private var resetSuccess: Bool = false

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ScrollView {
            VStack(spacing: AppTheme.spacingMD) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(codeSent ? "Reset Password" : "Forgot Password")
                        .font(.title2.bold())
                        .foregroundColor(colors.textPrimary)

                    Text(
                        codeSent
                            ? "Enter the OTP sent to \(email) and choose a new password."
                            : "Enter your registered email address and we will send a password reset code."
                    )
                    .font(.subheadline)
                    .foregroundColor(colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)

                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                }

                VStack(spacing: AppTheme.spacingMD) {
                    AuthInputField(
                        icon: "envelope",
                        placeholder: "Email Address",
                        text: $email,
                        keyboardType: .emailAddress
                    )
                    .disabled(codeSent)

                    if codeSent {
                        AuthInputField(
                            icon: "key",
                            placeholder: "6-digit OTP",
                            text: $otp,
                            keyboardType: .numberPad
                        )

                        AuthSecureInputField(
                            icon: "lock",
                            placeholder: "New Password (min 6 chars)",
                            text: $newPassword
                        )
                    }

                    Button {
                        Task {
                            let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !codeSent {
                                let ok = await authManager.forgotPassword(email: cleanEmail)
                                if ok { codeSent = true }
                            } else {
                                let ok = await authManager.resetPassword(
                                    email: cleanEmail,
                                    otp: otp.trimmingCharacters(in: .whitespacesAndNewlines),
                                    newPassword: newPassword
                                )
                                if ok {
                                    resetSuccess = true
                                }
                            }
                        }
                    } label: {
                        AuthPrimaryButtonLabel(
                            title: codeSent ? "Reset Password" : "Send Reset Code",
                            isLoading: authManager.isLoading
                        )
                    }
                    .disabled(authManager.isLoading || email.isEmpty || (codeSent && (otp.isEmpty || newPassword.count < 6)))

                    if resetSuccess {
                        Button {
                            dismiss()
                        } label: {
                            Text("Back to Sign In")
                                .font(.subheadline.bold())
                                .foregroundColor(colors.accent)
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(20)
                .background(colors.cardBackground)
                .cornerRadius(AppTheme.cornerRadiusCard)
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.cornerRadiusCard)
                        .stroke(colors.cardBorder, lineWidth: 1)
                )
            }
            .padding(AppTheme.spacingMD)
        }
        .background(colors.background.ignoresSafeArea())
        .navigationTitle("Account Recovery")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            authManager.clearMessages()
        }
    }
}

// MARK: - Reusable Auth Components

private struct AuthInputField: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(colors.textMuted)
                .frame(width: 18)

            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .sentences)
                .autocorrectionDisabled(keyboardType == .emailAddress)
                .foregroundColor(colors.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(colors.inputBackground)
        .cornerRadius(AppTheme.cornerRadiusButton)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct AuthSecureInputField: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let placeholder: String
    @Binding var text: String
    @State private var isRevealed: Bool = false

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(colors.textMuted)
                .frame(width: 18)

            Group {
                if isRevealed {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } else {
                    SecureField(placeholder, text: $text)
                }
            }
            .foregroundColor(colors.textPrimary)

            Button {
                isRevealed.toggle()
            } label: {
                Image(systemName: isRevealed ? "eye.slash" : "eye")
                    .foregroundColor(colors.textMuted)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(colors.inputBackground)
        .cornerRadius(AppTheme.cornerRadiusButton)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct AuthPrimaryButtonLabel: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let isLoading: Bool

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 8) {
            if isLoading {
                ProgressView()
                    .tint(colors.textInverse)
            }
            Text(title)
                .font(.headline)
                .foregroundColor(colors.textInverse)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            LinearGradient(
                colors: [colors.gradientStart, colors.gradientEnd],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(AppTheme.cornerRadiusButton)
    }
}

private struct AuthBanner: View {
    @Environment(\.colorScheme) private var colorScheme
    let text: String
    let isError: Bool

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: isError ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                .foregroundColor(isError ? colors.error : colors.success)
            Text(text)
                .font(.footnote.weight(.medium))
                .foregroundColor(colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(isError ? colors.errorSoft : colors.successSoft)
        .cornerRadius(AppTheme.cornerRadiusButton)
    }
}

private struct RoleOptionButton: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(isSelected ? colors.primary : colors.textMuted)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(colors.textSecondary)
                }
                Spacer()
            }
            .padding(12)
            .background(isSelected ? colors.primarySoft : colors.cardBackground)
            .cornerRadius(AppTheme.cornerRadiusButton)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                    .stroke(isSelected ? colors.primary : colors.cardBorder, lineWidth: isSelected ? 1.5 : 1)
            )
        }
    }
}

private struct AuthDividerRow: View {
    @Environment(\.colorScheme) private var colorScheme
    let text: String

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 12) {
            Rectangle()
                .fill(colors.divider)
                .frame(height: 1)
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundColor(colors.textMuted)
                .fixedSize()
            Rectangle()
                .fill(colors.divider)
                .frame(height: 1)
        }
        .padding(.vertical, 2)
    }
}

private struct GoogleAuthButtonLabel: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let isLoading: Bool

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 10) {
            if isLoading {
                ProgressView()
                    .tint(colors.primary)
            } else {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 24, height: 24)
                        .overlay(Circle().stroke(colors.cardBorder, lineWidth: 1))
                    Text("G")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.26, green: 0.52, blue: 0.96))
                }
            }
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(colors.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .background(colors.inputBackground)
        .cornerRadius(AppTheme.cornerRadiusButton)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct FirebaseAuthButtonLabel: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let isLoading: Bool

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(.subheadline)
                .foregroundColor(colors.warning)
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundColor(colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(colors.warningSoft.opacity(0.45))
        .cornerRadius(AppTheme.cornerRadiusButton)
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton)
                .stroke(colors.warning.opacity(0.35), lineWidth: 1)
        )
    }
}
