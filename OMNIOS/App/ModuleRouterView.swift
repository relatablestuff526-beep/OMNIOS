import SwiftUI

/// Central deep-link router mapping all 68 registered divisions to real interactive SwiftUI views.
public struct ModuleRouterView: View {
    public let route: ModuleRoute
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.dismiss) private var dismiss

    public init(route: ModuleRoute) {
        self.route = route
    }

    public var body: some View {
        let descriptor = DivisionCatalog.descriptor(for: route)
        let accent = descriptor?.sector.personality.accent ?? OMNIOSColors.accent

        OMNIOSScreen(accent: accent) {
            VStack(spacing: 0) {
                HStack(spacing: OMNIOSSpacing.sm) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(OMNIOSColors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(OMNIOSColors.surfaceElevated, in: Circle())
                            .overlay(Circle().stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
                    }
                    .accessibilityLabel("Back")

                    if let descriptor {
                        OMNIOSBreadcrumbBar(["OMNIOS", descriptor.sector.shortTitle, "Div \(descriptor.divisionNumber)"])
                    }

                    Spacer()

                    if let descriptor {
                        Button {
                            OMNIOSHaptics.selection()
                            appState.toggleFavorite(descriptor.id)
                        } label: {
                            Image(systemName: appState.isFavorite(descriptor.id) ? "star.fill" : "star")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(appState.isFavorite(descriptor.id) ? OMNIOSColors.amber : OMNIOSColors.textSecondary)
                                .frame(width: 36, height: 36)
                                .background(OMNIOSColors.surfaceElevated, in: Circle())
                        }
                        .accessibilityLabel(appState.isFavorite(descriptor.id) ? "Unpin division" : "Pin division")
                    }

                    Button {
                        appState.openPalette()
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(accent)
                            .frame(width: 36, height: 36)
                            .background(OMNIOSColors.surfaceElevated, in: Circle())
                    }
                    .accessibilityLabel("Open Command Palette")
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                .padding(.vertical, OMNIOSSpacing.sm)
                .background(OMNIOSColors.canvasSecondary.opacity(0.85))
                .overlay(alignment: .bottom) { OMNIOSDivider() }

                destinationView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationBarHidden(true)
    }

    @ViewBuilder
    private var destinationView: some View {
        switch route {
        // Productivity, Personal, Time, Projects, Timeline
        case .productivity: ProductivitySuiteView(initialTab: .tasks)
        case .projectMgmt: ProductivitySuiteView(initialTab: .projects)
        case .timeScheduling: ProductivitySuiteView(initialTab: .time)
        case .personalLife: ProductivitySuiteView(initialTab: .journal)
        case .timeline: UniversalTimelineView()

        // Weather, Aviation, Space
        case .weather: WeatherCommandView(initialSection: .atmosphere)
        case .aviation: WeatherCommandView(initialSection: .aviation)
        case .space: WeatherCommandView(initialSection: .space)

        // Security VaultOS
        case .securityVault: SecurityVaultView()

        // Finance, Business, Household Finance
        case .finance: FinanceBusinessView(initialTab: .ledger)
        case .businessOps: FinanceBusinessView(initialTab: .business)
        case .householdFinance: FinanceBusinessView(initialTab: .unitCompare)

        // Health, Nutrition, Fitness
        case .health: HealthWellnessView(initialTab: .vitals)
        case .nutrition: HealthWellnessView(initialTab: .nutrition)
        case .fitness: HealthWellnessView(initialTab: .fitness)

        // Maps, Emergency, Radio, Transport
        case .mapsGeo: MapsGeoView()
        case .emergency: EmergencyView()
        case .radio: DiagnosticsRadioView(initialTab: .radio)
        case .transport: OperationsDomainView(kind: .transport)

        // Files, Media, Audio, Photo, Video, Archive, Converter
        case .files: FilesMediaView(initialTab: .browser)
        case .mediaStudio: FilesMediaView(initialTab: .converter)
        case .audioStudio: FilesMediaView(initialTab: .audio)
        case .photoImaging: FilesMediaView(initialTab: .photo)
        case .videoStudio: FilesMediaView(initialTab: .video)
        case .digitalArchive: OperationsDomainView(kind: .archive)
        case .dataConverter: FilesMediaView(initialTab: .converter)

        // Developer & Diagnostics
        case .developer: DeveloperWorkbenchView()
        case .diagnostics: DiagnosticsRadioView(initialTab: .diagnostics)

        // Calculators, Math, Science, Chem/Bio, Electronics, Sim, Research, Eng, CAD
        case .calculators: CalculatorScienceView(initialTab: .scientific)
        case .mathematics: CalculatorScienceView(initialTab: .math)
        case .scienceAstronomy: CalculatorScienceView(initialTab: .physics)
        case .chemistryBiology: CalculatorScienceView(initialTab: .chemistry)
        case .electronics: CalculatorScienceView(initialTab: .electronics)
        case .physicsSim: CalculatorScienceView(initialTab: .simulation)
        case .researchData: CalculatorScienceView(initialTab: .dataLab)
        case .engineering: OperationsDomainView(kind: .engineering)
        case .cadWorkshop: CADWorkshopView()

        // Learning, Exams, Language, Knowledge
        case .learning: LearningKnowledgeView(initialTab: .flashcards)
        case .exams: LearningKnowledgeView(initialTab: .exams)
        case .languageLab: LearningKnowledgeView(initialTab: .language)
        case .knowledgeBase: LearningKnowledgeView(initialTab: .knowledge)

        // Operations & Lifestyle
        case .travel: OperationsDomainView(kind: .travel)
        case .home: OperationsDomainView(kind: .home)
        case .automotive: OperationsDomainView(kind: .automotive)
        case .logistics: LogisticsInventoryView()
        case .legal: OperationsDomainView(kind: .legal)
        case .agriculture: OperationsDomainView(kind: .agriculture)
        case .assetMgmt: OperationsDomainView(kind: .assets)
        case .designCreative: DesignCreativeView()
        case .events: OperationsDomainView(kind: .events)

        // Platform Intelligence
        case .automation: AutomationStudioView()
        case .omniIntelligence: OmniIntelligenceView()
        case .dashboardBuilder: DashboardBuilderView()
        case .reporting: ReportingStudioView()
        case .localIntelligence: LocalIntelligenceView()
        case .deviceIntegrations: DeviceIntegrationsView()
        case .customModules: CustomModuleBuilderView()

        // Expansion Divisions 61-68
        case .maritime: ExpansionDivisionView(kind: .maritime)
        case .outdoorCamping: ExpansionDivisionView(kind: .outdoor)
        case .pets: ExpansionDivisionView(kind: .pets)
        case .careerResume: ExpansionDivisionView(kind: .career)
        case .energySolar: ExpansionDivisionView(kind: .energy)
        case .mechanicalCivil: ExpansionDivisionView(kind: .mechanical)
        case .dbNetAdmin: ExpansionDivisionView(kind: .dbNetAdmin)
        case .accessibilityKit: ExpansionDivisionView(kind: .accessibility)
        }
    }
}
