import Foundation

public enum APIError: LocalizedError {
    case invalidURL
    case unauthorized
    case serverError(statusCode: Int, message: String)
    case decodingError(Error)
    case networkError(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL configuration."
        case .unauthorized:
            return "Your session has expired. Please sign in again."
        case .serverError(_, let message):
            return message
        case .decodingError(let error):
            return "Failed to parse server response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

public final class APIService: @unchecked Sendable {
    public static let shared = APIService()

    public static let productionURL = "https://nepaladvocate.onrender.com/api"
    public static let firebaseAPIKey = "AIzaSyBxNcvk5ehXNtlbGKQLCRDTyQUic_Ielpo"
    private static let firebaseIdentityBaseURL = "https://identitytoolkit.googleapis.com/v1"

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    public let baseURL: String = APIService.productionURL

    public var authToken: String?

    private init() {
        UserDefaults.standard.removeObject(forKey: "nepal_advocate_api_base_url")
        UserDefaults.standard.removeObject(forKey: "nepal_advocate_api_base_url_v2")

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 65
        config.timeoutIntervalForResource = 120
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()

        Task { await self.warmUpServer() }
    }

    public func warmUpServer() async {
        guard let url = URL(string: "\(baseURL)/health") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.timeoutInterval = 65
        _ = try? await session.data(for: req)
    }

    // MARK: - Core Request Runner

    public func request<T: Codable>(
        path: String,
        method: String = "GET",
        body: Encodable? = nil,
        requiresAuth: Bool = true
    ) async throws -> APIResponse<T> {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        if requiresAuth, let token = authToken, !token.isEmpty {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            urlRequest.httpBody = try encoder.encode(AnyEncodable(body))
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch is CancellationError {
            throw CancellationError()
        } catch let urlError as URLError where urlError.code == .cancelled {
            throw CancellationError()
        } catch let urlError as URLError where urlError.code == .networkConnectionLost {
            do {
                (data, response) = try await session.data(for: urlRequest)
            } catch is CancellationError {
                throw CancellationError()
            } catch let retryUrlError as URLError where retryUrlError.code == .cancelled {
                throw CancellationError()
            } catch {
                throw APIError.networkError(error)
            }
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(statusCode: 0, message: "Invalid server response.")
        }

        if httpResponse.statusCode == 401 && requiresAuth {
            throw APIError.unauthorized
        }

        do {
            let decoded = try decoder.decode(APIResponse<T>.self, from: data)
            if (200...299).contains(httpResponse.statusCode) && decoded.success {
                return decoded
            }
            throw APIError.serverError(
                statusCode: httpResponse.statusCode,
                message: decoded.message ?? "Request failed with status \(httpResponse.statusCode)."
            )
        } catch let apiError as APIError {
            throw apiError
        } catch {
            if !(200...299).contains(httpResponse.statusCode) {
                let fallback = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
                throw APIError.serverError(statusCode: httpResponse.statusCode, message: fallback)
            }
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Auth Endpoints

    public func login(email: String, password: String) async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/login",
            method: "POST",
            body: LoginRequest(email: email, password: password),
            requiresAuth: false
        )
    }

    public func register(_ payload: RegisterRequest) async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/register",
            method: "POST",
            body: payload,
            requiresAuth: false
        )
    }

    public func verifyOTP(email: String, otp: String, purpose: String = "registration") async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/verify-otp",
            method: "POST",
            body: VerifyOTPRequest(email: email, otp: otp, purpose: purpose),
            requiresAuth: false
        )
    }

    public func resendOTP(email: String, purpose: String = "registration") async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/resend-otp",
            method: "POST",
            body: ResendOTPRequest(email: email, purpose: purpose),
            requiresAuth: false
        )
    }

    public func forgotPassword(email: String) async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/forgot-password",
            method: "POST",
            body: ForgotPasswordRequest(email: email),
            requiresAuth: false
        )
    }

    public func resetPassword(email: String, otp: String, newPassword: String) async throws -> APIResponse<EmptyData> {
        try await request(
            path: "/auth/reset-password",
            method: "POST",
            body: ResetPasswordRequest(email: email, otp: otp, newPassword: newPassword),
            requiresAuth: false
        )
    }

    public func getMe() async throws -> APIResponse<AuthData> {
        try await request(path: "/auth/me", method: "GET")
    }

    public func updateProfile(_ payload: UpdateProfileRequest) async throws -> APIResponse<AuthData> {
        try await request(path: "/auth/profile", method: "PATCH", body: payload)
    }

    public func uploadAvatar(
        imageData: Data,
        filename: String = "avatar.jpg",
        mimeType: String = "image/jpeg"
    ) async throws -> APIResponse<AvatarUploadData> {
        try await uploadMultipart(
            path: "/auth/profile/avatar",
            fieldName: "avatar",
            fileData: imageData,
            filename: filename,
            mimeType: mimeType,
            fields: [:]
        )
    }

    // MARK: - Google & Firebase Auth Endpoints

    public func googleAuth(_ payload: GoogleAuthRequest) async throws -> APIResponse<AuthData> {
        try await request(
            path: "/auth/google",
            method: "POST",
            body: payload,
            requiresAuth: false
        )
    }

    public func initiateGoogleOAuth() async throws -> APIResponse<GoogleOAuthInitiateData> {
        try await request(
            path: "/auth/google/initiate?platform=ios",
            method: "GET",
            requiresAuth: false
        )
    }

    public func pollGoogleOAuthSession(state: String) async throws -> GoogleOAuthPollResponse {
        let encodedState = state.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? state
        guard let url = URL(string: "\(baseURL)/auth/google/poll/\(encodedState)") else {
            throw APIError.invalidURL
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(statusCode: 0, message: "Invalid server response.")
        }

        do {
            return try decoder.decode(GoogleOAuthPollResponse.self, from: data)
        } catch {
            if !(200...299).contains(httpResponse.statusCode) {
                let fallback = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
                throw APIError.serverError(statusCode: httpResponse.statusCode, message: fallback)
            }
            throw APIError.decodingError(error)
        }
    }

    public func completeGoogleOAuthSession(
        state: String,
        idToken: String? = nil,
        accessToken: String? = nil
    ) async throws -> APIResponse<AuthData> {
        struct CompleteBody: Codable {
            let state: String
            let idToken: String?
            let accessToken: String?
        }
        return try await request(
            path: "/auth/google/complete-session",
            method: "POST",
            body: CompleteBody(state: state, idToken: idToken, accessToken: accessToken),
            requiresAuth: false
        )
    }

    // MARK: - Firebase Auth REST API

    public func firebaseSignInWithPassword(email: String, password: String) async throws -> FirebaseAuthResponse {
        try await firebaseRequest(
            endpoint: "accounts:signInWithPassword",
            body: [
                "email": email,
                "password": password,
                "returnSecureToken": true
            ]
        )
    }

    public func firebaseSignInWithIdp(
        providerId: String,
        idToken: String? = nil,
        accessToken: String? = nil
    ) async throws -> FirebaseAuthResponse {
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "+&=")

        var params: [String] = ["providerId=\(providerId.addingPercentEncoding(withAllowedCharacters: allowed) ?? providerId)"]
        if let idToken, !idToken.isEmpty {
            let encoded = idToken.addingPercentEncoding(withAllowedCharacters: allowed) ?? idToken
            params.append("id_token=\(encoded)")
        }
        if let accessToken, !accessToken.isEmpty {
            let encoded = accessToken.addingPercentEncoding(withAllowedCharacters: allowed) ?? accessToken
            params.append("access_token=\(encoded)")
        }

        return try await firebaseRequest(
            endpoint: "accounts:signInWithIdp",
            body: [
                "postBody": params.joined(separator: "&"),
                "requestUri": "https://lawyer-cfee5.firebaseapp.com/__/auth/handler",
                "returnIdpCredential": true,
                "returnSecureToken": true
            ]
        )
    }

    public func firebaseSignUp(email: String, password: String, displayName: String? = nil) async throws -> FirebaseAuthResponse {
        let authResponse = try await firebaseRequest(
            endpoint: "accounts:signUp",
            body: [
                "email": email,
                "password": password,
                "returnSecureToken": true
            ]
        )
        if let displayName, !displayName.trimmingCharacters(in: .whitespaces).isEmpty {
            _ = try? await firebaseRequest(
                endpoint: "accounts:update",
                body: [
                    "idToken": authResponse.idToken,
                    "displayName": displayName,
                    "returnSecureToken": true
                ]
            )
        }
        return authResponse
    }

    public func firebaseSendPasswordReset(email: String) async throws {
        struct OobBody: Codable {
            let requestType: String
            let email: String
        }
        guard let url = URL(string: "\(APIService.firebaseIdentityBaseURL)/accounts:sendOobCode?key=\(APIService.firebaseAPIKey)") else {
            throw APIError.invalidURL
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try encoder.encode(OobBody(requestType: "PASSWORD_RESET", email: email))

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }

        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            throw APIError.serverError(
                statusCode: httpResponse.statusCode,
                message: parseFirebaseErrorMessage(from: data) ?? "Firebase password reset failed."
            )
        }
    }

    private func firebaseRequest(endpoint: String, body: [String: Any]) async throws -> FirebaseAuthResponse {
        guard let url = URL(string: "\(APIService.firebaseIdentityBaseURL)/\(endpoint)?key=\(APIService.firebaseAPIKey)") else {
            throw APIError.invalidURL
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(statusCode: 0, message: "Invalid Firebase response.")
        }

        if !(200...299).contains(httpResponse.statusCode) {
            let msg = parseFirebaseErrorMessage(from: data) ?? "Firebase authentication failed."
            throw APIError.serverError(statusCode: httpResponse.statusCode, message: msg)
        }

        do {
            return try decoder.decode(FirebaseAuthResponse.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    private func parseFirebaseErrorMessage(from data: Data) -> String? {
        struct FirebaseErrorResponse: Codable {
            struct InnerError: Codable {
                let message: String?
            }
            let error: InnerError?
        }
        guard let raw = try? decoder.decode(FirebaseErrorResponse.self, from: data),
              let code = raw.error?.message else {
            return nil
        }
        switch code {
        case "EMAIL_NOT_FOUND":
            return "No Firebase account found with this email."
        case "INVALID_PASSWORD", "INVALID_LOGIN_CREDENTIALS":
            return "Invalid email or password."
        case "USER_DISABLED":
            return "This account has been disabled."
        case "EMAIL_EXISTS":
            return "An account with this email already exists in Firebase."
        case "WEAK_PASSWORD : Password should be at least 6 characters":
            return "Password should be at least 6 characters."
        case "TOO_MANY_ATTEMPTS_TRY_LATER":
            return "Too many attempts. Please try again later."
        default:
            return code
        }
    }

    // MARK: - Multipart Upload Helper

    private func uploadMultipart<T: Codable>(
        path: String,
        fieldName: String,
        fileData: Data,
        filename: String,
        mimeType: String,
        fields: [String: String]
    ) async throws -> APIResponse<T> {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }

        let boundary = "Boundary-\(UUID().uuidString)"
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token = authToken, !token.isEmpty {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var bodyData = Data()
        for (key, value) in fields {
            bodyData.append(Data("--\(boundary)\r\n".utf8))
            bodyData.append(Data("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".utf8))
            bodyData.append(Data("\(value)\r\n".utf8))
        }

        bodyData.append(Data("--\(boundary)\r\n".utf8))
        bodyData.append(Data("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(filename)\"\r\n".utf8))
        bodyData.append(Data("Content-Type: \(mimeType)\r\n\r\n".utf8))
        bodyData.append(fileData)
        bodyData.append(Data("\r\n".utf8))
        bodyData.append(Data("--\(boundary)--\r\n".utf8))

        urlRequest.httpBody = bodyData

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.serverError(statusCode: 0, message: "Invalid server response.")
        }

        if httpResponse.statusCode == 401 {
            throw APIError.unauthorized
        }

        do {
            let decoded = try decoder.decode(APIResponse<T>.self, from: data)
            if (200...299).contains(httpResponse.statusCode) && decoded.success {
                return decoded
            }
            throw APIError.serverError(
                statusCode: httpResponse.statusCode,
                message: decoded.message ?? "Upload failed with status \(httpResponse.statusCode)."
            )
        } catch let apiError as APIError {
            throw apiError
        } catch {
            if !(200...299).contains(httpResponse.statusCode) {
                let fallback = String(data: data, encoding: .utf8) ?? "HTTP \(httpResponse.statusCode)"
                throw APIError.serverError(statusCode: httpResponse.statusCode, message: fallback)
            }
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Dashboard

    public func getDashboard() async throws -> APIResponse<DashboardData> {
        try await request(path: "/profile/dashboard", method: "GET")
    }

    // MARK: - Lawyers

    public func getLawyers(
        search: String? = nil,
        specialization: String? = nil,
        location: String? = nil,
        verifiedOnly: Bool = false
    ) async throws -> APIResponse<[LawyerItem]> {
        var components = URLComponents()
        var items: [URLQueryItem] = []
        if let search, !search.trimmingCharacters(in: .whitespaces).isEmpty {
            items.append(URLQueryItem(name: "search", value: search))
        }
        if let specialization, !specialization.isEmpty, specialization != "All" {
            items.append(URLQueryItem(name: "specialization", value: specialization))
        }
        if let location, !location.isEmpty {
            items.append(URLQueryItem(name: "location", value: location))
        }
        if verifiedOnly {
            items.append(URLQueryItem(name: "verified", value: "true"))
        }
        components.queryItems = items.isEmpty ? nil : items
        let query = components.percentEncodedQuery.map { "?\($0)" } ?? ""
        return try await request(path: "/lawyers\(query)", method: "GET", requiresAuth: false)
    }

    public func getLawyerById(id: String) async throws -> APIResponse<LawyerItem> {
        try await request(path: "/lawyers/\(id)", method: "GET", requiresAuth: false)
    }

    // MARK: - Appointments

    public func getMyAppointments() async throws -> APIResponse<[AppointmentItem]> {
        try await request(path: "/appointments/my", method: "GET")
    }

    public func createAppointment(_ payload: BookAppointmentRequest) async throws -> APIResponse<AppointmentItem> {
        try await request(path: "/appointments", method: "POST", body: payload)
    }

    public func updateAppointmentStatus(
        id: String,
        status: String? = nil,
        date: String? = nil,
        timeSlot: String? = nil,
        notes: String? = nil
    ) async throws -> APIResponse<AppointmentItem> {
        try await request(
            path: "/appointments/\(id)/status",
            method: "PATCH",
            body: UpdateAppointmentStatusRequest(status: status, date: date, timeSlot: timeSlot, notes: notes)
        )
    }

    // MARK: - Documents

    public func getMyDocuments(folder: String? = nil) async throws -> APIResponse<[DocumentItem]> {
        let query = folder.map { "?folder=\($0)" } ?? ""
        return try await request(path: "/documents\(query)", method: "GET")
    }

    public func getTemplates() async throws -> APIResponse<[DocumentItem]> {
        try await request(path: "/documents/templates", method: "GET")
    }

    public func createDocument(_ payload: CreateDocumentRequest) async throws -> APIResponse<DocumentItem> {
        try await request(path: "/documents", method: "POST", body: payload)
    }

    public func uploadDocument(
        fileData: Data,
        filename: String,
        mimeType: String,
        title: String? = nil,
        category: String = "Contracts",
        contentSnippet: String? = nil,
        folderType: String = "MY_VAULT"
    ) async throws -> APIResponse<DocumentItem> {
        var fields: [String: String] = [
            "category": category,
            "folderType": folderType
        ]
        if let title, !title.trimmingCharacters(in: .whitespaces).isEmpty {
            fields["title"] = title.trimmingCharacters(in: .whitespaces)
        }
        if let contentSnippet, !contentSnippet.isEmpty {
            fields["contentSnippet"] = contentSnippet
        }
        return try await uploadMultipart(
            path: "/documents/upload",
            fieldName: "file",
            fileData: fileData,
            filename: filename,
            mimeType: mimeType,
            fields: fields
        )
    }

    // MARK: - eSewa Payments

    public func initiateEsewaPayment(amount: Double, appointmentId: String? = nil) async throws -> APIResponse<EsewaInitiateData> {
        try await request(
            path: "/payments/esewa/initiate",
            method: "POST",
            body: EsewaInitiateRequest(amount: amount, appointmentId: appointmentId),
            requiresAuth: true
        )
    }

    public func esewaPayPageURL(transactionUuid: String) -> URL? {
        let encoded = transactionUuid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? transactionUuid
        return URL(string: "\(baseURL)/payments/esewa/pay/\(encoded)")
    }

    public func verifyEsewaPayment(
        transactionUuid: String,
        totalAmount: String? = nil,
        appointmentId: String? = nil
    ) async throws -> APIResponse<EsewaVerifyData> {
        try await request(
            path: "/payments/esewa/verify",
            method: "POST",
            body: EsewaVerifyRequest(transactionUuid: transactionUuid, totalAmount: totalAmount, appointmentId: appointmentId),
            requiresAuth: true
        )
    }

    public func checkEsewaStatus(transactionUuid: String, amount: String? = nil) async throws -> APIResponse<EsewaVerifyData> {
        let encoded = transactionUuid.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? transactionUuid
        let query = amount.map { "?amount=\($0)" } ?? ""
        return try await request(
            path: "/payments/esewa/status/\(encoded)\(query)",
            method: "GET",
            requiresAuth: true
        )
    }

    // MARK: - Legal AI

    public func askLegalAi(
        question: String,
        language: String = "auto",
        conversationId: String? = nil
    ) async throws -> APIResponse<AiQueryResponse> {
        try await request(
            path: "/ai/query",
            method: "POST",
            body: AiQueryRequest(question: question, language: language, conversationId: conversationId),
            requiresAuth: true
        )
    }

    public func resetLegalAiSession(conversationId: String? = nil) async throws -> APIResponse<EmptyData> {
        struct ResetBody: Codable { let conversationId: String? }
        return try await request(
            path: "/ai/reset",
            method: "POST",
            body: ResetBody(conversationId: conversationId),
            requiresAuth: true
        )
    }

    // MARK: - Client-Lawyer Messaging

    public func getConversations() async throws -> APIResponse<[ChatConversation]> {
        try await request(path: "/chat", method: "GET")
    }

    public func createConversation(
        lawyerId: String? = nil,
        clientId: String? = nil,
        appointmentId: String? = nil
    ) async throws -> APIResponse<ChatConversation> {
        struct CreateConversationBody: Codable {
            let lawyerId: String?
            let clientId: String?
            let appointmentId: String?
        }
        return try await request(
            path: "/chat",
            method: "POST",
            body: CreateConversationBody(lawyerId: lawyerId, clientId: clientId, appointmentId: appointmentId)
        )
    }

    public func getChatMessages(conversationId: String) async throws -> APIResponse<[ClientChatMessage]> {
        let encodedId = conversationId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? conversationId
        return try await request(path: "/chat/\(encodedId)/messages", method: "GET")
    }

    public func sendChatMessage(conversationId: String, content: String) async throws -> APIResponse<ClientChatMessage> {
        struct SendBody: Codable { let content: String }
        let encodedId = conversationId.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? conversationId
        return try await request(
            path: "/chat/\(encodedId)/messages",
            method: "POST",
            body: SendBody(content: content)
        )
    }

    // MARK: - Advocate Verification

    public func getVerificationStatus() async throws -> APIResponse<VerificationStatusData> {
        try await request(path: "/verification/status", method: "GET")
    }

    public func submitVerificationRequest() async throws -> APIResponse<VerificationRequestInfo> {
        try await request(path: "/verification/request", method: "POST")
    }

    public func uploadVerificationDocument(
        fileData: Data,
        filename: String,
        mimeType: String
    ) async throws -> APIResponse<EmptyData> {
        try await uploadMultipart(
            path: "/verification/documents",
            fieldName: "document",
            fileData: fileData,
            filename: filename,
            mimeType: mimeType,
            fields: [:]
        )
    }

    // MARK: - Admin

    public func getAdminStats() async throws -> APIResponse<AdminStats> {
        try await request(path: "/admin/stats", method: "GET")
    }

    public func getAdminUsers() async throws -> APIResponse<[User]> {
        try await request(path: "/admin/users", method: "GET")
    }

    public func updateAdminUserRole(id: String, role: String) async throws -> APIResponse<User> {
        let encodedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return try await request(
            path: "/admin/users/\(encodedId)/role",
            method: "PATCH",
            body: UpdateAdminUserRoleRequest(role: role)
        )
    }

    public func toggleAdminUserStatus(id: String, isActive: Bool? = nil) async throws -> APIResponse<User> {
        let encodedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return try await request(
            path: "/admin/users/\(encodedId)/status",
            method: "PATCH",
            body: ToggleAdminUserStatusRequest(isActive: isActive)
        )
    }

    public func getAdminLawyers() async throws -> APIResponse<[LawyerItem]> {
        try await request(path: "/admin/lawyers", method: "GET")
    }

    public func toggleAdminLawyerVerification(id: String, isVerified: Bool? = nil) async throws -> APIResponse<LawyerItem> {
        let encodedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return try await request(
            path: "/admin/lawyers/\(encodedId)/verify",
            method: "PATCH",
            body: ToggleLawyerVerificationRequest(isVerified: isVerified)
        )
    }

    public func getAdminAppointments() async throws -> APIResponse<[AppointmentItem]> {
        try await request(path: "/admin/appointments", method: "GET")
    }

    public func createAdminTemplate(_ payload: CreateAdminTemplateRequest) async throws -> APIResponse<DocumentItem> {
        try await request(
            path: "/admin/templates",
            method: "POST",
            body: payload
        )
    }

    public func getAdminVerificationRequests(status: String? = nil) async throws -> APIResponse<AdminVerificationRequestsData> {
        var query = ""
        if let status, !status.isEmpty,
           let encoded = status.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            query = "?status=\(encoded)"
        }
        return try await request(path: "/admin/verification/requests\(query)", method: "GET")
    }

    public func approveVerificationRequest(id: String, hourlyRate: Double? = nil) async throws -> APIResponse<AdminVerificationActionData> {
        let encodedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return try await request(
            path: "/admin/verification/requests/\(encodedId)/approve",
            method: "PATCH",
            body: ApproveVerificationRequest(hourlyRate: hourlyRate)
        )
    }

    public func rejectVerificationRequest(id: String, rejectionReason: String? = nil) async throws -> APIResponse<AdminVerificationActionData> {
        let encodedId = id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id
        return try await request(
            path: "/admin/verification/requests/\(encodedId)/reject",
            method: "PATCH",
            body: RejectVerificationRequest(rejectionReason: rejectionReason)
        )
    }
}

private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void

    init(_ wrapped: Encodable) {
        self.encodeClosure = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try encodeClosure(encoder)
    }
}
