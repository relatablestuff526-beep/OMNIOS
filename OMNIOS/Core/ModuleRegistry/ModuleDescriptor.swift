import Foundation
import SwiftUI

public enum ModuleImplementationStatus: String, Codable {
    case implemented = "Implemented"
    case partial = "Partial"
    case platformRestricted = "Platform-Restricted"

    public var color: Color {
        switch self {
        case .implemented: OMNIOSColors.accent
        case .partial: OMNIOSColors.amber
        case .platformRestricted: OMNIOSColors.cyan
        }
    }
}

public enum ModuleRoute: String, Codable, Hashable {
    // Command & Productivity
    case productivity, personalLife, timeScheduling, projectMgmt, timeline
    // Weather, Aviation & Space
    case weather, aviation, space
    // Security
    case securityVault
    // Finance & Business
    case finance, businessOps, householdFinance
    // Health, Nutrition & Fitness
    case health, nutrition, fitness
    // Maps, Radio & Emergency
    case mapsGeo, emergency, radio, transport
    // Files, Media & Archive
    case files, mediaStudio, audioStudio, photoImaging, videoStudio, digitalArchive, dataConverter
    // Developer & Diagnostics
    case developer, diagnostics
    // Math, Science & Engineering
    case calculators, mathematics, scienceAstronomy, chemistryBiology, electronics, physicsSim, researchData, engineering, cadWorkshop
    // Learning & Knowledge
    case learning, exams, languageLab, knowledgeBase
    // Operations & Lifestyle
    case travel, home, automotive, logistics, legal, agriculture, assetMgmt, designCreative, events
    // Platform Intelligence
    case automation, omniIntelligence, dashboardBuilder, reporting, localIntelligence, deviceIntegrations, customModules
    // Expansion Divisions (61-68)
    case maritime, outdoorCamping, pets, careerResume, energySolar, mechanicalCivil, dbNetAdmin, accessibilityKit
}

public struct ModuleDescriptor: Identifiable, Hashable {
    public let id: String
    public let divisionNumber: Int
    public let name: String
    public let shortName: String
    public let subtitle: String
    public let description: String
    public let sector: DivisionSector
    public let icon: String
    public let route: ModuleRoute
    public let capabilities: [String]
    public let permissions: [String]
    public let dataModels: [String]
    public let actions: [String]
    public let keywords: [String]
    public let provenance: DataProvenance
    public let status: ModuleImplementationStatus

    public init(
        id: String,
        divisionNumber: Int,
        name: String,
        shortName: String,
        subtitle: String,
        description: String,
        sector: DivisionSector,
        icon: String,
        route: ModuleRoute,
        capabilities: [String],
        permissions: [String] = [],
        dataModels: [String] = [],
        actions: [String] = [],
        keywords: [String] = [],
        provenance: DataProvenance = .offline,
        status: ModuleImplementationStatus = .implemented
    ) {
        self.id = id
        self.divisionNumber = divisionNumber
        self.name = name
        self.shortName = shortName
        self.subtitle = subtitle
        self.description = description
        self.sector = sector
        self.icon = icon
        self.route = route
        self.capabilities = capabilities
        self.permissions = permissions
        self.dataModels = dataModels
        self.actions = actions
        self.keywords = keywords
        self.provenance = provenance
        self.status = status
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    public static func == (lhs: ModuleDescriptor, rhs: ModuleDescriptor) -> Bool {
        lhs.id == rhs.id
    }
}
