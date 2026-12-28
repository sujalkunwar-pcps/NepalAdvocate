import SwiftUI

public enum AppThemeMode: String, Codable, CaseIterable, Identifiable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

public final class ThemeManager: ObservableObject {
    private let storageKey = "nepal_advocate_theme_mode"

    @Published public var mode: AppThemeMode {
        didSet {
            UserDefaults.standard.set(mode.rawValue, forKey: storageKey)
        }
    }

    public init() {
        if let saved = UserDefaults.standard.string(forKey: storageKey),
           let parsed = AppThemeMode(rawValue: saved) {
            self.mode = parsed
        } else {
            self.mode = .system
        }
    }

    public var colorScheme: ColorScheme? {
        switch mode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

public struct AppColors {
    public let background: Color
    public let cardBackground: Color
    public let cardBorder: Color
    public let primary: Color
    public let primaryDark: Color
    public let accent: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let textMuted: Color
    public let textInverse: Color
    public let success: Color
    public let error: Color
    public let warning: Color
    public let primarySoft: Color
    public let successSoft: Color
    public let warningSoft: Color
    public let errorSoft: Color
    public let divider: Color
    public let inputBackground: Color
    public let surface: Color
    public let gradientStart: Color
    public let gradientEnd: Color
    public let roleBadgeClientBg: Color
    public let roleBadgeClientText: Color
    public let roleBadgeLawyerBg: Color
    public let roleBadgeLawyerText: Color
}

public enum AppTheme {
    public static let light = AppColors(
        background: Color(hex: "F6F8FC"),
        cardBackground: Color(hex: "FFFFFF"),
        cardBorder: Color(hex: "E5EAF2"),
        primary: Color(hex: "1E3A8A"),
        primaryDark: Color(hex: "172554"),
        accent: Color(hex: "2563EB"),
        textPrimary: Color(hex: "0F172A"),
        textSecondary: Color(hex: "475569"),
        textMuted: Color(hex: "94A3B8"),
        textInverse: Color(hex: "FFFFFF"),
        success: Color(hex: "059669"),
        error: Color(hex: "DC2626"),
        warning: Color(hex: "D97706"),
        primarySoft: Color(hex: "1E3A8A").opacity(0.09),
        successSoft: Color(hex: "059669").opacity(0.11),
        warningSoft: Color(hex: "D97706").opacity(0.11),
        errorSoft: Color(hex: "DC2626").opacity(0.11),
        divider: Color(hex: "E2E8F0"),
        inputBackground: Color(hex: "F8FAFC"),
        surface: Color(hex: "FFFFFF"),
        gradientStart: Color(hex: "1E3A8A"),
        gradientEnd: Color(hex: "2563EB"),
        roleBadgeClientBg: Color(hex: "EFF6FF"),
        roleBadgeClientText: Color(hex: "1E3A8A"),
        roleBadgeLawyerBg: Color(hex: "FEF3C7"),
        roleBadgeLawyerText: Color(hex: "B45309")
    )

    public static let dark = AppColors(
        background: Color(hex: "090E1A"),
        cardBackground: Color(hex: "111827"),
        cardBorder: Color(hex: "1F2937"),
        primary: Color(hex: "3B82F6"),
        primaryDark: Color(hex: "1E3A8A"),
        accent: Color(hex: "60A5FA"),
        textPrimary: Color(hex: "F8FAFC"),
        textSecondary: Color(hex: "94A3B8"),
        textMuted: Color(hex: "64748B"),
        textInverse: Color(hex: "FFFFFF"),
        success: Color(hex: "10B981"),
        error: Color(hex: "F87171"),
        warning: Color(hex: "FBBF24"),
        primarySoft: Color(hex: "3B82F6").opacity(0.16),
        successSoft: Color(hex: "10B981").opacity(0.16),
        warningSoft: Color(hex: "FBBF24").opacity(0.16),
        errorSoft: Color(hex: "F87171").opacity(0.16),
        divider: Color(hex: "1F2937"),
        inputBackground: Color(hex: "151E2E"),
        surface: Color(hex: "111827"),
        gradientStart: Color(hex: "1E3A8A"),
        gradientEnd: Color(hex: "3B82F6"),
        roleBadgeClientBg: Color(hex: "1E293B"),
        roleBadgeClientText: Color(hex: "93C5FD"),
        roleBadgeLawyerBg: Color(hex: "451A03"),
        roleBadgeLawyerText: Color(hex: "FBBF24")
    )

    public static func colors(for scheme: ColorScheme) -> AppColors {
        scheme == .dark ? dark : light
    }

    public static let spacingXS: CGFloat = 6
    public static let spacingSM: CGFloat = 10
    public static let spacingMD: CGFloat = 16
    public static let spacingLG: CGFloat = 24
    public static let cornerRadiusCard: CGFloat = 16
    public static let cornerRadiusButton: CGFloat = 12
    public static let cornerRadiusPill: CGFloat = 999
}

public extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
