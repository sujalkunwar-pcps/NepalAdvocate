import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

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

    public var iconName: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.stars.fill"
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
    public let gold: Color
    public let primarySoft: Color
    public let successSoft: Color
    public let warningSoft: Color
    public let errorSoft: Color
    public let goldSoft: Color
    public let divider: Color
    public let inputBackground: Color
    public let surface: Color
    public let elevatedSurface: Color
    public let cardShadow: Color
    public let gradientStart: Color
    public let gradientEnd: Color
    public let roleBadgeClientBg: Color
    public let roleBadgeClientText: Color
    public let roleBadgeLawyerBg: Color
    public let roleBadgeLawyerText: Color
}

public enum AppTheme {
    public static let light = AppColors(
        background: Color(hex: "F5F7FB"),
        cardBackground: Color(hex: "FFFFFF"),
        cardBorder: Color(hex: "E3E8F2"),
        primary: Color(hex: "132B63"),
        primaryDark: Color(hex: "0B1B42"),
        accent: Color(hex: "2563EB"),
        textPrimary: Color(hex: "0B1324"),
        textSecondary: Color(hex: "4B5874"),
        textMuted: Color(hex: "8B95A9"),
        textInverse: Color(hex: "FFFFFF"),
        success: Color(hex: "059669"),
        error: Color(hex: "DC2626"),
        warning: Color(hex: "D97706"),
        gold: Color(hex: "C88A1E"),
        primarySoft: Color(hex: "132B63").opacity(0.08),
        successSoft: Color(hex: "059669").opacity(0.11),
        warningSoft: Color(hex: "D97706").opacity(0.11),
        errorSoft: Color(hex: "DC2626").opacity(0.11),
        goldSoft: Color(hex: "C88A1E").opacity(0.12),
        divider: Color(hex: "E2E8F0"),
        inputBackground: Color(hex: "F8FAFC"),
        surface: Color(hex: "FFFFFF"),
        elevatedSurface: Color(hex: "F8FAFE"),
        cardShadow: Color(hex: "0B1324").opacity(0.05),
        gradientStart: Color(hex: "0F2454"),
        gradientEnd: Color(hex: "2563EB"),
        roleBadgeClientBg: Color(hex: "EFF6FF"),
        roleBadgeClientText: Color(hex: "132B63"),
        roleBadgeLawyerBg: Color(hex: "FEF3C7"),
        roleBadgeLawyerText: Color(hex: "92400E")
    )

    public static let dark = AppColors(
        background: Color(hex: "070B14"),
        cardBackground: Color(hex: "101726"),
        cardBorder: Color(hex: "1D273B"),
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
        gold: Color(hex: "F59E0B"),
        primarySoft: Color(hex: "3B82F6").opacity(0.16),
        successSoft: Color(hex: "10B981").opacity(0.16),
        warningSoft: Color(hex: "FBBF24").opacity(0.16),
        errorSoft: Color(hex: "F87171").opacity(0.16),
        goldSoft: Color(hex: "F59E0B").opacity(0.16),
        divider: Color(hex: "1E293B"),
        inputBackground: Color(hex: "141D2E"),
        surface: Color(hex: "0E1422"),
        elevatedSurface: Color(hex: "162033"),
        cardShadow: Color.black.opacity(0.32),
        gradientStart: Color(hex: "132B63"),
        gradientEnd: Color(hex: "2563EB"),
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
    public static let spacingXL: CGFloat = 32
    public static let cornerRadiusCard: CGFloat = 18
    public static let cornerRadiusButton: CGFloat = 14
    public static let cornerRadiusPill: CGFloat = 999
    public static let cornerRadiusXL: CGFloat = 24
}

// MARK: - Typography

public enum AppTypography {
    public static let display = Font.system(size: 28, weight: .bold, design: .rounded)
    public static let title = Font.system(size: 22, weight: .bold, design: .rounded)
    public static let sectionTitle = Font.system(size: 18, weight: .bold, design: .rounded)
    public static let headline = Font.system(size: 16, weight: .semibold, design: .rounded)
    public static let subheadline = Font.system(size: 14, weight: .medium)
    public static let body = Font.system(size: 15, weight: .regular)
    public static let caption = Font.system(size: 12, weight: .medium)
    public static let micro = Font.system(size: 11, weight: .bold)
}

// MARK: - Reusable Button Styles & Modifiers

public struct ScalePressButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

public struct ElevatedCardModifier: ViewModifier {
    let colors: AppColors
    let padding: CGFloat
    let cornerRadius: CGFloat

    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(colors.cardBorder, lineWidth: 1)
            )
            .shadow(color: colors.cardShadow, radius: 10, x: 0, y: 4)
    }
}

public extension View {
    func elevatedCard(
        colors: AppColors,
        padding: CGFloat = 16,
        cornerRadius: CGFloat = AppTheme.cornerRadiusCard
    ) -> some View {
        modifier(ElevatedCardModifier(colors: colors, padding: padding, cornerRadius: cornerRadius))
    }
}

// MARK: - Shared UI Components

public struct AvatarBadgeView: View {
    @Environment(\.colorScheme) private var colorScheme

    public let imageURL: String?
    public let initials: String
    public let size: CGFloat
    public let isVerified: Bool

    public init(
        imageURL: String?,
        initials: String,
        size: CGFloat = 48,
        isVerified: Bool = false
    ) {
        self.imageURL = imageURL
        self.initials = initials
        self.size = size
        self.isVerified = isVerified
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)

        ZStack(alignment: .bottomTrailing) {
            avatarContent(colors: colors)
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(colors.cardBorder, lineWidth: 1.5)
                )

            if isVerified {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: max(12, size * 0.3)))
                    .foregroundColor(colors.success)
                    .background(
                        Circle()
                            .fill(colors.cardBackground)
                            .padding(-1.5)
                    )
                    .offset(x: 2, y: 2)
            }
        }
    }

    @ViewBuilder
    private func avatarContent(colors: AppColors) -> some View {
        if let raw = imageURL?.trimmingCharacters(in: .whitespacesAndNewlines),
           !raw.isEmpty {
            #if canImport(UIKit)
            if raw.hasPrefix("data:image"),
               let commaIdx = raw.firstIndex(of: ","),
               let data = Data(base64Encoded: String(raw[raw.index(after: commaIdx)...])),
               let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else if let url = URL(string: raw), raw.hasPrefix("http") {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        initialsFallback(colors: colors)
                    }
                }
            } else {
                initialsFallback(colors: colors)
            }
            #else
            initialsFallback(colors: colors)
            #endif
        } else {
            initialsFallback(colors: colors)
        }
    }

    private func initialsFallback(colors: AppColors) -> some View {
        ZStack {
            LinearGradient(
                colors: [colors.gradientStart, colors.gradientEnd],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Text(initials.isEmpty ? "NA" : initials)
                .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                .foregroundColor(colors.textInverse)
        }
    }
}

public struct StatusPillBadge: View {
    public let title: String
    public let icon: String?
    public let foreground: Color
    public let background: Color

    public init(
        title: String,
        icon: String? = nil,
        foreground: Color,
        background: Color
    ) {
        self.title = title
        self.icon = icon
        self.foreground = foreground
        self.background = background
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
            }
            Text(title)
                .font(AppTypography.micro)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(background)
        .foregroundColor(foreground)
        .clipShape(Capsule())
    }
}

public struct SectionHeaderView: View {
    @Environment(\.colorScheme) private var colorScheme
    public let title: String
    public let actionTitle: String?
    public let action: (() -> Void)?

    public init(
        title: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        let colors = AppTheme.colors(for: colorScheme)
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(AppTypography.sectionTitle)
                .foregroundColor(colors.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(action: action) {
                    HStack(spacing: 3) {
                        Text(actionTitle)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(colors.accent)
                }
            }
        }
    }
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
