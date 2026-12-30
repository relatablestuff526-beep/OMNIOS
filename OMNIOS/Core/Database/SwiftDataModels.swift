import Foundation
import SwiftData

// MARK: - Core Activity & Platform Records

@Model
public final class ActivityEventRecord {
    public var id: UUID
    public var moduleId: String
    public var title: String
    public var detail: String
    public var icon: String
    public var provenanceRaw: String
    public var timestamp: Date

    public init(moduleId: String, title: String, detail: String, icon: String = "bolt.fill", provenance: String = "USER-ENTERED", timestamp: Date = Date()) {
        self.id = UUID()
        self.moduleId = moduleId
        self.title = title
        self.detail = detail
        self.icon = icon
        self.provenanceRaw = provenance
        self.timestamp = timestamp
    }
}

@Model
public final class SearchHistoryRecord {
    public var id: UUID
    public var query: String
    public var timestamp: Date

    public init(query: String, timestamp: Date = Date()) {
        self.id = UUID()
        self.query = query
        self.timestamp = timestamp
    }
}

@Model
public final class DashboardWidgetRecord {
    public var id: UUID
    public var widgetType: String
    public var title: String
    public var sortOrder: Int
    public var span: Int // 1 = half, 2 = full
    public var isVisible: Bool

    public init(widgetType: String, title: String, sortOrder: Int, span: Int = 2, isVisible: Bool = true) {
        self.id = UUID()
        self.widgetType = widgetType
        self.title = title
        self.sortOrder = sortOrder
        self.span = span
        self.isVisible = isVisible
    }
}

// MARK: - Division 1, 17, 28, 55: Productivity, Personal & Projects

@Model
public final class ProjectRecord {
    public var id: UUID
    public var name: String
    public var summary: String
    public var status: String // Active, On Hold, Completed
    public var priority: Int // 1..4
    public var targetDate: Date?
    public var budget: Double
    public var createdAt: Date

    public init(name: String, summary: String = "", status: String = "Active", priority: Int = 2, targetDate: Date? = nil, budget: Double = 0) {
        self.id = UUID()
        self.name = name
        self.summary = summary
        self.status = status
        self.priority = priority
        self.targetDate = targetDate
        self.budget = budget
        self.createdAt = Date()
    }
}

@Model
public final class TaskRecord {
    public var id: UUID
    public var title: String
    public var notes: String
    public var status: String // Backlog, In Progress, Review, Done
    public var priority: Int // 1 Low, 2 Med, 3 High, 4 Critical
    public var dueDate: Date?
    public var recurrenceRule: String // None, Daily, Weekly, Monthly
    public var projectId: UUID?
    public var subtasksJSON: String // JSON array of {title, done}
    public var estimatedMinutes: Int
    public var isCompleted: Bool
    public var completedAt: Date?
    public var createdAt: Date

    public init(title: String, notes: String = "", status: String = "Backlog", priority: Int = 2, dueDate: Date? = nil, recurrenceRule: String = "None", projectId: UUID? = nil, subtasksJSON: String = "[]", estimatedMinutes: Int = 30) {
        self.id = UUID()
        self.title = title
        self.notes = notes
        self.status = status
        self.priority = priority
        self.dueDate = dueDate
        self.recurrenceRule = recurrenceRule
        self.projectId = projectId
        self.subtasksJSON = subtasksJSON
        self.estimatedMinutes = estimatedMinutes
        self.isCompleted = status == "Done"
        self.completedAt = status == "Done" ? Date() : nil
        self.createdAt = Date()
    }
}

@Model
public final class NoteRecord {
    public var id: UUID
    public var title: String
    public var bodyText: String
    public var category: String // Note, Meeting, Journal, Legal, Research, Bookmark
    public var tagsCSV: String
    public var isPinned: Bool
    public var updatedAt: Date
    public var createdAt: Date

    public init(title: String, bodyText: String, category: String = "Note", tagsCSV: String = "", isPinned: Bool = false) {
        self.id = UUID()
        self.title = title
        self.bodyText = bodyText
        self.category = category
        self.tagsCSV = tagsCSV
        self.isPinned = isPinned
        self.updatedAt = Date()
        self.createdAt = Date()
    }
}

@Model
public final class HabitRecord {
    public var id: UUID
    public var name: String
    public var frequency: String // Daily, Weekdays, Weekly
    public var streak: Int
    public var totalCompletions: Int
    public var lastCompletedDate: Date?
    public var targetPerWeek: Int
    public var createdAt: Date

    public init(name: String, frequency: String = "Daily", targetPerWeek: Int = 7) {
        self.id = UUID()
        self.name = name
        self.frequency = frequency
        self.streak = 0
        self.totalCompletions = 0
        self.lastCompletedDate = nil
        self.targetPerWeek = targetPerWeek
        self.createdAt = Date()
    }
}

@Model
public final class GoalRecord {
    public var id: UUID
    public var title: String
    public var category: String
    public var targetValue: Double
    public var currentValue: Double
    public var unit: String
    public var targetDate: Date?
    public var createdAt: Date

    public init(title: String, category: String = "Personal", targetValue: Double = 100, currentValue: Double = 0, unit: String = "%", targetDate: Date? = nil) {
        self.id = UUID()
        self.title = title
        self.category = category
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.unit = unit
        self.targetDate = targetDate
        self.createdAt = Date()
    }
}

@Model
public final class TimeSessionRecord {
    public var id: UUID
    public var label: String
    public var category: String
    public var durationSeconds: Int
    public var startedAt: Date

    public init(label: String, category: String = "Focus", durationSeconds: Int, startedAt: Date = Date()) {
        self.id = UUID()
        self.label = label
        self.category = category
        self.durationSeconds = durationSeconds
        self.startedAt = startedAt
    }
}

// MARK: - Division 2, 22, 33: Weather, Aviation & Space Logs

@Model
public final class WeatherObservationRecord {
    public var id: UUID
    public var stationName: String
    public var observedAt: Date
    public var temperatureC: Double
    public var humidityPercent: Double
    public var pressureHPa: Double
    public var windSpeedMS: Double
    public var windDirDeg: Double
    public var cloudCover: String
    public var isStormLog: Bool
    public var notes: String

    public init(stationName: String, temperatureC: Double, humidityPercent: Double, pressureHPa: Double, windSpeedMS: Double, windDirDeg: Double = 0, cloudCover: String = "Scattered", isStormLog: Bool = false, notes: String = "", observedAt: Date = Date()) {
        self.id = UUID()
        self.stationName = stationName
        self.observedAt = observedAt
        self.temperatureC = temperatureC
        self.humidityPercent = humidityPercent
        self.pressureHPa = pressureHPa
        self.windSpeedMS = windSpeedMS
        self.windDirDeg = windDirDeg
        self.cloudCover = cloudCover
        self.isStormLog = isStormLog
        self.notes = notes
    }
}

// MARK: - Division 3: Security & Privacy / VaultOS (encrypted payloads only!)

@Model
public final class VaultItemRecord {
    public var id: UUID
    public var kind: String // Password, SecureNote, Identity, Card, File
    public var title: String // Visible index label only (never secret value)
    public var usernameHint: String
    public var category: String
    public var encryptedPayload: Data // AES-256-GCM combined nonce + ciphertext + tag
    public var passwordStrengthScore: Int // 0..100 computed at save time
    public var passwordFingerprint: String // Salted SHA-256 prefix for reuse audit (not reversible)
    public var updatedAt: Date
    public var createdAt: Date

    public init(kind: String, title: String, usernameHint: String = "", category: String = "General", encryptedPayload: Data, passwordStrengthScore: Int = 0, passwordFingerprint: String = "") {
        self.id = UUID()
        self.kind = kind
        self.title = title
        self.usernameHint = usernameHint
        self.category = category
        self.encryptedPayload = encryptedPayload
        self.passwordStrengthScore = passwordStrengthScore
        self.passwordFingerprint = passwordFingerprint
        self.updatedAt = Date()
        self.createdAt = Date()
    }
}

@Model
public final class OTPAccountRecord {
    public var id: UUID
    public var issuer: String
    public var accountLabel: String
    public var mode: String // TOTP or HOTP
    public var algorithm: String // SHA1, SHA256, SHA512
    public var digits: Int
    public var period: Int
    public var counter: UInt64
    public var encryptedSecret: Data // AES-256-GCM encrypted base32 secret
    public var createdAt: Date

    public init(issuer: String, accountLabel: String, mode: String = "TOTP", algorithm: String = "SHA1", digits: Int = 6, period: Int = 30, counter: UInt64 = 0, encryptedSecret: Data) {
        self.id = UUID()
        self.issuer = issuer
        self.accountLabel = accountLabel
        self.mode = mode
        self.algorithm = algorithm
        self.digits = digits
        self.period = period
        self.counter = counter
        self.encryptedSecret = encryptedSecret
        self.createdAt = Date()
    }
}

// MARK: - Division 4, 24, 49: Finance, Business & Household Shopping

@Model
public final class FinancialAccountRecord {
    public var id: UUID
    public var name: String
    public var type: String // Checking, Savings, Investment, Credit, Cash, Debt
    public var balance: Double
    public var currency: String
    public var institutionNote: String
    public var updatedAt: Date

    public init(name: String, type: String, balance: Double, currency: String = "USD", institutionNote: String = "") {
        self.id = UUID()
        self.name = name
        self.type = type
        self.balance = balance
        self.currency = currency
        self.institutionNote = institutionNote
        self.updatedAt = Date()
    }
}

@Model
public final class TransactionRecord {
    public var id: UUID
    public var title: String
    public var amount: Double // Positive for income, negative for expense
    public var category: String
    public var accountName: String
    public var date: Date
    public var isRecurring: Bool
    public var notes: String

    public init(title: String, amount: Double, category: String, accountName: String = "Manual", date: Date = Date(), isRecurring: Bool = false, notes: String = "") {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.category = category
        self.accountName = accountName
        self.date = date
        self.isRecurring = isRecurring
        self.notes = notes
    }
}

@Model
public final class BudgetRecord {
    public var id: UUID
    public var category: String
    public var monthlyLimit: Double
    public var notes: String

    public init(category: String, monthlyLimit: Double, notes: String = "") {
        self.id = UUID()
        self.category = category
        self.monthlyLimit = monthlyLimit
        self.notes = notes
    }
}

@Model
public final class BusinessDocumentRecord {
    public var id: UUID
    public var kind: String // Invoice, Quote, Order, Customer, Supplier
    public var referenceCode: String
    public var counterparty: String
    public var amount: Double
    public var status: String // Draft, Sent, Paid, Active
    public var dueDate: Date?
    public var lineItemsJSON: String
    public var notes: String
    public var createdAt: Date

    public init(kind: String, referenceCode: String, counterparty: String, amount: Double, status: String = "Draft", dueDate: Date? = nil, lineItemsJSON: String = "[]", notes: String = "") {
        self.id = UUID()
        self.kind = kind
        self.referenceCode = referenceCode
        self.counterparty = counterparty
        self.amount = amount
        self.status = status
        self.dueDate = dueDate
        self.lineItemsJSON = lineItemsJSON
        self.notes = notes
        self.createdAt = Date()
    }
}

// MARK: - Division 5, 41, 42: Health, Nutrition & Fitness

@Model
public final class HealthMetricRecord {
    public var id: UUID
    public var kind: String // Weight, SleepHours, HydrationML, Calories, BloodPressureSys, HeartRate, Steps, WorkoutMinutes
    public var value: Double
    public var unit: String
    public var source: String // Manual, HealthKit
    public var notes: String
    public var recordedAt: Date

    public init(kind: String, value: Double, unit: String, source: String = "Manual", notes: String = "", recordedAt: Date = Date()) {
        self.id = UUID()
        self.kind = kind
        self.value = value
        self.unit = unit
        self.source = source
        self.notes = notes
        self.recordedAt = recordedAt
    }
}

@Model
public final class MedicationRecord {
    public var id: UUID
    public var name: String
    public var dosage: String
    public var schedule: String
    public var nextDoseTime: Date?
    public var notes: String

    public init(name: String, dosage: String, schedule: String, nextDoseTime: Date? = nil, notes: String = "") {
        self.id = UUID()
        self.name = name
        self.dosage = dosage
        self.schedule = schedule
        self.nextDoseTime = nextDoseTime
        self.notes = notes
    }
}

@Model
public final class RecipeRecord {
    public var id: UUID
    public var name: String
    public var servings: Int
    public var caloriesPerServing: Double
    public var proteinG: Double
    public var carbsG: Double
    public var fatG: Double
    public var ingredientsText: String
    public var instructions: String

    public init(name: String, servings: Int = 2, caloriesPerServing: Double = 0, proteinG: Double = 0, carbsG: Double = 0, fatG: Double = 0, ingredientsText: String = "", instructions: String = "") {
        self.id = UUID()
        self.name = name
        self.servings = servings
        self.caloriesPerServing = caloriesPerServing
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
        self.ingredientsText = ingredientsText
        self.instructions = instructions
    }
}

// MARK: - Division 6, 9, 12, 13, 21, 25, 27, 30, 34, 47, 56: Domain Logs & Inventory

@Model
public final class LocationBookmarkRecord {
    public var id: UUID
    public var name: String
    public var latitude: Double
    public var longitude: Double
    public var elevationMeters: Double
    public var category: String
    public var notes: String
    public var createdAt: Date

    public init(name: String, latitude: Double, longitude: Double, elevationMeters: Double = 0, category: String = "Waypoint", notes: String = "") {
        self.id = UUID()
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.elevationMeters = elevationMeters
        self.category = category
        self.notes = notes
        self.createdAt = Date()
    }
}

@Model
public final class InventoryItemRecord {
    public var id: UUID
    public var domain: String // Household, Emergency, Warehouse, Equipment, Pet, Outdoor, Radio, Print
    public var name: String
    public var skuOrSerial: String
    public var quantity: Int
    public var minThreshold: Int
    public var unitCost: Double
    public var location: String
    public var expirationDate: Date?
    public var notes: String
    public var updatedAt: Date

    public init(domain: String, name: String, skuOrSerial: String = "", quantity: Int = 1, minThreshold: Int = 0, unitCost: Double = 0, location: String = "", expirationDate: Date? = nil, notes: String = "") {
        self.id = UUID()
        self.domain = domain
        self.name = name
        self.skuOrSerial = skuOrSerial
        self.quantity = quantity
        self.minThreshold = minThreshold
        self.unitCost = unitCost
        self.location = location
        self.expirationDate = expirationDate
        self.notes = notes
        self.updatedAt = Date()
    }
}

@Model
public final class DomainLogRecord {
    public var id: UUID
    public var domain: String // Incident, Vehicle, Flight, RadioQSO, Agriculture, Legal, Travel, Event, Experiment, Workout, Archive, Maritime, Outdoor, Pet, Energy, Career
    public var title: String
    public var subtitle: String
    public var numericValue: Double
    public var unit: String
    public var status: String
    public var metadataJSON: String
    public var timestamp: Date

    public init(domain: String, title: String, subtitle: String = "", numericValue: Double = 0, unit: String = "", status: String = "Logged", metadataJSON: String = "{}", timestamp: Date = Date()) {
        self.id = UUID()
        self.domain = domain
        self.title = title
        self.subtitle = subtitle
        self.numericValue = numericValue
        self.unit = unit
        self.status = status
        self.metadataJSON = metadataJSON
        self.timestamp = timestamp
    }
}

// MARK: - Division 10, 11, 39, 54: Developer Snippets & Spaced Repetition

@Model
public final class CodeSnippetRecord {
    public var id: UUID
    public var title: String
    public var language: String
    public var code: String
    public var tagsCSV: String
    public var updatedAt: Date

    public init(title: String, language: String = "Swift", code: String, tagsCSV: String = "") {
        self.id = UUID()
        self.title = title
        self.language = language
        self.code = code
        self.tagsCSV = tagsCSV
        self.updatedAt = Date()
    }
}

@Model
public final class FlashcardRecord {
    public var id: UUID
    public var deckName: String
    public var front: String
    public var back: String
    public var repetitions: Int
    public var intervalDays: Int
    public var easeFactor: Double
    public var nextReviewDate: Date

    public init(deckName: String, front: String, back: String) {
        self.id = UUID()
        self.deckName = deckName
        self.front = front
        self.back = back
        self.repetitions = 0
        self.intervalDays = 1
        self.easeFactor = 2.5
        self.nextReviewDate = Date()
    }

    /// Real SM-2 Spaced Repetition update (quality 0..5)
    public func review(quality: Int) {
        let q = max(0, min(5, quality))
        if q < 3 {
            repetitions = 0
            intervalDays = 1
        } else {
            if repetitions == 0 {
                intervalDays = 1
            } else if repetitions == 1 {
                intervalDays = 6
            } else {
                intervalDays = max(1, Int((Double(intervalDays) * easeFactor).rounded()))
            }
            repetitions += 1
        }
        let delta = 0.1 - Double(5 - q) * (0.08 + Double(5 - q) * 0.02)
        easeFactor = max(1.3, easeFactor + delta)
        nextReviewDate = Calendar.current.date(byAdding: .day, value: intervalDays, to: Date()) ?? Date()
    }
}

// MARK: - Division 20, 52: Automation Engine

@Model
public final class AutomationWorkflowRecord {
    public var id: UUID
    public var name: String
    public var summary: String
    public var triggerType: String // Manual, ScheduledLocal, AppEvent
    public var scheduleNote: String
    public var stepsJSON: String // JSON array of WorkflowStep
    public var isEnabled: Bool
    public var lastRunAt: Date?
    public var runCount: Int
    public var createdAt: Date

    public init(name: String, summary: String, triggerType: String = "Manual", scheduleNote: String = "", stepsJSON: String = "[]", isEnabled: Bool = true) {
        self.id = UUID()
        self.name = name
        self.summary = summary
        self.triggerType = triggerType
        self.scheduleNote = scheduleNote
        self.stepsJSON = stepsJSON
        self.isEnabled = isEnabled
        self.lastRunAt = nil
        self.runCount = 0
        self.createdAt = Date()
    }
}

@Model
public final class AutomationRunRecord {
    public var id: UUID
    public var workflowId: UUID
    public var workflowName: String
    public var succeeded: Bool
    public var logText: String
    public var executedAt: Date

    public init(workflowId: UUID, workflowName: String, succeeded: Bool, logText: String) {
        self.id = UUID()
        self.workflowId = workflowId
        self.workflowName = workflowName
        self.succeeded = succeeded
        self.logText = logText
        self.executedAt = Date()
    }
}

// MARK: - Division 60: Custom Module Builder

@Model
public final class CustomModuleSchemaRecord {
    public var id: UUID
    public var name: String
    public var icon: String
    public var summary: String
    public var fieldsJSON: String // JSON array of {name, type}
    public var createdAt: Date

    public init(name: String, icon: String = "square.grid.2x2.fill", summary: String = "", fieldsJSON: String = "[]") {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.summary = summary
        self.fieldsJSON = fieldsJSON
        self.createdAt = Date()
    }
}

@Model
public final class CustomModuleEntryRecord {
    public var id: UUID
    public var schemaId: UUID
    public var title: String
    public var valuesJSON: String // JSON dictionary [String: String]
    public var createdAt: Date

    public init(schemaId: UUID, title: String, valuesJSON: String = "{}") {
        self.id = UUID()
        self.schemaId = schemaId
        self.title = title
        self.valuesJSON = valuesJSON
        self.createdAt = Date()
    }
}
