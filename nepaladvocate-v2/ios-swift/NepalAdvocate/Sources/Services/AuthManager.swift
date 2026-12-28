import AuthenticationServices
import Foundation
import LocalAuthentication
import Security
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

@MainActor
public final class AuthManager: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    @Published public private(set) var currentUser: User?
    @Published public private(set) var token: String?
    @Published public private(set) var firebaseToken: String?
    @Published public private(set) var isAuthenticated: Bool = false
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    @Published public var statusMessage: String?
    @Published public var pendingVerificationEmail: String?
    @Published public var showAppleFallbackSheet: Bool = false
    public var pendingAppleFallbackRole: String = "CLIENT"
    public var pendingAppleFallbackLawyerDetails: GoogleLawyerRegistration? = nil
    @Published public var biometricEnabled: Bool = false {
        didSet {
            guard !isInitializingBiometrics else { return }
            UserDefaults.standard.set(biometricEnabled, forKey: biometricEnabledKey)
            if biometricEnabled {
                if let token, !token.isEmpty, let currentUser {
                    saveBiometricSessionToKeychain(token: token, user: currentUser, firebaseIdToken: firebaseToken)
                }
            } else {
                clearBiometricSessionFromKeychain()
            }
        }
    }
    @Published public private(set) var hasSavedBiometricSession: Bool = false

    private let tokenKey = "nepal_advocate_jwt_token"
    private let firebaseTokenKey = "nepal_advocate_firebase_token"
    private let userKey = "nepal_advocate_user_json"
    private let biometricEnabledKey = "nepal_advocate_biometric_enabled"
    private let keychainService = "com.nepaladvocate.ios.biometric"
    private let keychainAccount = "saved_auth_session"
    private var isInitializingBiometrics = false
    private var activeWebAuthSession: ASWebAuthenticationSession?

    private struct BiometricSessionPayload: Codable {
        let token: String
        let firebaseToken: String?
        let user: User
    }

    public var canUseBiometrics: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    public var biometricDisplayName: String {
        let context = LAContext()
        var error: NSError?
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch context.biometryType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        case .none:
            return "Biometrics"
        @unknown default:
            return "Biometrics"
        }
    }

    public override init() {
        super.init()
        isInitializingBiometrics = true
        self.biometricEnabled = UserDefaults.standard.bool(forKey: biometricEnabledKey)
        isInitializingBiometrics = false
        self.hasSavedBiometricSession = (loadBiometricSessionFromKeychain() != nil)
        restoreSession()
    }

    private func restoreSession() {
        let savedToken = UserDefaults.standard.string(forKey: tokenKey)
        self.firebaseToken = UserDefaults.standard.string(forKey: firebaseTokenKey)
        if let savedToken, !savedToken.isEmpty {
            self.token = savedToken
            APIService.shared.authToken = savedToken
            if let data = UserDefaults.standard.data(forKey: userKey),
               let decodedUser = try? JSONDecoder().decode(User.self, from: data) {
                self.currentUser = decodedUser
                self.isAuthenticated = true
            } else {
                self.isAuthenticated = true
            }
        }
    }

    private func persistSession(token: String, user: User, firebaseIdToken: String? = nil) {
        self.token = token
        self.currentUser = user
        self.isAuthenticated = true
        self.pendingVerificationEmail = nil
        APIService.shared.authToken = token
        UserDefaults.standard.set(token, forKey: tokenKey)
        if let firebaseIdToken, !firebaseIdToken.isEmpty {
            self.firebaseToken = firebaseIdToken
            UserDefaults.standard.set(firebaseIdToken, forKey: firebaseTokenKey)
        }
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
        if biometricEnabled {
            saveBiometricSessionToKeychain(
                token: token,
                user: user,
                firebaseIdToken: firebaseIdToken ?? self.firebaseToken
            )
        }
    }

    private func updateStoredUser(_ user: User) {
        self.currentUser = user
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
        if biometricEnabled, let token, !token.isEmpty {
            saveBiometricSessionToKeychain(token: token, user: user, firebaseIdToken: firebaseToken)
        }
    }

    public func clearMessages() {
        errorMessage = nil
        statusMessage = nil
    }

    // MARK: - Email / Password Login

    public func login(email: String, password: String) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.login(email: email, password: password)
            if let data = response.data, let token = data.token, let user = data.user {
                persistSession(token: token, user: user)
                return true
            }
            if response.data?.requiresVerification == true {
                pendingVerificationEmail = response.data?.email ?? email
            }
            errorMessage = response.message ?? "Login failed."
            return false
        } catch let error as APIError {
            if case .serverError(let statusCode, let message) = error,
               statusCode == 403,
               message.lowercased().contains("verify") {
                pendingVerificationEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            }
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Firebase Auth REST Login & Registration

    public func loginWithFirebase(email: String, password: String) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        do {
            let fbResponse = try await APIService.shared.firebaseSignInWithPassword(
                email: cleanEmail,
                password: password
            )
            let backendResponse = try await APIService.shared.googleAuth(
                GoogleAuthRequest(
                    idToken: fbResponse.idToken,
                    credential: fbResponse.idToken,
                    email: fbResponse.email ?? cleanEmail,
                    name: fbResponse.displayName
                )
            )
            if let data = backendResponse.data, let token = data.token, let user = data.user {
                persistSession(token: token, user: user, firebaseIdToken: fbResponse.idToken)
                return true
            }
            errorMessage = backendResponse.message ?? "Firebase sign-in failed."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func register(_ payload: RegisterRequest) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.register(payload)
            // Best-effort sync to Firebase Auth REST so the user also exists in Firebase
            let fullName = "\(payload.firstName) \(payload.lastName)".trimmingCharacters(in: .whitespaces)
            Task {
                if let fb = try? await APIService.shared.firebaseSignUp(
                    email: payload.email,
                    password: payload.password,
                    displayName: fullName
                ) {
                    await MainActor.run {
                        self.firebaseToken = fb.idToken
                        UserDefaults.standard.set(fb.idToken, forKey: self.firebaseTokenKey)
                    }
                }
            }
            pendingVerificationEmail = response.data?.email ?? payload.email
            statusMessage = response.message ?? "Verification code sent to your email."
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Google Sign-In (ASWebAuthenticationSession + /api/auth/google)

    public func signInWithGoogle(
        role: String = "CLIENT",
        lawyerDetails: GoogleLawyerRegistration? = nil
    ) async -> Bool {
        clearMessages()
        isLoading = true
        defer {
            isLoading = false
            activeWebAuthSession = nil
        }

        do {
            let initResponse = try await APIService.shared.initiateGoogleOAuth()
            guard let initData = initResponse.data,
                  let authURL = URL(string: initData.authUrl) else {
                errorMessage = initResponse.message ?? "Unable to start Google Sign-In."
                return false
            }

            let state = initData.state
            let pollResult = try await runGoogleWebAuthAndPoll(authURL: authURL, state: state)

            if pollResult.status == "ERROR" {
                errorMessage = pollResult.error ?? "Google authentication failed."
                return false
            }

            guard pollResult.status == "SUCCESS", let pollData = pollResult.data else {
                errorMessage = "Google Sign-In was cancelled."
                return false
            }

            let normalizedRole = role.uppercased() == "LAWYER" ? "LAWYER" : "CLIENT"
            if normalizedRole == "CLIENT",
               let token = pollData.token, !token.isEmpty,
               let user = pollData.user {
                persistSession(token: token, user: user, firebaseIdToken: pollData.idToken)
                return true
            }

            if let firebaseIdToken = pollData.idToken, !firebaseIdToken.isEmpty {
                let authResponse = try await APIService.shared.googleAuth(
                    GoogleAuthRequest(
                        idToken: firebaseIdToken,
                        credential: firebaseIdToken,
                        email: pollData.user?.email,
                        name: pollData.user?.fullName,
                        role: normalizedRole,
                        picture: pollData.user?.profilePicture,
                        barLicenseNumber: normalizedRole == "LAWYER" ? lawyerDetails?.barLicenseNumber : nil,
                        specialization: normalizedRole == "LAWYER" ? lawyerDetails?.specialization : nil,
                        experience: normalizedRole == "LAWYER" ? lawyerDetails?.experience : nil,
                        hourlyRate: normalizedRole == "LAWYER" ? lawyerDetails?.hourlyRate : nil,
                        officeLocation: normalizedRole == "LAWYER" ? lawyerDetails?.officeLocation : nil,
                        bio: normalizedRole == "LAWYER" ? lawyerDetails?.bio : nil
                    )
                )
                if let data = authResponse.data, let token = data.token, let user = data.user {
                    persistSession(token: token, user: user, firebaseIdToken: firebaseIdToken)
                    return true
                }
                errorMessage = authResponse.message ?? "Failed to complete Google Sign-In."
                return false
            }

            if let token = pollData.token, let user = pollData.user {
                persistSession(token: token, user: user)
                return true
            }

            errorMessage = "Google Sign-In did not return valid credentials."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func runGoogleWebAuthAndPoll(authURL: URL, state: String) async throws -> GoogleOAuthPollResponse {
        try await withCheckedThrowingContinuation { continuation in
            var hasResumed = false
            var pollingTask: Task<Void, Never>?

            @MainActor
            func finish(with result: Result<GoogleOAuthPollResponse, Error>) {
                guard !hasResumed else { return }
                hasResumed = true
                pollingTask?.cancel()
                activeWebAuthSession?.cancel()
                activeWebAuthSession = nil
                continuation.resume(with: result)
            }

            let session = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: "nepaladvocate"
            ) { _, _ in
                Task { @MainActor in
                    // Always check poll once when the web sheet closes (whether via redirect or user tap)
                    if let finalPoll = try? await APIService.shared.pollGoogleOAuthSession(state: state) {
                        finish(with: .success(finalPoll))
                    } else {
                        finish(with: .success(GoogleOAuthPollResponse(
                            success: false,
                            status: "CANCELLED",
                            data: nil,
                            error: nil,
                            message: "Google Sign-In cancelled."
                        )))
                    }
                }
            }

            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            self.activeWebAuthSession = session

            pollingTask = Task {
                for _ in 0..<60 {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    if Task.isCancelled || hasResumed { return }
                    if let poll = try? await APIService.shared.pollGoogleOAuthSession(state: state),
                       poll.status == "SUCCESS" || poll.status == "ERROR" {
                        await MainActor.run {
                            finish(with: .success(poll))
                        }
                        return
                    }
                }
            }

            if !session.start() {
                Task { @MainActor in
                    finish(with: .failure(APIError.serverError(statusCode: 0, message: "Could not open Google Sign-In browser session.")))
                }
            }
        }
    }

    public func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        #if canImport(UIKit)
        let scenes = UIApplication.shared.connectedScenes
        let windowScene = scenes.first as? UIWindowScene
        return windowScene?.windows.first(where: { $0.isKeyWindow }) ?? ASPresentationAnchor()
        #else
        return ASPresentationAnchor()
        #endif
    }

    // MARK: - Apple Sign-In (ASAuthorizationAppleIDCredential + Firebase accounts:signInWithIdp)

    public func signInWithApple(
        result: Result<ASAuthorization, Error>,
        role: String = "CLIENT",
        lawyerDetails: GoogleLawyerRegistration? = nil
    ) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        switch result {
        case .failure(let error):
            if let authError = error as? ASAuthorizationError {
                if authError.code == .canceled {
                    return false
                }
                if authError.code == .unknown || (error as NSError).code == 1000 {
                    // Sideloaded IPA builds without com.apple.developer.applesignin entitlement throw Error 1000.
                    // Never surface raw error 1000; open the in-app Apple ID email/Firebase fallback instead.
                    pendingAppleFallbackRole = role
                    pendingAppleFallbackLawyerDetails = lawyerDetails
                    showAppleFallbackSheet = true
                    return false
                }
            } else if (error as NSError).code == 1000 {
                pendingAppleFallbackRole = role
                pendingAppleFallbackLawyerDetails = lawyerDetails
                showAppleFallbackSheet = true
                return false
            }
            errorMessage = error.localizedDescription
            return false

        case .success(let authorization):
            guard let appleCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
                errorMessage = "Invalid Apple ID credential received."
                return false
            }

            let appleUserId = appleCredential.user
            let appleEmail = appleCredential.email
            let nameComponents = [
                appleCredential.fullName?.givenName,
                appleCredential.fullName?.familyName
            ].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            let appleFullName = nameComponents.isEmpty ? nil : nameComponents.joined(separator: " ")
            let appleIdToken = appleCredential.identityToken.flatMap { String(data: $0, encoding: .utf8) }
            let normalizedRole = role.uppercased() == "LAWYER" ? "LAWYER" : "CLIENT"

            var exchangedToken: String? = appleIdToken
            var firebaseIdToken: String?
            var resolvedEmail = appleEmail
            var resolvedName = appleFullName

            if let appleIdToken, !appleIdToken.isEmpty {
                if let fbResponse = try? await APIService.shared.firebaseSignInWithIdp(
                    providerId: "apple.com",
                    idToken: appleIdToken
                ) {
                    exchangedToken = fbResponse.idToken
                    firebaseIdToken = fbResponse.idToken
                    resolvedEmail = fbResponse.email ?? resolvedEmail
                    resolvedName = resolvedName ?? fbResponse.displayName ?? fbResponse.fullName
                }
            }

            do {
                let authResponse = try await APIService.shared.googleAuth(
                    GoogleAuthRequest(
                        idToken: exchangedToken,
                        credential: exchangedToken,
                        email: resolvedEmail,
                        name: resolvedName,
                        role: normalizedRole,
                        googleId: appleUserId,
                        appleUserId: appleUserId,
                        barLicenseNumber: normalizedRole == "LAWYER" ? lawyerDetails?.barLicenseNumber : nil,
                        specialization: normalizedRole == "LAWYER" ? lawyerDetails?.specialization : nil,
                        experience: normalizedRole == "LAWYER" ? lawyerDetails?.experience : nil,
                        hourlyRate: normalizedRole == "LAWYER" ? lawyerDetails?.hourlyRate : nil,
                        officeLocation: normalizedRole == "LAWYER" ? lawyerDetails?.officeLocation : nil,
                        bio: normalizedRole == "LAWYER" ? lawyerDetails?.bio : nil
                    )
                )
                if let data = authResponse.data, let token = data.token, let user = data.user {
                    persistSession(token: token, user: user, firebaseIdToken: firebaseIdToken)
                    return true
                }
                errorMessage = authResponse.message ?? "Apple Sign-In failed."
                return false
            } catch let error as APIError {
                errorMessage = error.errorDescription
                return false
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }
    }

    public func signInWithAppleFallbackEmail(
        email: String,
        password: String,
        fullName: String? = nil,
        isSignUp: Bool = false
    ) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedRole = pendingAppleFallbackRole.uppercased() == "LAWYER" ? "LAWYER" : "CLIENT"
        let lawyerDetails = pendingAppleFallbackLawyerDetails

        do {
            let fbResponse: FirebaseAuthResponse
            if isSignUp {
                fbResponse = try await APIService.shared.firebaseSignUp(
                    email: trimmedEmail,
                    password: password,
                    displayName: fullName?.trimmingCharacters(in: .whitespacesAndNewlines)
                )
            } else {
                fbResponse = try await APIService.shared.firebaseSignInWithPassword(
                    email: trimmedEmail,
                    password: password
                )
            }

            let authResponse = try await APIService.shared.googleAuth(
                GoogleAuthRequest(
                    idToken: fbResponse.idToken,
                    credential: fbResponse.idToken,
                    email: fbResponse.email ?? trimmedEmail,
                    name: fullName ?? fbResponse.displayName ?? fbResponse.fullName,
                    role: normalizedRole,
                    barLicenseNumber: normalizedRole == "LAWYER" ? lawyerDetails?.barLicenseNumber : nil,
                    specialization: normalizedRole == "LAWYER" ? lawyerDetails?.specialization : nil,
                    experience: normalizedRole == "LAWYER" ? lawyerDetails?.experience : nil,
                    hourlyRate: normalizedRole == "LAWYER" ? lawyerDetails?.hourlyRate : nil,
                    officeLocation: normalizedRole == "LAWYER" ? lawyerDetails?.officeLocation : nil,
                    bio: normalizedRole == "LAWYER" ? lawyerDetails?.bio : nil
                )
            )
            if let data = authResponse.data, let token = data.token, let user = data.user {
                showAppleFallbackSheet = false
                persistSession(token: token, user: user, firebaseIdToken: fbResponse.idToken)
                return true
            }
            errorMessage = authResponse.message ?? "Unable to complete Apple ID sign-in."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Biometric Authentication (Face ID / Touch ID + Keychain)

    public func authenticateWithBiometrics() async -> Bool {
        clearMessages()
        guard canUseBiometrics else {
            errorMessage = "\(biometricDisplayName) is not available on this device."
            return false
        }
        guard let savedSession = loadBiometricSessionFromKeychain() else {
            hasSavedBiometricSession = false
            errorMessage = "No saved biometric session found. Please sign in once first."
            return false
        }

        isLoading = true
        defer { isLoading = false }

        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        let reason = "Sign in to NepalAdvocate with \(biometricDisplayName)"

        do {
            let authenticated: Bool = try await withCheckedThrowingContinuation { continuation in
                context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                    if let authError {
                        continuation.resume(throwing: authError)
                    } else {
                        continuation.resume(returning: success)
                    }
                }
            }
            guard authenticated else {
                errorMessage = "\(biometricDisplayName) authentication failed."
                return false
            }

            persistSession(
                token: savedSession.token,
                user: savedSession.user,
                firebaseIdToken: savedSession.firebaseToken
            )
            Task { await self.refreshUser() }
            return true
        } catch let laError as LAError {
            if laError.code == .userCancel || laError.code == .systemCancel || laError.code == .appCancel {
                return false
            }
            errorMessage = laError.localizedDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    private func saveBiometricSessionToKeychain(token: String, user: User, firebaseIdToken: String?) {
        let payload = BiometricSessionPayload(token: token, firebaseToken: firebaseIdToken, user: user)
        guard let data = try? JSONEncoder().encode(payload) else { return }

        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemAdd(addQuery as CFDictionary, nil)
        hasSavedBiometricSession = (status == errSecSuccess)
    }

    private func loadBiometricSessionFromKeychain() -> BiometricSessionPayload? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return try? JSONDecoder().decode(BiometricSessionPayload.self, from: data)
    }

    private func clearBiometricSessionFromKeychain() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
        hasSavedBiometricSession = false
    }

    // MARK: - OTP & Password Reset

    public func verifyOTP(email: String, otp: String, purpose: String = "registration") async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.verifyOTP(email: email, otp: otp, purpose: purpose)
            if let data = response.data, let token = data.token, let user = data.user {
                persistSession(token: token, user: user)
                statusMessage = response.message
                return true
            }
            errorMessage = response.message ?? "OTP verification failed."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func resendOTP(email: String, purpose: String = "registration") async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.resendOTP(email: email, purpose: purpose)
            statusMessage = response.message ?? "A new verification code was sent."
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func forgotPassword(email: String) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.forgotPassword(email: email)
            statusMessage = response.message ?? "Password reset code sent."
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func resetPassword(email: String, otp: String, newPassword: String) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.resetPassword(email: email, otp: otp, newPassword: newPassword)
            statusMessage = response.message ?? "Password reset successful."
            return true
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: - Profile & Avatar

    public func updateProfile(_ payload: UpdateProfileRequest) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.updateProfile(payload)
            if let user = response.data?.user {
                updateStoredUser(user)
                statusMessage = response.message ?? "Profile updated."
                return true
            }
            errorMessage = response.message ?? "Failed to update profile."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func uploadAvatar(
        imageData: Data,
        filename: String = "avatar.jpg",
        mimeType: String = "image/jpeg"
    ) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.uploadAvatar(
                imageData: imageData,
                filename: filename,
                mimeType: mimeType
            )
            if let user = response.data?.user {
                updateStoredUser(user)
                statusMessage = response.message ?? "Profile photo updated."
                return true
            }
            errorMessage = response.message ?? "Failed to upload profile photo."
            return false
        } catch let error as APIError {
            errorMessage = error.errorDescription
            return false
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    public func refreshUser() async {
        guard isAuthenticated else { return }
        do {
            let response = try await APIService.shared.getMe()
            if let user = response.data?.user {
                updateStoredUser(user)
            }
        } catch APIError.unauthorized {
            logout()
        } catch {
            // Keep cached user if offline
        }
    }

    public func logout() {
        token = nil
        firebaseToken = nil
        currentUser = nil
        isAuthenticated = false
        pendingVerificationEmail = nil
        APIService.shared.authToken = nil
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: firebaseTokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
        clearMessages()
    }
}
