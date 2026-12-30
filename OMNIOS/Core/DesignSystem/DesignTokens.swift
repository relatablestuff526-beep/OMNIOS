import SwiftUI
import UIKit

// MARK: - Interface Appearance & Density

public enum OMNIOSAppearance: String, CaseIterable, Identifiable, Codable {
    case system
    case dark
    case light

    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .system: "System"
        case .dark: "Graphite Dark"
        case .light: "Frost Light"
        }
    }

    public var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .dark: .dark
        case .light: .light
        }
    }
}

public enum OMNIOSDensity: String, CaseIterable, Identifiable, Codable {
    case compact
    case balanced
    case spacious

    public var id: String { rawValue }
    public var title: String { rawValue.capitalized }

    public var cardPadding: CGFloat {
        switch self {
        case .compact: 12
        case .balanced: 16
        case .spacious: 20
        }
    }

    public var gridSpacing: CGFloat {
        switch self {
        case .compact: 10
        case .balanced: 14
        case .spacious: 18
        }
    }

    public var rowMinHeight: CGFloat {
        switch self {
        case .compact: 44
        case .balanced: 52
        case .spacious: 60
        }
    }
}

// MARK: - Adaptive Color Tokens

public enum OMNIOSColors {
    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
    }

    private static func hex(_ value: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((value >> 16) & 0xFF) / 255.0
        let g = CGFloat((value >> 8) & 0xFF) / 255.0
        let b = CGFloat(value & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }

    public static func fromHex(_ value: UInt32, alpha: Double = 1.0) -> Color {
        Color(uiColor: hex(value, alpha: CGFloat(alpha)))
    }

    // Layered Graphite / Frost Backgrounds
    public static let canvas = dynamic(light: hex(0xF1F5F8), dark: hex(0x090C10))
    public static let canvasSecondary = dynamic(light: hex(0xE8EEF2), dark: hex(0x0E1318))
    public static let surface = dynamic(light: hex(0xFFFFFF), dark: hex(0x131920))
    public static let surfaceElevated = dynamic(light: hex(0xF8FAFC), dark: hex(0x19212A))
    public static let surfaceRecessed = dynamic(light: hex(0xEDF2F6), dark: hex(0x0C1015))
    public static let surfaceGlass = dynamic(light: hex(0xFFFFFF, alpha: 0.78), dark: hex(0x161E26, alpha: 0.76))

    // Typography Colors
    public static let textPrimary = dynamic(light: hex(0x0F172A), dark: hex(0xECF2F6))
    public static let textSecondary = dynamic(light: hex(0x475569), dark: hex(0x94A3B3))
    public static let textTertiary = dynamic(light: hex(0x64748B), dark: hex(0x677687))
    public static let textInverse = dynamic(light: hex(0xF8FAFC), dark: hex(0x06140F))

    // Precision Borders & Dividers
    public static let borderSubtle = dynamic(light: hex(0xCBD5E1, alpha: 0.60), dark: hex(0x2A3642, alpha: 0.72))
    public static let borderStrong = dynamic(light: hex(0x94A3B8, alpha: 0.75), dark: hex(0x3B4C5D, alpha: 0.90))
    public static let divider = dynamic(light: hex(0xDCE4EB), dark: hex(0x1F2933))

    // Primary Electric-Emerald Accent (restrained, high legibility)
    public static let accent = dynamic(light: hex(0x059669), dark: hex(0x16D997))
    public static let accentSoft = dynamic(light: hex(0x059669, alpha: 0.12), dark: hex(0x16D997, alpha: 0.14))
    public static let accentDeep = dynamic(light: hex(0x047857), dark: hex(0x0FA976))

    // Restrained Semantic & Module Secondary Accents
    public static let cyan = dynamic(light: hex(0x0284C7), dark: hex(0x38BDF8))
    public static let teal = dynamic(light: hex(0x0D9488), dark: hex(0x2DD4BF))
    public static let indigo = dynamic(light: hex(0x4F46E5), dark: hex(0x818CF8))
    public static let amber = dynamic(light: hex(0xD97706), dark: hex(0xFBBF24))
    public static let coral = dynamic(light: hex(0xDC2626), dark: hex(0xF87171))
    public static let violet = dynamic(light: hex(0x7C3AED), dark: hex(0xA78BFA))
    public static let slate = dynamic(light: hex(0x475569), dark: hex(0x94A3B8))
    public static let mint = dynamic(light: hex(0x10B981), dark: hex(0x34D399))

    // Status Semantics
    public static let statusSuccess = accent
    public static let statusWarning = amber
    public static let statusDanger = coral
    public static let statusInfo = cyan
}

// MARK: - Gradients

public enum OMNIOSGradients {
    public static var heroSurface: LinearGradient {
        LinearGradient(
            colors: [OMNIOSColors.surfaceElevated, OMNIOSColors.surface],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static var accentAction: LinearGradient {
        LinearGradient(
            colors: [OMNIOSColors.accent, OMNIOSColors.accentDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static func personalityWash(_ accent: Color) -> LinearGradient {
        LinearGradient(
            colors: [accent.opacity(0.16), accent.opacity(0.03), Color.clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static var hairlineBorder: LinearGradient {
        LinearGradient(
            colors: [OMNIOSColors.borderStrong.opacity(0.65), OMNIOSColors.borderSubtle.opacity(0.25)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Typography Tokens (Dynamic Type compliant)

public enum OMNIOSTypography {
    public static let display = Font.system(.largeTitle, design: .rounded).weight(.bold)
    public static let title1 = Font.system(.title, design: .rounded).weight(.bold)
    public static let title2 = Font.system(.title2, design: .rounded).weight(.semibold)
    public static let title3 = Font.system(.title3, design: .rounded).weight(.semibold)
    public static let headline = Font.system(.headline, design: .default).weight(.semibold)
    public static let body = Font.system(.body, design: .default)
    public static let bodyMedium = Font.system(.body, design: .default).weight(.medium)
    public static let callout = Font.system(.callout, design: .default)
    public static let subheadline = Font.system(.subheadline, design: .default)
    public static let footnote = Font.system(.footnote, design: .default)
    public static let caption = Font.system(.caption, design: .default).weight(.medium)
    public static let caption2 = Font.system(.caption2, design: .default).weight(.semibold)

    // Technical / Command-Center Readouts
    public static let metricHero = Font.system(.title, design: .rounded).weight(.bold).monospacedDigit()
    public static let metric = Font.system(.title3, design: .rounded).weight(.bold).monospacedDigit()
    public static let metricSmall = Font.system(.subheadline, design: .monospaced).weight(.semibold).monospacedDigit()
    public static let code = Font.system(.footnote, design: .monospaced)
    public static let codeSmall = Font.system(.caption, design: .monospaced)
    public static let eyebrow = Font.system(.caption2, design: .monospaced).weight(.bold)
}

// MARK: - Spacing, Radii, Borders, Icon Sizing & Dimensions

public enum OMNIOSSpacing {
    public static let xxs: CGFloat = 2
    public static let xs: CGFloat = 4
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 20
    public static let xxl: CGFloat = 24
    public static let xxxl: CGFloat = 32
    public static let section: CGFloat = 22
    public static let screenHorizontal: CGFloat = 16
}

public enum OMNIOSRadii {
    public static let xs: CGFloat = 6
    public static let sm: CGFloat = 10
    public static let md: CGFloat = 14
    public static let lg: CGFloat = 18
    public static let xl: CGFloat = 22
    public static let pill: CGFloat = 999
}

public enum OMNIOSBorders {
    public static let hairline: CGFloat = 0.75
    public static let standard: CGFloat = 1.0
    public static let emphasized: CGFloat = 1.5
}

public enum OMNIOSIconSize {
    public static let xs: CGFloat = 12
    public static let sm: CGFloat = 16
    public static let md: CGFloat = 20
    public static let lg: CGFloat = 24
    public static let xl: CGFloat = 32
    public static let badgeContainer: CGFloat = 38
    public static let heroBadge: CGFloat = 48
}

public enum OMNIOSDimensions {
    public static let minTouchTarget: CGFloat = 44
    public static let buttonHeight: CGFloat = 48
    public static let compactButtonHeight: CGFloat = 38
    public static let searchBarHeight: CGFloat = 46
    public static let tabBarHeight: CGFloat = 64
}

// MARK: - Shadow Presets

public struct OMNIOSShadowStyle {
    public let color: Color
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat
}

public enum OMNIOSShadows {
    public static let card = OMNIOSShadowStyle(color: Color.black.opacity(0.10), radius: 10, x: 0, y: 4)
    public static let elevated = OMNIOSShadowStyle(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 8)
    public static let floating = OMNIOSShadowStyle(color: Color.black.opacity(0.24), radius: 22, x: 0, y: 10)
    public static let none = OMNIOSShadowStyle(color: .clear, radius: 0, x: 0, y: 0)
}

// MARK: - Motion Curves & Haptics (Reduce-Motion Safe)

public enum OMNIOSMotion {
    public static let quickDuration: Double = 0.16
    public static let standardDuration: Double = 0.26
    public static let panelDuration: Double = 0.34

    public static func spring(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.12) : .spring(response: 0.34, dampingFraction: 0.82)
    }

    public static func snappy(reduceMotion: Bool) -> Animation {
        reduceMotion ? .linear(duration: 0.08) : .spring(response: 0.24, dampingFraction: 0.78)
    }

    public static func smooth(reduceMotion: Bool) -> Animation {
        reduceMotion ? .easeInOut(duration: 0.12) : .easeOut(duration: standardDuration)
    }
}

public enum OMNIOSHaptics {
    public static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    public static func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }

    public static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: - Theme Environment Key

private struct OMNIOSDensityKey: EnvironmentKey {
    static let defaultValue: OMNIOSDensity = .balanced
}

public extension EnvironmentValues {
    var omniosDensity: OMNIOSDensity {
        get { self[OMNIOSDensityKey.self] }
        set { self[OMNIOSDensityKey.self] = newValue }
    }
}
