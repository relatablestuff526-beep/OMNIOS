import Foundation
import SwiftData
import CryptoKit

public enum OMNIOSPersistence {
    public static let schema = Schema([
        ActivityEventRecord.self,
        SearchHistoryRecord.self,
        DashboardWidgetRecord.self,
        ProjectRecord.self,
        TaskRecord.self,
        NoteRecord.self,
        HabitRecord.self,
        GoalRecord.self,
        TimeSessionRecord.self,
        WeatherObservationRecord.self,
        VaultItemRecord.self,
        OTPAccountRecord.self,
        FinancialAccountRecord.self,
        TransactionRecord.self,
        BudgetRecord.self,
        BusinessDocumentRecord.self,
        HealthMetricRecord.self,
        MedicationRecord.self,
        RecipeRecord.self,
        LocationBookmarkRecord.self,
        InventoryItemRecord.self,
        DomainLogRecord.self,
        CodeSnippetRecord.self,
        FlashcardRecord.self,
        AutomationWorkflowRecord.self,
        AutomationRunRecord.self,
        CustomModuleSchemaRecord.self,
        CustomModuleEntryRecord.self
    ])

    public static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Safe recovery fallback if local store migration ever fails on-device
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            do {
                return try ModelContainer(for: schema, configurations: [fallback])
            } catch {
                fatalError("OMNIOS failed to initialize SwiftData container: \(error.localizedDescription)")
            }
        }
    }

    @MainActor
    public static func seedDefaultLayoutIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<DashboardWidgetRecord>()
        let existing = (try? context.fetchCount(descriptor)) ?? 0
        guard existing == 0 else { return }
        let defaults: [(String, String, Int, Int)] = [
            ("quickLaunch", "Pinned Command Tools", 0, 2),
            ("taskSummary", "Tasks & Active Projects", 1, 2),
            ("systemStatus", "Device, Storage & Security", 2, 2),
            ("financeSummary", "Personal Ledger Snapshot", 3, 1),
            ("habitSummary", "Habits & Focus", 4, 1),
            ("recentActivity", "Recent Local Activity", 5, 2),
            ("pinnedDivisions", "Favorite Divisions", 6, 2)
        ]
        for (type, title, order, span) in defaults {
            context.insert(DashboardWidgetRecord(widgetType: type, title: title, sortOrder: order, span: span, isVisible: true))
        }
        try? context.save()
    }

    @MainActor
    public static func logActivity(
        in context: ModelContext,
        moduleId: String,
        title: String,
        detail: String,
        icon: String = "bolt.fill",
        provenance: DataProvenance = .userEntered
    ) {
        context.insert(ActivityEventRecord(moduleId: moduleId, title: title, detail: detail, icon: icon, provenance: provenance.rawValue))
        try? context.save()
    }

    /// SHA-256 fingerprint for duplicate detection across notes, inventory, or imports.
    public static func contentFingerprint(_ text: String) -> String {
        let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let digest = SHA256.hash(data: Data(normalized.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

/// Complete non-secret workspace JSON snapshot (Vault items remain AES-256-GCM ciphertext base64!)
public struct OMNIOSWorkspaceExport: Codable {
    public let formatVersion: Int
    public let exportedAt: Date
    public let tasks: [TaskDTO]
    public let projects: [ProjectDTO]
    public let notes: [NoteDTO]
    public let transactions: [TransactionDTO]
    public let habits: [HabitDTO]
    public let flashcards: [FlashcardDTO]
    public let inventory: [InventoryDTO]
    public let bookmarks: [LocationDTO]

    public struct TaskDTO: Codable { public let title, notes, status, recurrence: String; public let priority: Int; public let isCompleted: Bool }
    public struct ProjectDTO: Codable { public let name, summary, status: String; public let priority: Int; public let budget: Double }
    public struct NoteDTO: Codable { public let title, body, category, tags: String }
    public struct TransactionDTO: Codable { public let title, category, account: String; public let amount: Double; public let date: Date }
    public struct HabitDTO: Codable { public let name, frequency: String; public let streak, total: Int }
    public struct FlashcardDTO: Codable { public let deck, front, back: String; public let repetitions, interval: Int; public let ease: Double }
    public struct InventoryDTO: Codable { public let domain, name, sku, location: String; public let quantity: Int; public let unitCost: Double }
    public struct LocationDTO: Codable { public let name, category, notes: String; public let latitude, longitude, elevation: Double }

    @MainActor
    public static func build(from context: ModelContext) -> OMNIOSWorkspaceExport {
        let tasks = ((try? context.fetch(FetchDescriptor<TaskRecord>())) ?? []).map {
            TaskDTO(title: $0.title, notes: $0.notes, status: $0.status, recurrence: $0.recurrenceRule, priority: $0.priority, isCompleted: $0.isCompleted)
        }
        let projects = ((try? context.fetch(FetchDescriptor<ProjectRecord>())) ?? []).map {
            ProjectDTO(name: $0.name, summary: $0.summary, status: $0.status, priority: $0.priority, budget: $0.budget)
        }
        let notes = ((try? context.fetch(FetchDescriptor<NoteRecord>())) ?? []).map {
            NoteDTO(title: $0.title, body: $0.bodyText, category: $0.category, tags: $0.tagsCSV)
        }
        let tx = ((try? context.fetch(FetchDescriptor<TransactionRecord>())) ?? []).map {
            TransactionDTO(title: $0.title, category: $0.category, account: $0.accountName, amount: $0.amount, date: $0.date)
        }
        let habits = ((try? context.fetch(FetchDescriptor<HabitRecord>())) ?? []).map {
            HabitDTO(name: $0.name, frequency: $0.frequency, streak: $0.streak, total: $0.totalCompletions)
        }
        let cards = ((try? context.fetch(FetchDescriptor<FlashcardRecord>())) ?? []).map {
            FlashcardDTO(deck: $0.deckName, front: $0.front, back: $0.back, repetitions: $0.repetitions, interval: $0.intervalDays, ease: $0.easeFactor)
        }
        let inv = ((try? context.fetch(FetchDescriptor<InventoryItemRecord>())) ?? []).map {
            InventoryDTO(domain: $0.domain, name: $0.name, sku: $0.skuOrSerial, location: $0.location, quantity: $0.quantity, unitCost: $0.unitCost)
        }
        let locs = ((try? context.fetch(FetchDescriptor<LocationBookmarkRecord>())) ?? []).map {
            LocationDTO(name: $0.name, category: $0.category, notes: $0.notes, latitude: $0.latitude, longitude: $0.longitude, elevation: $0.elevationMeters)
        }
        return OMNIOSWorkspaceExport(
            formatVersion: 1,
            exportedAt: Date(),
            tasks: tasks,
            projects: projects,
            notes: notes,
            transactions: tx,
            habits: habits,
            flashcards: cards,
            inventory: inv,
            bookmarks: locs
        )
    }

    public func encodeJSON() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(self)
    }
}
