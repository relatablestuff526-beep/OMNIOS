import SwiftUI
import SwiftData

public struct OmniIntelligenceView: View {
    @Query private var tasks: [TaskRecord]
    @Query private var habits: [HabitRecord]
    @Query private var vaultItems: [VaultItemRecord]
    @Query private var txs: [TransactionRecord]
    @Query private var inventory: [InventoryItemRecord]
    @Query private var cards: [FlashcardRecord]
    @Query private var obs: [WeatherObservationRecord]

    public init() {}

    public var body: some View {
        let completed = tasks.filter(\.isCompleted).count
        let compRate = tasks.isEmpty ? 0.0 : Double(completed) / Double(tasks.count) * 100
        let weakVault = vaultItems.filter { $0.kind == "Password" && $0.passwordStrengthScore < 65 }.count
        let lowStock = inventory.filter { $0.quantity <= $0.minThreshold && $0.minThreshold > 0 }.count
        let dueCards = cards.filter { $0.nextReviewDate <= Date() }.count
        let netFlow = txs.reduce(0.0) { $0 + $1.amount }

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "OMNI Intelligence Digest",
                    subtitle: "Cross-module insights computed strictly from your real local SwiftData records.",
                    icon: "brain.head.profile",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 40"
                )
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    OMNIOSMetricTile(label: "Task Completion", value: String(format: "%.0f%%", compRate), detail: "\(completed)/\(tasks.count)", accent: OMNIOSColors.accent)
                    OMNIOSMetricTile(label: "Weak Passwords", value: "\(weakVault)", detail: "\(vaultItems.count) sealed items", accent: weakVault > 0 ? OMNIOSColors.amber : OMNIOSColors.mint)
                    OMNIOSMetricTile(label: "Net Cash Flow", value: String(format: "$%.0f", netFlow), detail: "\(txs.count) transactions", accent: netFlow >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                    OMNIOSMetricTile(label: "Low-Stock Alerts", value: "\(lowStock)", detail: "\(inventory.count) SKUs", accent: lowStock > 0 ? OMNIOSColors.coral : OMNIOSColors.cyan)
                    OMNIOSMetricTile(label: "Study Queue", value: "\(dueCards)", detail: "\(cards.count) flashcards", accent: OMNIOSColors.violet)
                    OMNIOSMetricTile(label: "Weather Obs", value: "\(obs.count)", detail: "\(habits.map(\.streak).max() ?? 0)d habit best", accent: OMNIOSColors.cyan)
                }
                OMNIOSCard(accent: OMNIOSColors.accent) {
                    OMNIOSSectionHeader("Actionable Local Digest")
                    OMNIOSBarChart(points: [
                        OMNIOSChartPoint(label: "Tasks", value: Double(tasks.count)),
                        OMNIOSChartPoint(label: "Habits", value: Double(habits.count)),
                        OMNIOSChartPoint(label: "Txns", value: Double(txs.count)),
                        OMNIOSChartPoint(label: "Inv", value: Double(inventory.count)),
                        OMNIOSChartPoint(label: "Cards", value: Double(cards.count)),
                        OMNIOSChartPoint(label: "Obs", value: Double(obs.count))
                    ], accent: OMNIOSColors.accent)
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
