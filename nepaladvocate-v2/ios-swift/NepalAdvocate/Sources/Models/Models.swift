import Foundation

// MARK: - Generic API Wrapper

public struct APIResponse<T: Codable>: Codable {
    public let success: Bool
    public let message: String?
    public let data: T?
    public let count: Int?

    public init(success: Bool, message: String? = nil, data: T? = nil, count: Int? = nil) {
        self.success = success
        self.message = message
        self.data = data
        self.count = count
    }
}

public struct EmptyData: Codable {}

// MARK: - User & Lawyer Profile

public struct LawyerProfileInfo: Codable, Identifiable, Hashable {
    public let id: String
    public let userId: String?
    public let name: String?
    public let specialization: String
    public let specializations: [String]
    public let barNumber: String?
    public let barLicenseNumber: String?
    public let rating: Double
    public let experience: Int
    public let hourlyRate: Double
    public let officeLocation: String
    public let isVerified: Bool
    public let image: String?
    public let bio: String?
    public let email: String?
    public let phone: String?

    enum CodingKeys: String, CodingKey {
        case id, userId, name, specialization, barNumber, barLicenseNumber
        case rating, experience, hourlyRate, officeLocation, isVerified
        case image, bio, email, phone
    }

    public init(
        id: String,
        userId: String? = nil,
        name: String? = nil,
        specialization: String,
        specializations: [String]? = nil,
        barNumber: String? = nil,
        barLicenseNumber: String? = nil,
        rating: Double = 5.0,
        experience: Int = 1,
        hourlyRate: Double = 2500,
        officeLocation: String = "Kathmandu, Nepal",
        isVerified: Bool = false,
        image: String? = nil,
        bio: String? = nil,
        email: String? = nil,
        phone: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.specialization = specialization
        self.specializations = specializations ?? [specialization]
        self.barNumber = barNumber
        self.barLicenseNumber = barLicenseNumber
        self.rating = rating
        self.experience = experience
        self.hourlyRate = hourlyRate
        self.officeLocation = officeLocation
        self.isVerified = isVerified
        self.image = image
        self.bio = bio
        self.email = email
        self.phone = phone
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decodeIfPresent(String.self, forKey: .userId)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        barNumber = try container.decodeIfPresent(String.self, forKey: .barNumber)
        barLicenseNumber = try container.decodeIfPresent(String.self, forKey: .barLicenseNumber)
        rating = try container.decodeIfPresent(Double.self, forKey: .rating) ?? 5.0
        experience = try container.decodeIfPresent(Int.self, forKey: .experience) ?? 1
        hourlyRate = try container.decodeIfPresent(Double.self, forKey: .hourlyRate) ?? 2500
        officeLocation = try container.decodeIfPresent(String.self, forKey: .officeLocation) ?? "Kathmandu, Nepal"
        isVerified = try container.decodeIfPresent(Bool.self, forKey: .isVerified) ?? false
        image = try container.decodeIfPresent(String.self, forKey: .image)
        bio = try container.decodeIfPresent(String.self, forKey: .bio)
        email = try container.decodeIfPresent(String.self, forKey: .email)
        phone = try container.decodeIfPresent(String.self, forKey: .phone)

        if let single = try? container.decode(String.self, forKey: .specialization) {
            specialization = single
            specializations = single.isEmpty ? [] : [single]
        } else if let list = try? container.decode([String].self, forKey: .specialization) {
            specializations = list
            specialization = list.joined(separator: ", ")
        } else {
            specialization = "Corporate & Civil Law"
            specializations = ["Corporate & Civil Law"]
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(userId, forKey: .userId)
        try container.encodeIfPresent(name, forKey: .name)
        try container.encode(specialization, forKey: .specialization)
        try container.encodeIfPresent(barNumber, forKey: .barNumber)
        try container.encodeIfPresent(barLicenseNumber, forKey: .barLicenseNumber)
        try container.encode(rating, forKey: .rating)
        try container.encode(experience, forKey: .experience)
        try container.encode(hourlyRate, forKey: .hourlyRate)
        try container.encode(officeLocation, forKey: .officeLocation)
        try container.encode(isVerified, forKey: .isVerified)
        try container.encodeIfPresent(image, forKey: .image)
        try container.encodeIfPresent(bio, forKey: .bio)
        try container.encodeIfPresent(email, forKey: .email)
        try container.encodeIfPresent(phone, forKey: .phone)
    }
}

public struct User: Codable, Identifiable, Hashable {
    public let id: String
    public let email: String
    public let firstName: String
    public let lastName: String
    public let role: String
    public let phone: String?
    public let profilePicture: String?
    public let isActive: Bool?
    public let isEmailVerified: Bool?
    public let createdAt: String?
    public let lawyerProfile: LawyerProfileInfo?

    public var fullName: String {
        let joined = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        return joined.isEmpty ? email : joined
    }

    public var initials: String {
        let f = firstName.first.map(String.init) ?? ""
        let l = lastName.first.map(String.init) ?? ""
        let combined = (f + l).uppercased()
        return combined.isEmpty ? "NA" : combined
    }

    public var isLawyer: Bool {
        role.uppercased() == "LAWYER"
    }

    public var isAdmin: Bool {
        role.uppercased() == "ADMIN"
    }
}

// MARK: - Auth DTOs

public struct AuthData: Codable {
    public let token: String?
    public let user: User?
    public let requiresVerification: Bool?
    public let email: String?
    public let emailSent: Bool?
    public let otpExpiresIn: Int?
}

public struct LoginRequest: Codable {
    public let email: String
    public let password: String

    public init(email: String, password: String) {
        self.email = email
        self.password = password
    }
}

public struct RegisterRequest: Codable {
    public let email: String
    public let password: String
    public let firstName: String
    public let lastName: String
    public let role: String
    public let phone: String?
    public let acceptedTerms: Bool
    public let acceptedPrivacy: Bool
    public let barLicenseNumber: String?
    public let specialization: String?
    public let experience: Int?
    public let hourlyRate: Double?
    public let officeLocation: String?
    public let bio: String?

    public init(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        role: String = "CLIENT",
        phone: String? = nil,
        acceptedTerms: Bool = true,
        acceptedPrivacy: Bool = true,
        barLicenseNumber: String? = nil,
        specialization: String? = nil,
        experience: Int? = nil,
        hourlyRate: Double? = nil,
        officeLocation: String? = nil,
        bio: String? = nil
    ) {
        self.email = email
        self.password = password
        self.firstName = firstName
        self.lastName = lastName
        self.role = role
        self.phone = phone
        self.acceptedTerms = acceptedTerms
        self.acceptedPrivacy = acceptedPrivacy
        self.barLicenseNumber = barLicenseNumber
        self.specialization = specialization
        self.experience = experience
        self.hourlyRate = hourlyRate
        self.officeLocation = officeLocation
        self.bio = bio
    }
}

public struct VerifyOTPRequest: Codable {
    public let email: String
    public let otp: String
    public let purpose: String

    public init(email: String, otp: String, purpose: String = "registration") {
        self.email = email
        self.otp = otp
        self.purpose = purpose
    }
}

public struct ResendOTPRequest: Codable {
    public let email: String
    public let purpose: String

    public init(email: String, purpose: String = "registration") {
        self.email = email
        self.purpose = purpose
    }
}

public struct ForgotPasswordRequest: Codable {
    public let email: String

    public init(email: String) {
        self.email = email
    }
}

public struct ResetPasswordRequest: Codable {
    public let email: String
    public let otp: String
    public let newPassword: String

    public init(email: String, otp: String, newPassword: String) {
        self.email = email
        self.otp = otp
        self.newPassword = newPassword
    }
}

public struct UpdateProfileRequest: Codable {
    public var firstName: String?
    public var lastName: String?
    public var phone: String?
    public var profilePicture: String?
    public var specialization: String?
    public var officeLocation: String?
    public var hourlyRate: Double?
    public var experience: Int?
    public var bio: String?

    public init(
        firstName: String? = nil,
        lastName: String? = nil,
        phone: String? = nil,
        profilePicture: String? = nil,
        specialization: String? = nil,
        officeLocation: String? = nil,
        hourlyRate: Double? = nil,
        experience: Int? = nil,
        bio: String? = nil
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.phone = phone
        self.profilePicture = profilePicture
        self.specialization = specialization
        self.officeLocation = officeLocation
        self.hourlyRate = hourlyRate
        self.experience = experience
        self.bio = bio
    }
}

public struct AvatarUploadData: Codable {
    public let profilePicture: String
    public let user: User
}

// MARK: - Firebase & Google Auth DTOs

public struct GoogleLawyerRegistration: Codable, Hashable {
    public let barLicenseNumber: String
    public let specialization: String
    public let experience: Int?
    public let hourlyRate: Double?
    public let officeLocation: String?
    public let bio: String?

    public init(
        barLicenseNumber: String,
        specialization: String = "Corporate & Civil Law",
        experience: Int? = 1,
        hourlyRate: Double? = 2500,
        officeLocation: String? = "Kathmandu, Nepal",
        bio: String? = nil
    ) {
        self.barLicenseNumber = barLicenseNumber
        self.specialization = specialization
        self.experience = experience
        self.hourlyRate = hourlyRate
        self.officeLocation = officeLocation
        self.bio = bio
    }
}

public struct GoogleAuthRequest: Codable {
    public let idToken: String?
    public let credential: String?
    public let email: String?
    public let name: String?
    public let role: String?
    public let picture: String?
    public let googleId: String?
    public let appleUserId: String?
    public let barLicenseNumber: String?
    public let specialization: String?
    public let experience: Int?
    public let hourlyRate: Double?
    public let officeLocation: String?
    public let bio: String?
    public let profilePicture: String?

    public init(
        idToken: String? = nil,
        credential: String? = nil,
        email: String? = nil,
        name: String? = nil,
        role: String? = nil,
        picture: String? = nil,
        googleId: String? = nil,
        appleUserId: String? = nil,
        barLicenseNumber: String? = nil,
        specialization: String? = nil,
        experience: Int? = nil,
        hourlyRate: Double? = nil,
        officeLocation: String? = nil,
        bio: String? = nil,
        profilePicture: String? = nil
    ) {
        self.idToken = idToken
        self.credential = credential
        self.email = email
        self.name = name
        self.role = role
        self.picture = picture
        self.googleId = googleId
        self.appleUserId = appleUserId
        self.barLicenseNumber = barLicenseNumber
        self.specialization = specialization
        self.experience = experience
        self.hourlyRate = hourlyRate
        self.officeLocation = officeLocation
        self.bio = bio
        self.profilePicture = profilePicture
    }
}

public struct GoogleOAuthInitiateData: Codable {
    public let authUrl: String
    public let state: String
    public let callbackUrl: String
}

public struct GoogleOAuthPollData: Codable {
    public let token: String?
    public let user: User?
    public let idToken: String?
}

public struct GoogleOAuthPollResponse: Codable {
    public let success: Bool
    public let status: String
    public let data: GoogleOAuthPollData?
    public let error: String?
    public let message: String?
}

public struct FirebaseAuthResponse: Codable {
    public let idToken: String
    public let email: String?
    public let refreshToken: String?
    public let expiresIn: String?
    public let localId: String
    public let displayName: String?
    public let fullName: String?
    public let photoUrl: String?
    public let registered: Bool?
}

// MARK: - eSewa Payment DTOs

public struct EsewaInitiateRequest: Codable {
    public let amount: Double
    public let appointmentId: String?

    public init(amount: Double, appointmentId: String? = nil) {
        self.amount = amount
        self.appointmentId = appointmentId
    }
}

public struct EsewaInitiateData: Codable, Hashable {
    public let amount: String
    public let tax_amount: String?
    public let total_amount: String
    public let transaction_uuid: String
    public let product_code: String
    public let product_service_charge: String?
    public let product_delivery_charge: String?
    public let success_url: String
    public let failure_url: String
    public let signed_field_names: String
    public let signature: String
    public let paymentUrl: String
}

public struct EsewaVerifyRequest: Codable {
    public let transactionUuid: String
    public let totalAmount: String?
    public let appointmentId: String?

    public init(transactionUuid: String, totalAmount: String? = nil, appointmentId: String? = nil) {
        self.transactionUuid = transactionUuid
        self.totalAmount = totalAmount
        self.appointmentId = appointmentId
    }
}

public struct EsewaVerifyData: Codable, Hashable {
    public let transactionUuid: String
    public let status: String
    public let verifiedAt: String?
}

// MARK: - Lawyers

public struct LawyerItem: Codable, Identifiable, Hashable {
    public let id: String
    public let userId: String?
    public let name: String
    public let specialization: String
    public let barNumber: String
    public let barLicenseNumber: String?
    public let rating: Double
    public let experience: Int
    public let hourlyRate: Double
    public let officeLocation: String
    public let isVerified: Bool
    public let image: String
    public let bio: String?
    public let phone: String?
    public let email: String?
}

// MARK: - Appointments

public struct AppointmentItem: Codable, Identifiable, Hashable {
    public let id: String
    public let clientId: String
    public let clientName: String
    public let clientEmail: String?
    public let lawyerId: String
    public let lawyerName: String
    public let lawyerEmail: String?
    public let specialization: String
    public let date: String
    public let timeSlot: String
    public let uptoDate: String?
    public let uptoDays: Int?
    public let targetDeadline: String?
    public let status: String
    public let fee: Double
    public let notes: String?
    public let paymentMethod: String
    public let paymentStatus: String
    public let transactionUuid: String?
    public let zoomMeetingUrl: String?
    public let zoomMeetingId: String?
    public let zoomPasscode: String?
    public let scheduledDateTime: String?
    public let completedAt: String?
    public let completionNotes: String?
    public let createdAt: String?
}

public struct BookAppointmentRequest: Codable {
    public let lawyerId: String
    public let date: String?
    public let timeSlot: String?
    public let uptoDate: String?
    public let uptoDays: Int?
    public let notes: String?
    public let paymentMethod: String

    public init(
        lawyerId: String,
        date: String? = nil,
        timeSlot: String? = nil,
        uptoDate: String? = nil,
        uptoDays: Int? = 3,
        notes: String? = nil,
        paymentMethod: String = "ESEWA"
    ) {
        self.lawyerId = lawyerId
        self.date = date
        self.timeSlot = timeSlot
        self.uptoDate = uptoDate
        self.uptoDays = uptoDays
        self.notes = notes
        self.paymentMethod = paymentMethod
    }
}

public struct UpdateAppointmentStatusRequest: Codable {
    public let status: String?
    public let date: String?
    public let timeSlot: String?
    public let notes: String?

    public init(
        status: String? = nil,
        date: String? = nil,
        timeSlot: String? = nil,
        notes: String? = nil
    ) {
        self.status = status
        self.date = date
        self.timeSlot = timeSlot
        self.notes = notes
    }
}

// MARK: - Documents

public struct DocumentItem: Codable, Identifiable, Hashable {
    public let id: String
    public let userId: String
    public let title: String
    public let titleNepali: String?
    public let category: String
    public let fileSize: String
    public let status: String
    public let updatedAt: String
    public let contentSnippet: String?
    public let downloadUrl: String?
    public let folderType: String?
    public let sharedWith: [String]?
    public let isTemplate: Bool?
    public let mimeType: String?
    public let fileName: String?
    public let textContent: String?
}

public struct CreateDocumentRequest: Codable {
    public let title: String
    public let titleNepali: String?
    public let category: String
    public let contentSnippet: String?
    public let folderType: String?
    public let textContent: String?

    public init(
        title: String,
        titleNepali: String? = nil,
        category: String = "Contracts",
        contentSnippet: String? = nil,
        folderType: String? = "MY_VAULT",
        textContent: String? = nil
    ) {
        self.title = title
        self.titleNepali = titleNepali
        self.category = category
        self.contentSnippet = contentSnippet
        self.folderType = folderType
        self.textContent = textContent
    }
}

// MARK: - AI Legal Assistant

public struct AiQueryRequest: Codable {
    public let question: String
    public let language: String
    public let conversationId: String?

    public init(question: String, language: String = "auto", conversationId: String? = nil) {
        self.question = question
        self.language = language
        self.conversationId = conversationId
    }
}

public struct AiQueryResponse: Codable, Hashable {
    public let id: String?
    public let answer: String
    public let citations: [String]
    public let confidenceScore: Double
    public let category: String
    public let modelUsed: String
    public let disclaimer: String
    public let languageMode: String?
    public let legalDomains: [String]?
    public let isMultiDomain: Bool?
    public let retrievalQuality: String?
    public let verificationPassed: Bool?
    public let missingFacts: [String]?
    public let conversationId: String?
}

public struct ChatMessageItem: Identifiable, Hashable {
    public let id: String
    public let isUser: Bool
    public let text: String
    public let citations: [String]
    public let category: String?
    public let legalDomains: [String]
    public let disclaimer: String?
    public let timestamp: Date

    public init(
        id: String = UUID().uuidString,
        isUser: Bool,
        text: String,
        citations: [String] = [],
        category: String? = nil,
        legalDomains: [String] = [],
        disclaimer: String? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.isUser = isUser
        self.text = text
        self.citations = citations
        self.category = category
        self.legalDomains = legalDomains
        self.disclaimer = disclaimer
        self.timestamp = timestamp
    }
}

public typealias AIChatMessageItem = ChatMessageItem

// MARK: - Dashboard

public struct DashboardStats: Codable, Hashable {
    public let totalAppointments: Int
    public let activeCases: Int
    public let savedDocuments: Int
    public let consultationHours: Int
    public let pendingRequests: Int?
    public let totalEarnings: Double?
    public let rating: Double?
}

public struct DashboardData: Codable {
    public let user: User
    public let lawyerDetails: LawyerProfileInfo?
    public let stats: DashboardStats
    public let upcomingAppointments: [AppointmentItem]
    public let recentDocuments: [DocumentItem]
    public let recommendedLawyers: [LawyerItem]?
}

// MARK: - Client-Lawyer Messaging

public struct ChatConversation: Codable, Identifiable, Hashable {
    public let id: String
    public let clientId: String
    public let lawyerId: String
    public let clientName: String
    public let lawyerName: String
    public let appointmentId: String?
    public let lastMessage: String?
    public let lastMessageAt: String?
    public let createdAt: String?
    public let updatedAt: String?
}

public struct ClientChatMessage: Codable, Identifiable, Hashable {
    public let id: String
    public let conversationId: String
    public let senderId: String
    public let senderName: String
    public let senderRole: String
    public let content: String
    public let isRead: Bool?
    public let createdAt: String?
}

// MARK: - Advocate Verification

public struct VerificationRequestInfo: Codable, Identifiable, Hashable {
    public let id: String
    public let status: String
    public let submittedAt: String?
    public let rejectionReason: String?
}

public struct VerificationStatusData: Codable {
    public let isVerified: Bool
    public let verificationRequest: VerificationRequestInfo?
    public let lawyerProfile: LawyerProfileInfo?
    public let emailVerified: Bool?
}

// MARK: - Admin

public struct AdminStats: Codable, Hashable {
    public let totalUsers: Int
    public let totalLawyers: Int
    public let verifiedLawyers: Int
    public let totalAppointments: Int
    public let completedAppointments: Int
    public let confirmedAppointments: Int
    public let pendingAppointments: Int
    public let totalRevenue: Double
    public let totalDocuments: Int
    public let totalTemplates: Int
}

public struct UpdateAdminUserRoleRequest: Codable {
    public let role: String

    public init(role: String) {
        self.role = role
    }
}

public struct ToggleAdminUserStatusRequest: Codable {
    public let isActive: Bool?

    public init(isActive: Bool? = nil) {
        self.isActive = isActive
    }
}

public struct ToggleLawyerVerificationRequest: Codable {
    public let isVerified: Bool?

    public init(isVerified: Bool? = nil) {
        self.isVerified = isVerified
    }
}

public struct CreateAdminTemplateRequest: Codable {
    public let title: String
    public let titleNepali: String?
    public let category: String?
    public let contentSnippet: String?
    public let fileSize: String?
    public let downloadUrl: String?

    public init(
        title: String,
        titleNepali: String? = nil,
        category: String? = "Contracts",
        contentSnippet: String? = nil,
        fileSize: String? = nil,
        downloadUrl: String? = nil
    ) {
        self.title = title
        self.titleNepali = titleNepali
        self.category = category
        self.contentSnippet = contentSnippet
        self.fileSize = fileSize
        self.downloadUrl = downloadUrl
    }
}

public struct VerificationDocumentItem: Codable, Identifiable, Hashable {
    public let id: String
    public let type: String
    public let title: String
    public let filename: String
    public let originalName: String
    public let mimeType: String
    public let size: Int
    public let url: String
    public let storagePath: String?
    public let uploadedAt: String
}

public struct AdminVerificationLawyerUser: Codable, Identifiable, Hashable {
    public let id: String
    public let email: String
    public let firstName: String
    public let lastName: String
    public let phone: String?
    public let profilePicture: String?
    public let isEmailVerified: Bool?
    public let isActive: Bool?
    public let createdAt: String?

    public var fullName: String {
        let joined = "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        return joined.isEmpty ? email : joined
    }
}

public struct AdminVerificationRequestItem: Codable, Identifiable, Hashable {
    public let id: String
    public let lawyerId: String
    public let lawyerName: String?
    public let lawyerEmail: String?
    public let status: String
    public let submittedAt: String
    public let reviewedAt: String?
    public let reviewedBy: String?
    public let rejectionReason: String?
    public let notes: String?
    public let documents: [VerificationDocumentItem]
    public let lawyer: AdminVerificationLawyerUser?
    public let lawyerProfile: LawyerProfileInfo?

    enum CodingKeys: String, CodingKey {
        case id, lawyerId, lawyerName, lawyerEmail, status, submittedAt
        case reviewedAt, reviewedBy, rejectionReason, notes, documents
        case lawyer, lawyerProfile
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        lawyerId = try container.decode(String.self, forKey: .lawyerId)
        lawyerName = try container.decodeIfPresent(String.self, forKey: .lawyerName)
        lawyerEmail = try container.decodeIfPresent(String.self, forKey: .lawyerEmail)
        status = try container.decode(String.self, forKey: .status)
        submittedAt = try container.decode(String.self, forKey: .submittedAt)
        reviewedAt = try container.decodeIfPresent(String.self, forKey: .reviewedAt)
        reviewedBy = try container.decodeIfPresent(String.self, forKey: .reviewedBy)
        rejectionReason = try container.decodeIfPresent(String.self, forKey: .rejectionReason)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        documents = try container.decodeIfPresent([VerificationDocumentItem].self, forKey: .documents) ?? []
        lawyer = try container.decodeIfPresent(AdminVerificationLawyerUser.self, forKey: .lawyer)
        lawyerProfile = try container.decodeIfPresent(LawyerProfileInfo.self, forKey: .lawyerProfile)
    }
}

public struct AdminVerificationRequestsData: Codable {
    public let requests: [AdminVerificationRequestItem]
    public let total: Int
}

public struct ApproveVerificationRequest: Codable {
    public let hourlyRate: Double?

    public init(hourlyRate: Double? = nil) {
        self.hourlyRate = hourlyRate
    }
}

public struct RejectVerificationRequest: Codable {
    public let rejectionReason: String?

    public init(rejectionReason: String? = nil) {
        self.rejectionReason = rejectionReason
    }
}

public struct AdminVerificationActionData: Codable, Hashable {
    public let requestId: String
    public let status: String
    public let lawyerId: String
    public let rejectionReason: String?
    public let reviewedAt: Double
    public let reviewedBy: String
}
