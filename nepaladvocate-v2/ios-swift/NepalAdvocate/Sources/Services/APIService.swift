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

    public static let productionURL = "https://nepal-advocate.onrender.com/api"
    public static let localSimulatorURL = "http://localhost:3000/api"

    private let baseURLKey = "nepal_advocate_api_base_url"
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    public var baseURL: String {
        didSet {
            UserDefaults.standard.set(baseURL, forKey: baseURLKey)
        }
    }

    public var authToken: String?

    private init() {
        let saved = UserDefaults.standard.string(forKey: baseURLKey)
        self.baseURL = saved ?? APIService.productionURL

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 120
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }

    public func setBaseURL(_ url: String) {
        let trimmed = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            baseURL = trimmed.hasSuffix("/") ? String(trimmed.dropLast()) : trimmed
        }
    }

    public func useLocalSimulator() {
        baseURL = APIService.localSimulatorURL
    }

    public func useProduction() {
        baseURL = APIService.productionURL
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
