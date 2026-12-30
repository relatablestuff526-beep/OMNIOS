import SwiftUI

// MARK: - Division Sector & Module Visual Personality

public enum DivisionSector: String, CaseIterable, Identifiable, Codable {
    case command = "Command & Productivity"
    case atmospheric = "Weather, Aviation & Space"
    case security = "Security & Privacy"
    case finance = "Finance & Business"
    case health = "Health, Food & Fitness"
    case field = "Maps, Radio & Emergency"
    case filesMedia = "Files, Media & Archive"
    case developer = "Developer & Diagnostics"
    case scienceMath = "Math, Science & Engineering"
    case knowledge = "Learning & Knowledge"
    case operations = "Operations & Lifestyle"
    case intelligence = "Intelligence & Automation"
    case expansion = "Expansion Divisions"

    public var id: String { rawValue }

    public var shortTitle: String {
        switch self {
        case .command: "Command"
        case .atmospheric: "Aero/Space"
        case .security: "Security"
        case .finance: "Finance"
        case .health: "Wellness"
        case .field: "Field/Geo"
        case .filesMedia: "Files/Media"
        case .developer: "Dev/Net"
        case .scienceMath: "STEM"
        case .knowledge: "Knowledge"
        case .operations: "Ops/Life"
        case .intelligence: "Omni Core"
        case .expansion: "Expansion"
        }
    }

    public var personality: ModulePersonality {
        switch self {
        case .command:
            ModulePersonality(accent: OMNIOSColors.accent, secondary: OMNIOSColors.teal, glyphStyle: .command, headerTag: "CMD")
        case .atmospheric:
            ModulePersonality(accent: OMNIOSColors.cyan, secondary: OMNIOSColors.indigo, glyphStyle: .atmospheric, headerTag: "ATMOS")
        case .security:
            ModulePersonality(accent: OMNIOSColors.mint, secondary: OMNIOSColors.cyan, glyphStyle: .vault, headerTag: "VAULT")
        case .finance:
            ModulePersonality(accent: OMNIOSColors.accent, secondary: OMNIOSColors.amber, glyphStyle: .ledger, headerTag: "FIN")
        case .health:
            ModulePersonality(accent: OMNIOSColors.teal, secondary: OMNIOSColors.mint, glyphStyle: .vital, headerTag: "VITAL")
        case .field:
            ModulePersonality(accent: OMNIOSColors.amber, secondary: OMNIOSColors.coral, glyphStyle: .tactical, headerTag: "FIELD")
        case .filesMedia:
            ModulePersonality(accent: OMNIOSColors.indigo, secondary: OMNIOSColors.cyan, glyphStyle: .studio, headerTag: "MEDIA")
        case .developer:
            ModulePersonality(accent: OMNIOSColors.cyan, secondary: OMNIOSColors.accent, glyphStyle: .terminal, headerTag: "DEV")
        case .scienceMath:
            ModulePersonality(accent: OMNIOSColors.violet, secondary: OMNIOSColors.cyan, glyphStyle: .lab, headerTag: "LAB")
        case .knowledge:
            ModulePersonality(accent: OMNIOSColors.amber, secondary: OMNIOSColors.teal, glyphStyle: .library, headerTag: "KNOW")
        case .operations:
            ModulePersonality(accent: OMNIOSColors.slate, secondary: OMNIOSColors.accent, glyphStyle: .ops, headerTag: "OPS")
        case .intelligence:
            ModulePersonality(accent: OMNIOSColors.accent, secondary: OMNIOSColors.violet, glyphStyle: .neural, headerTag: "CORE")
        case .expansion:
            ModulePersonality(accent: OMNIOSColors.teal, secondary: OMNIOSColors.indigo, glyphStyle: .expansion, headerTag: "EXT")
        }
    }
}

public enum ModuleGlyphStyle {
    case command, atmospheric, vault, ledger, vital, tactical, studio, terminal, lab, library, ops, neural, expansion
}

public struct ModulePersonality {
    public let accent: Color
    public let secondary: Color
    public let glyphStyle: ModuleGlyphStyle
    public let headerTag: String

    public init(accent: Color, secondary: Color, glyphStyle: ModuleGlyphStyle, headerTag: String) {
        self.accent = accent
        self.secondary = secondary
        self.glyphStyle = glyphStyle
        self.headerTag = headerTag
    }

    public var isMonospacePreferred: Bool {
        switch glyphStyle {
        case .terminal, .lab, .atmospheric, .tactical: true
        default: false
        }
    }
}
