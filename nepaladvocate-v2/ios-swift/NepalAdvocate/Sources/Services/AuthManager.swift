import Foundation
import SwiftUI

@MainActor
public final class AuthManager: ObservableObject {
    @Published public private(set) var currentUser: User?
    @Published public private(set) var token: String?
    @Published public private(set) var isAuthenticated: Bool = false
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    @Published public var statusMessage: String?
    @Published public var pendingVerificationEmail: String?

    private let tokenKey = "nepal_advocate_jwt_token"
    private let userKey = "nepal_advocate_user_json"

    public init() {
        restoreSession()
    }

    private func restoreSession() {
        let savedToken = UserDefaults.standard.string(forKey: tokenKey)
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

    private func persistSession(token: String, user: User) {
        self.token = token
        self.currentUser = user
        self.isAuthenticated = true
        self.pendingVerificationEmail = nil
        APIService.shared.authToken = token
        UserDefaults.standard.set(token, forKey: tokenKey)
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

    public func register(_ payload: RegisterRequest) async -> Bool {
        clearMessages()
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIService.shared.register(payload)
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
        currentUser = nil
        isAuthenticated = false
        pendingVerificationEmail = nil
        APIService.shared.authToken = nil
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)
        clearMessages()
    }
}
