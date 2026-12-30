import SwiftUI
import SwiftData
import HealthKit

public enum HealthTab: String, CaseIterable, Identifiable {
    case vitals = "Wellness"
    case meds = "Meds"
    case nutrition = "Nutrition"
    case fitness = "Fitness"
    public var id: String { rawValue }
}

public struct HealthWellnessView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HealthMetricRecord.recordedAt, order: .reverse) private var metrics: [HealthMetricRecord]
    @Query private var meds: [MedicationRecord]
    @Query private var recipes: [RecipeRecord]

    @State private var tab: HealthTab
    @State private var metricKind = "HydrationML"
    @State private var metricValue = "500"
    @State private var medName = ""
    @State private var medDose = ""
    @State private var medSched = "Daily 08:00"
    @State private var hkStatus = "Optional HealthKit not connected (manual logs active)."

    // Nutrition
    @State private var recipeName = ""
    @State private var recipeCal = ""
    @State private var recipeScale: Double = 1.0
    @State private var weightKG: Double = 75
    @State private var heightCM: Double = 175
    @State private var ageYrs: Double = 30

    // Fitness
    @State private var liftWeight: Double = 185
    @State private var liftReps: Double = 5
    @State private var runDistKM: Double = 5
    @State private var runMinutes: Double = 26

    public init(initialTab: HealthTab = .vitals) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Health, Nutrition & Fitness",
                    subtitle: "Manual wellness logs, trend charts, meds, recipe macro scaler, 1RM, pace & optional HealthKit.",
                    icon: "heart.text.square.fill",
                    personality: DivisionSector.health.personality,
                    provenance: .userEntered,
                    divisionLabel: "DIV 05 · 41 · 42"
                )
                DisclaimerBanner(
                    text: "Wellness records and fitness formulas are for personal tracking only — NOT medical advice or diagnosis.",
                    accent: OMNIOSColors.teal
                )
                OMNIOSSegmentedControl(items: HealthTab.allCases, selection: $tab, accent: OMNIOSColors.teal) { $0.rawValue }
                switch tab {
                case .vitals: vitalsSection
                case .meds: medsSection
                case .nutrition: nutritionSection
                case .fitness: fitnessSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var vitalsSection: some View {
        let hydrationTotal = metrics.filter { $0.kind == "HydrationML" && Calendar.current.isDateInToday($0.recordedAt) }.reduce(0) { $0 + $1.value }
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.teal) {
                VStack(spacing: 8) {
                    Picker("Metric", selection: $metricKind) {
                        ForEach(["HydrationML", "Weight", "SleepHours", "HeartRate", "Steps", "Calories"], id: \.self) { Text($0) }
                    }.pickerStyle(.menu)
                    HStack {
                        TextField("Value", text: $metricValue).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                        OMNIOSButton("Log", compact: true, accent: OMNIOSColors.teal) {
                            guard let v = Double(metricValue) else { return }
                            let unit = metricKind == "HydrationML" ? "mL" : (metricKind == "Weight" ? "kg" : (metricKind == "SleepHours" ? "hr" : (metricKind == "HeartRate" ? "bpm" : "units")))
                            modelContext.insert(HealthMetricRecord(kind: metricKind, value: v, unit: unit))
                            try? modelContext.save()
                        }
                    }
                    HStack {
                        OMNIOSMetricTile(label: "Water Today", value: "\(Int(hydrationTotal)) mL", accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "Total Logs", value: "\(metrics.count)", accent: OMNIOSColors.teal)
                    }
                }
            }
            if metrics.count >= 2 {
                OMNIOSCard {
                    OMNIOSSectionHeader("Recent Trend")
                    OMNIOSBarChart(points: metrics.prefix(10).reversed().map { OMNIOSChartPoint(label: $0.kind.prefix(4).description, value: $0.value) }, accent: OMNIOSColors.teal)
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 6) {
                    Text(hkStatus).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                    OMNIOSButton("Check Optional HealthKit", icon: "heart.fill", kind: .secondary, compact: true) {
                        hkStatus = HKHealthStore.isHealthDataAvailable()
                            ? "HealthKit hardware is supported on this device. Authorization is opt-in and only requested on explicit sync."
                            : "HealthKit is unavailable on this device."
                    }
                }
            }
        }
    }

    private var medsSection: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: 8) {
                    TextField("Medication name", text: $medName).textFieldStyle(.roundedBorder)
                    TextField("Dosage (e.g. 10 mg)", text: $medDose).textFieldStyle(.roundedBorder)
                    TextField("Schedule", text: $medSched).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Add Medication", icon: "pills.fill", accent: OMNIOSColors.teal) {
                        guard !medName.isEmpty else { return }
                        modelContext.insert(MedicationRecord(name: medName, dosage: medDose, schedule: medSched))
                        medName = ""; medDose = ""
                        try? modelContext.save()
                    }
                }
            }
            ForEach(meds) { m in
                OMNIOSCard(padding: 12) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(m.name).font(OMNIOSTypography.headline)
                            Text("\(m.dosage) · \(m.schedule)").font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        }
                        Spacer()
                        Button("Remove", role: .destructive) { modelContext.delete(m); try? modelContext.save() }
                            .font(OMNIOSTypography.caption)
                    }
                }
            }
        }
    }

    private var nutritionSection: some View {
        let bmr = 10 * weightKG + 6.25 * heightCM - 5 * ageYrs + 5
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.teal) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Mifflin-St Jeor BMR Estimate")
                    OMNIOSSliderRow("Weight", value: $weightKG, in: 35...180, format: "%.0f", unit: " kg", accent: OMNIOSColors.teal)
                    OMNIOSSliderRow("Height", value: $heightCM, in: 130...220, format: "%.0f", unit: " cm", accent: OMNIOSColors.teal)
                    OMNIOSSliderRow("Age", value: $ageYrs, in: 16...95, step: 1, format: "%.0f", unit: " yr", accent: OMNIOSColors.teal)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "BMR (Est)", value: "\(Int(bmr)) kcal", accent: OMNIOSColors.teal)
                        OMNIOSMetricTile(label: "Mod TDEE", value: "\(Int(bmr * 1.55)) kcal", accent: OMNIOSColors.accent)
                    }
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Recipe Library & Scaler")
                    TextField("Recipe name", text: $recipeName).textFieldStyle(.roundedBorder)
                    TextField("Calories per serving", text: $recipeCal).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    OMNIOSSliderRow("Serving Multiplier", value: $recipeScale, in: 0.5...6, step: 0.5, format: "%.1f", unit: "×", accent: OMNIOSColors.teal)
                    OMNIOSButton("Save Recipe", compact: true, accent: OMNIOSColors.teal) {
                        guard !recipeName.isEmpty else { return }
                        modelContext.insert(RecipeRecord(name: recipeName, caloriesPerServing: Double(recipeCal) ?? 0))
                        recipeName = ""; recipeCal = ""
                        try? modelContext.save()
                    }
                    ForEach(recipes) { r in
                        HStack {
                            Text(r.name).font(OMNIOSTypography.subheadline)
                            Spacer()
                            Text("\(Int(r.caloriesPerServing * recipeScale)) kcal (\(String(format: "%.1f×", recipeScale)))").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.teal)
                        }
                    }
                }
            }
        }
    }

    private var fitnessSection: some View {
        let epley1RM = liftWeight * (1.0 + liftReps / 30.0)
        let paceMinPerKM = runDistKM > 0 ? runMinutes / runDistKM : 0
        let maxHR = 220.0 - ageYrs
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("1RM Strength Estimator (Epley)")
                    OMNIOSSliderRow("Weight", value: $liftWeight, in: 20...600, step: 5, format: "%.0f", unit: " lb")
                    OMNIOSSliderRow("Reps", value: $liftReps, in: 1...15, step: 1, format: "%.0f", unit: "")
                    OMNIOSMetricTile(label: "Estimated 1RM", value: String(format: "%.0f lb", epley1RM), detail: "80% = \(Int(epley1RM * 0.8)) lb", accent: OMNIOSColors.accent)
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Running Pace & HR Zones")
                    OMNIOSSliderRow("Distance", value: $runDistKM, in: 1...42.2, step: 0.5, format: "%.1f", unit: " km", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Time", value: $runMinutes, in: 5...300, step: 1, format: "%.0f", unit: " min", accent: OMNIOSColors.cyan)
                    OMNIOSDataTable(
                        headers: ["Metric", "Value"],
                        rows: [
                            ["Pace / km", String(format: "%d:%02d /km", Int(paceMinPerKM), Int((paceMinPerKM.truncatingRemainder(dividingBy: 1)) * 60))],
                            ["Speed", String(format: "%.2f km/h", runMinutes > 0 ? runDistKM / (runMinutes / 60) : 0)],
                            ["Zone 2 (60–70% HR)", "\(Int(maxHR * 0.6))–\(Int(maxHR * 0.7)) bpm"],
                            ["Zone 4 (80–90% HR)", "\(Int(maxHR * 0.8))–\(Int(maxHR * 0.9)) bpm"]
                        ],
                        accent: OMNIOSColors.teal
                    )
                }
            }
        }
    }
}
