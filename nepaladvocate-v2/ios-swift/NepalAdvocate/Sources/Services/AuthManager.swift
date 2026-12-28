import AuthenticationServices
import Foundation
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

    private let tokenKey = "nepal_advocate_jwt_token"
    private let firebaseTokenKey = "nepal_advocate_firebase_token"
    private let userKey = "nepal_advocate_user_json"
    private var activeWebAuthSession: ASWebAuthenticationSession?

    public override init() {
        super.init()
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
    }

    private func updateStoredUser(_ user: User) {
        self.currentUser = user
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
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

            // If registering as a Lawyer or if we have a Firebase/Google idToken, exchange via POST /api/auth/google
            if role.uppercased() == "LAWYER", let lawyerDetails {
                let authResponse = try await APIService.shared.googleAuth(
                    GoogleAuthRequest(
                        idToken: pollData.idToken,
                        credential: pollData.idToken,
                        email: pollData.user?.email,
                        name: pollData.user?.fullName,
                        role: "LAWYER",
                        picture: pollData.user?.profilePicture,
                        barLicenseNumber: lawyerDetails.barLicenseNumber,
                        specialization: lawyerDetails.specialization,
                        experience: lawyerDetails.experience,
                        hourlyRate: lawyerDetails.hourlyRate,
                        officeLocation: lawyerDetails.officeLocation,
                        bio: lawyerDetails.bio
                    )
                )
                if let data = authResponse.data, let token = data.token, let user = data.user {
                    persistSession(token: token, user: user)
                    return true
                }
                errorMessage = authResponse.message ?? "Failed to complete lawyer Google registration."
                return false
            }

            if let token = pollData.token, let user = pollData.user {
                persistSession(token: token, user: user)
                return true
            }

            if let idToken = pollData.idToken {
                let authResponse = try await APIService.shared.googleAuth(
                    GoogleAuthRequest(idToken: idToken, credential: idToken)
                )
                if let data = authResponse.data, let token = data.token, let user = data.user {
                    persistSession(token: token, user: user)
                    return true
                }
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
