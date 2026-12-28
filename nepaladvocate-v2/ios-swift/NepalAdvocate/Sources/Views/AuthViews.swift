import AuthenticationServices
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Login View

public struct LoginView: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.colorScheme) private var colorScheme

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showServerConfig: Bool = false
    @State private var useLocalServer: Bool = APIService.shared.baseURL == APIService.localSimulatorURL
    @State private var appeared: Bool = false

    public init() {}

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.spacingMD) {
                // Editorial Legal-Tech Header
                AuthEditorialHeader(
                    title: "NepalAdvocate",
                    subtitle: "Verified Nepal Advocates & Legal AI"
                )
                .padding(.top, 12)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 10)

                // Status / Error Banner
                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Immediate Quick & Social Auth (visible above the fold without scrolling)
                VStack(spacing: 10) {
                    if authManager.canUseBiometrics && authManager.hasSavedBiometricSession {
                        Button {
                            Task {
                                await authManager.authenticateWithBiometrics()
                            }
                        } label: {
                            BiometricAuthButtonLabel(
                                biometricName: authManager.biometricDisplayName,
                                isLoading: authManager.isLoading
                            )
                        }
                        .buttonStyle(ScalePressButtonStyle())
                        .disabled(authManager.isLoading)
                    }

                    Button {
                        Task {
                            await authManager.signInWithGoogle()
                        }
                    } label: {
                        GoogleAuthButtonLabel(
                            title: "Continue with Google",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading)

                    AppleSignInButtonView(colorScheme: colorScheme) { result in
                        Task {
                            await authManager.signInWithApple(result: result)
                        }
                    }
                    .disabled(authManager.isLoading)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)

                AuthDividerRow(text: "or sign in with email")

                // Email & Password Card
                VStack(spacing: 14) {
                    AuthLabeledField(label: "Email Address") {
                        AuthInputField(
                            icon: "envelope.fill",
                            placeholder: "you@example.com",
                            text: $email,
                            keyboardType: .emailAddress,
                            contentType: .emailAddress
                        )
                    }

                    AuthLabeledField(label: "Password") {
                        AuthSecureInputField(
                            icon: "lock.fill",
                            placeholder: "Enter your password",
                            text: $password,
                            contentType: .password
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
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)

                    Button {
                        Task {
                            await authManager.loginWithFirebase(
                                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                                password: password
                            )
                        }
                    } label: {
                        FirebaseAuthButtonLabel(
                            title: "Sign In with Firebase",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)
                }
                .elevatedCard(colors: colors, padding: 18)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)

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
                .padding(.top, 2)

                // Compact Server Environment Switcher
                VStack(spacing: 8) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showServerConfig.toggle()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(useLocalServer ? colors.warning : colors.success)
                                .frame(width: 6, height: 6)
                            Text(useLocalServer ? "Local Simulator" : "Production API")
                                .font(.caption.weight(.medium))
                            Image(systemName: showServerConfig ? "chevron.up" : "chevron.down")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .foregroundColor(colors.textMuted)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(colors.cardBackground)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(colors.cardBorder, lineWidth: 1))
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
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                }
                .padding(.top, 2)
            }
            .padding(.horizontal, AppTheme.spacingMD)
            .padding(.bottom, 28)
        }
        .background(AuthAmbientBackground(colors: colors))
        .navigationBarHidden(true)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: authManager.errorMessage)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: authManager.statusMessage)
        .onAppear {
            authManager.clearMessages()
            withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                appeared = true
            }
        }
        .sheet(isPresented: $authManager.showAppleFallbackSheet) {
            AppleFallbackAuthSheet()
                .environmentObject(authManager)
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

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.spacingMD) {
                // Editorial Header
                VStack(alignment: .leading, spacing: 6) {
                    StatusPillBadge(
                        title: "JOIN NEPALADVOCATE",
                        icon: "sparkles",
                        foreground: colors.accent,
                        background: colors.primarySoft
                    )

                    Text("Create Account")
                        .font(AppTypography.display)
                        .foregroundColor(colors.textPrimary)

                    Text("Select your role and register in seconds.")
                        .font(AppTypography.subheadline)
                        .foregroundColor(colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)

                // Role Picker
                HStack(spacing: 10) {
                    RoleOptionButton(
                        title: "Client",
                        subtitle: "Seek legal counsel",
                        icon: "person.fill",
                        isSelected: role == "CLIENT"
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            role = "CLIENT"
                            localValidationError = nil
                        }
                    }

                    RoleOptionButton(
                        title: "Advocate",
                        subtitle: "Verified lawyer",
                        icon: "scale.3d",
                        isSelected: role == "LAWYER"
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            role = "LAWYER"
                            localValidationError = nil
                        }
                    }
                }

                if let error = localValidationError ?? authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Immediate Social Registration Buttons (visible without scrolling!)
                VStack(spacing: 10) {
                    Button {
                        submitGoogleRegistration()
                    } label: {
                        GoogleAuthButtonLabel(
                            title: role == "LAWYER" ? "Continue with Google (Advocate)" : "Continue with Google",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading)

                    AppleSignInButtonView(colorScheme: colorScheme) { result in
                        submitAppleRegistration(result: result)
                    }
                    .disabled(authManager.isLoading)

                    if role == "LAWYER" && barLicenseNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HStack(spacing: 6) {
                            Image(systemName: "info.circle.fill")
                                .font(.caption2)
                                .foregroundColor(colors.gold)
                            Text("Enter your Nepal Bar License No. below before Advocate social sign-up.")
                                .font(.caption)
                                .foregroundColor(colors.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 2)
                    }
                }

                AuthDividerRow(text: "or register with email")

                // Email Registration Card
                VStack(spacing: 14) {
                    HStack(spacing: AppTheme.spacingSM) {
                        AuthInputField(
                            icon: "person",
                            placeholder: "First Name",
                            text: $firstName,
                            contentType: .givenName
                        )
                        AuthInputField(
                            icon: "person",
                            placeholder: "Last Name",
                            text: $lastName,
                            contentType: .familyName
                        )
                    }

                    AuthInputField(
                        icon: "envelope",
                        placeholder: "Email Address",
                        text: $email,
                        keyboardType: .emailAddress,
                        contentType: .emailAddress
                    )

                    AuthInputField(
                        icon: "phone",
                        placeholder: "Phone (optional, e.g. +977...)",
                        text: $phone,
                        keyboardType: .phonePad,
                        contentType: .telephoneNumber
                    )

                    AuthSecureInputField(
                        icon: "lock",
                        placeholder: "Password (min 6 chars)",
                        text: $password,
                        contentType: .newPassword
                    )

                    AuthSecureInputField(
                        icon: "lock.shield",
                        placeholder: "Confirm Password",
                        text: $confirmPassword,
                        contentType: .newPassword
                    )

                    if role == "LAWYER" {
                        VStack(alignment: .leading, spacing: 12) {
                            Divider().background(colors.divider)

                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(colors.gold)
                                Text("Advocate Credentials")
                                    .font(AppTypography.headline)
                                    .foregroundColor(colors.textPrimary)
                            }

                            AuthInputField(
                                icon: "number",
                                placeholder: "Nepal Bar License No. *",
                                text: $barLicenseNumber
                            )
                            AuthInputField(
                                icon: "books.vertical",
                                placeholder: "Specialization",
                                text: $specialization
                            )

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

                            AuthInputField(
                                icon: "mappin.and.ellipse",
                                placeholder: "Office Location",
                                text: $officeLocation
                            )
                            AuthInputField(
                                icon: "text.alignleft",
                                placeholder: "Short Bio (optional)",
                                text: $bio
                            )
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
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
                        AuthPrimaryButtonLabel(
                            title: "Continue & Verify Email",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading)
                }
                .elevatedCard(colors: colors, padding: 18)
            }
            .padding(AppTheme.spacingMD)
            .padding(.bottom, 24)
        }
        .background(AuthAmbientBackground(colors: colors))
        .navigationTitle("Register")
        .navigationBarTitleDisplayMode(.inline)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: role)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: localValidationError)
        .onAppear {
            authManager.clearMessages()
        }
    }

    private func buildLawyerDetailsIfNeeded() -> GoogleLawyerRegistration? {
        guard role == "LAWYER" else { return nil }
        let trimmedLicense = barLicenseNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedLicense.isEmpty else { return nil }
        return GoogleLawyerRegistration(
            barLicenseNumber: trimmedLicense,
            specialization: specialization.isEmpty ? "Corporate & Civil Law" : specialization,
            experience: Int(experienceText),
            hourlyRate: Double(hourlyRateText),
            officeLocation: officeLocation.isEmpty ? "Kathmandu, Nepal" : officeLocation,
            bio: bio.isEmpty ? nil : bio
        )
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
            guard let details = buildLawyerDetailsIfNeeded() else {
                localValidationError = "Please enter your Nepal Bar License No. below before Advocate sign-up."
                return
            }
            Task {
                await authManager.signInWithGoogle(role: "LAWYER", lawyerDetails: details)
            }
        } else {
            Task {
                await authManager.signInWithGoogle(role: "CLIENT")
            }
        }
    }

    private func submitAppleRegistration(result: Result<ASAuthorization, Error>) {
        localValidationError = nil
        guard acceptedTerms else {
            localValidationError = "Please accept the Terms of Service and Privacy Policy."
            return
        }

        if role == "LAWYER" {
            guard let details = buildLawyerDetailsIfNeeded() else {
                localValidationError = "Please enter your Nepal Bar License No. below, then tap Continue with Apple."
                return
            }
            Task {
                await authManager.signInWithApple(result: result, role: "LAWYER", lawyerDetails: details)
            }
        } else {
            Task {
                await authManager.signInWithApple(result: result, role: "CLIENT")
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

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.spacingLG) {
                // Emblem
                ZStack {
                    Circle()
                        .fill(colors.primarySoft)
                        .frame(width: 84, height: 84)
                    Circle()
                        .stroke(colors.primary.opacity(0.2), lineWidth: 1.5)
                        .frame(width: 84, height: 84)
                    Image(systemName: "envelope.badge.shield.half.filled")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(colors.primary)
                }
                .padding(.top, 28)

                VStack(spacing: 8) {
                    Text("Verify Your Email")
                        .font(AppTypography.display)
                        .foregroundColor(colors.textPrimary)

                    Text("Enter the 6-digit verification code sent to")
                        .font(AppTypography.subheadline)
                        .foregroundColor(colors.textSecondary)

                    Text(email)
                        .font(.subheadline.bold())
                        .foregroundColor(colors.primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(colors.primarySoft)
                        .clipShape(Capsule())
                }
                .multilineTextAlignment(.center)

                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                }

                VStack(spacing: 20) {
                    SixDigitOTPField(code: $otp)

                    Button {
                        Task {
                            await authManager.verifyOTP(
                                email: email,
                                otp: otp,
                                purpose: purpose
                            )
                        }
                    } label: {
                        AuthPrimaryButtonLabel(
                            title: "Verify & Continue",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading || otp.count < 6)

                    HStack(spacing: 16) {
                        Button {
                            Task {
                                await authManager.resendOTP(email: email, purpose: purpose)
                            }
                        } label: {
                            Label("Resend Code", systemImage: "arrow.clockwise")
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
                .elevatedCard(colors: colors, padding: 20)
            }
            .padding(AppTheme.spacingMD)
        }
        .background(AuthAmbientBackground(colors: colors))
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

        ScrollView(showsIndicators: false) {
            VStack(spacing: AppTheme.spacingMD) {
                VStack(alignment: .leading, spacing: 8) {
                    StatusPillBadge(
                        title: codeSent ? "STEP 2 OF 2 • RESET" : "STEP 1 OF 2 • RECOVERY",
                        icon: codeSent ? "lock.rotation" : "key.fill",
                        foreground: colors.accent,
                        background: colors.primarySoft
                    )

                    Text(codeSent ? "Reset Password" : "Forgot Password")
                        .font(AppTypography.display)
                        .foregroundColor(colors.textPrimary)

                    Text(
                        codeSent
                            ? "Enter the 6-digit code sent to \(email) and choose a new password."
                            : "Enter your registered email address and we will send a 6-digit reset code."
                    )
                    .font(AppTypography.subheadline)
                    .foregroundColor(colors.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 12)

                if let error = authManager.errorMessage {
                    AuthBanner(text: error, isError: true)
                } else if let status = authManager.statusMessage {
                    AuthBanner(text: status, isError: false)
                }

                VStack(spacing: 16) {
                    AuthLabeledField(label: "Email Address") {
                        AuthInputField(
                            icon: "envelope",
                            placeholder: "you@example.com",
                            text: $email,
                            keyboardType: .emailAddress,
                            contentType: .emailAddress
                        )
                        .disabled(codeSent)
                        .opacity(codeSent ? 0.7 : 1.0)
                    }

                    if codeSent {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("6-Digit Verification Code")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(colors.textSecondary)
                            SixDigitOTPField(code: $otp)
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))

                        AuthLabeledField(label: "New Password") {
                            AuthSecureInputField(
                                icon: "lock",
                                placeholder: "Min 6 characters",
                                text: $newPassword,
                                contentType: .newPassword
                            )
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    Button {
                        Task {
                            let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                            if !codeSent {
                                let ok = await authManager.forgotPassword(email: cleanEmail)
                                if ok {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                        codeSent = true
                                    }
                                }
                            } else {
                                let ok = await authManager.resetPassword(
                                    email: cleanEmail,
                                    otp: otp,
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
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading || email.isEmpty || (codeSent && (otp.count < 6 || newPassword.count < 6)))

                    if resetSuccess {
                        Button {
                            dismiss()
                        } label: {
                            Label("Back to Sign In", systemImage: "arrow.left")
                                .font(.subheadline.bold())
                                .foregroundColor(colors.accent)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                    }
                }
                .elevatedCard(colors: colors, padding: 20)
            }
            .padding(AppTheme.spacingMD)
        }
        .background(AuthAmbientBackground(colors: colors))
        .navigationTitle("Account Recovery")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            authManager.clearMessages()
        }
    }
}

// MARK: - 6-Box OTP Entry Component

private struct SixDigitOTPField: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var code: String
    @FocusState private var isFocused: Bool

    private let digitCount = 6

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let digits = Array(code.prefix(digitCount))

        ZStack {
            // Hidden input field capturing numeric & One-Time Code autofill
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isFocused)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .onChange(of: code) { newValue in
                    let filtered = newValue.filter { $0.isNumber }
                    let capped = String(filtered.prefix(digitCount))
                    if capped != newValue {
                        code = capped
                    }
                }

            HStack(spacing: 8) {
                ForEach(0..<digitCount, id: \.self) { index in
                    let char = index < digits.count ? String(digits[index]) : ""
                    let isActive = isFocused && (index == digits.count || (digits.count == digitCount && index == digitCount - 1))
                    let isFilled = !char.isEmpty

                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isActive ? colors.primarySoft : colors.inputBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(
                                        isActive ? colors.accent : (isFilled ? colors.primary : colors.cardBorder),
                                        lineWidth: isActive ? 2 : 1.2
                                    )
                            )

                        Text(char)
                            .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundColor(colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .scaleEffect(isActive ? 1.03 : 1.0)
                    .animation(.spring(response: 0.2, dampingFraction: 0.75), value: code)
                    .animation(.spring(response: 0.2, dampingFraction: 0.75), value: isFocused)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                isFocused = true
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isFocused = true
            }
        }
    }
}

// MARK: - Editorial & Social Auth Components

private struct AuthAmbientBackground: View {
    let colors: AppColors

    var body: some View {
        ZStack(alignment: .top) {
            colors.background.ignoresSafeArea()
            RadialGradient(
                colors: [colors.primary.opacity(0.09), Color.clear],
                center: .topLeading,
                startRadius: 20,
                endRadius: 340
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [colors.gold.opacity(0.07), Color.clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 280
            )
            .ignoresSafeArea()
        }
    }
}

private struct AuthEditorialHeader: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let subtitle: String

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [colors.gradientStart, colors.gradientEnd],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 68, height: 68)
                    .shadow(color: colors.primary.opacity(0.28), radius: 14, y: 7)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(colors.gold.opacity(0.45), lineWidth: 1)
                    )

                Image(systemName: "scale.3d")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(colors.textInverse)
            }

            VStack(spacing: 4) {
                Text(title)
                    .font(AppTypography.display)
                    .foregroundColor(colors.textPrimary)

                Text(subtitle)
                    .font(AppTypography.subheadline)
                    .foregroundColor(colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

private struct AppleSignInButtonView: View {
    let colorScheme: ColorScheme
    let onCompletion: (Result<ASAuthorization, Error>) -> Void

    var body: some View {
        SignInWithAppleButton(.continue) { request in
            request.requestedScopes = [.fullName, .email]
        } onCompletion: { result in
            onCompletion(result)
        }
        .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
        .frame(height: 50)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
    }
}

private struct AppleFallbackAuthSheet: View {
    @EnvironmentObject private var authManager: AuthManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var fullName: String = ""
    @State private var isSignUp: Bool = false

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    VStack(spacing: 6) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundColor(colors.textPrimary)
                        Text("Continue with Apple ID")
                            .font(.title3.weight(.bold))
                            .foregroundColor(colors.textPrimary)
                        Text("Native Apple Sign-In requires an App Store-signed build. Sign in with your Apple ID email below or continue with Google.")
                            .font(.footnote)
                            .foregroundColor(colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 8)

                    if let error = authManager.errorMessage {
                        AuthBanner(text: error, isError: true)
                    }

                    Picker("Mode", selection: $isSignUp) {
                        Text("Sign In").tag(false)
                        Text("Create Account").tag(true)
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 12) {
                        if isSignUp {
                            AuthLabeledField(label: "Full Name") {
                                AuthInputField(
                                    icon: "person.fill",
                                    placeholder: "Your full name",
                                    text: $fullName,
                                    keyboardType: .default,
                                    contentType: .name
                                )
                            }
                        }

                        AuthLabeledField(label: "Apple ID Email") {
                            AuthInputField(
                                icon: "envelope.fill",
                                placeholder: "you@icloud.com",
                                text: $email,
                                keyboardType: .emailAddress,
                                contentType: .emailAddress
                            )
                        }

                        AuthLabeledField(label: "Password") {
                            AuthSecureInputField(
                                icon: "lock.fill",
                                placeholder: "Enter password",
                                text: $password,
                                contentType: .password
                            )
                        }

                        Button {
                            Task {
                                await authManager.signInWithAppleFallbackEmail(
                                    email: email,
                                    password: password,
                                    fullName: isSignUp ? fullName : nil,
                                    isSignUp: isSignUp
                                )
                            }
                        } label: {
                            AuthPrimaryButtonLabel(
                                title: isSignUp ? "Create Account" : "Sign In",
                                isLoading: authManager.isLoading
                            )
                        }
                        .buttonStyle(ScalePressButtonStyle())
                        .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)
                    }
                    .elevatedCard(colors: colors, padding: 16)

                    AuthDividerRow(text: "or")

                    Button {
                        let role = authManager.pendingAppleFallbackRole
                        let details = authManager.pendingAppleFallbackLawyerDetails
                        authManager.showAppleFallbackSheet = false
                        Task {
                            await authManager.signInWithGoogle(role: role, lawyerDetails: details)
                        }
                    } label: {
                        GoogleAuthButtonLabel(
                            title: "Continue with Google",
                            isLoading: authManager.isLoading
                        )
                    }
                    .buttonStyle(ScalePressButtonStyle())
                    .disabled(authManager.isLoading)
                }
                .padding(AppTheme.spacingMD)
            }
            .background(AuthAmbientBackground(colors: colors))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        authManager.showAppleFallbackSheet = false
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct BiometricAuthButtonLabel: View {
    @Environment(\.colorScheme) private var colorScheme
    let biometricName: String
    let isLoading: Bool

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        let iconName = biometricName == "Face ID" ? "faceid" : "touchid"

        HStack(spacing: 10) {
            Image(systemName: iconName)
                .font(.title3.weight(.semibold))
                .foregroundColor(colors.primary)
            Text("Sign in with \(biometricName)")
                .font(.subheadline.weight(.bold))
                .foregroundColor(colors.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(colors.primarySoft)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                .stroke(colors.primary.opacity(0.35), lineWidth: 1.2)
        )
        .opacity(isLoading ? 0.6 : 1.0)
    }
}

private struct AuthLabeledField<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    let label: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(colors.textSecondary)
            content()
        }
    }
}

private struct AuthInputField: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var contentType: UITextContentType? = nil

    var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(colors.textMuted)
                .frame(width: 18)

            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .textContentType(contentType)
                .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .sentences)
                .autocorrectionDisabled(keyboardType == .emailAddress)
                .foregroundColor(colors.textPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(colors.inputBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                .stroke(colors.cardBorder, lineWidth: 1)
        )
    }
}

private struct AuthSecureInputField: View {
    @Environment(\.colorScheme) private var colorScheme
    let icon: String
    let placeholder: String
    @Binding var text: String
    var contentType: UITextContentType? = nil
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
                        .textContentType(contentType)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } else {
                    SecureField(placeholder, text: $text)
                        .textContentType(contentType)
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
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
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
                .font(AppTypography.headline)
                .foregroundColor(colors.textInverse)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(
            LinearGradient(
                colors: [colors.gradientStart, colors.gradientEnd],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .shadow(color: colors.primary.opacity(0.22), radius: 8, y: 4)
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
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                .stroke((isError ? colors.error : colors.success).opacity(0.25), lineWidth: 1)
        )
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
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected ? colors.primary : colors.inputBackground)
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(isSelected ? colors.textInverse : colors.textMuted)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundColor(colors.textPrimary)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(colors.textSecondary)
                }
                Spacer()
            }
            .padding(11)
            .background(isSelected ? colors.primarySoft : colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                    .stroke(isSelected ? colors.primary : colors.cardBorder, lineWidth: isSelected ? 1.6 : 1)
            )
        }
        .buttonStyle(ScalePressButtonStyle())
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
        .frame(height: 50)
        .background(colors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                .stroke(colors.cardBorder, lineWidth: 1.2)
        )
        .shadow(color: colors.cardShadow, radius: 6, y: 3)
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
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cornerRadiusButton, style: .continuous)
                .stroke(colors.warning.opacity(0.35), lineWidth: 1)
        )
    }
}
