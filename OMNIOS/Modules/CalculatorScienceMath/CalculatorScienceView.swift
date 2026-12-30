import SwiftUI

public enum CalcSciTab: String, CaseIterable, Identifiable {
    case scientific = "Calc"
    case units = "Units"
    case math = "Math/Graph"
    case electronics = "Electronics"
    case chemistry = "Chem/118"
    case physics = "Constants"
    case dataLab = "Data Lab"
    case simulation = "Sim Lab"
    public var id: String { rawValue }
}

public struct CalculatorScienceView: View {
    @State private var tab: CalcSciTab

    // Scientific Expr
    @State private var expr = "sqrt(144) + sin(30) * 10"
    @State private var useDegrees = true
    @State private var evalResult = "17"
    @State private var evalError: String? = nil

    // Unit Converter
    @State private var unitCat: UnitCategory = .length
    @State private var unitInput = "1"
    @State private var fromIndex = 0
    @State private var toIndex = 1

    // Graph / Quadratic
    @State private var graphFormula = "sin(x) * exp(-0.1 * abs(x))"
    @State private var quadA: Double = 1
    @State private var quadB: Double = -5
    @State private var quadC: Double = 6

    // Electronics
    @State private var voltage: Double = 12
    @State private var resistance: Double = 220
    @State private var band1 = 1 // Brown
    @State private var band2 = 0 // Black
    @State private var multBand = 2 // Red (x100)
    @State private var batteryMah: Double = 5000
    @State private var loadMa: Double = 250

    // Chemistry
    @State private var chemFormula = "C6H12O6"
    @State private var elementQuery = ""
    @State private var c1: Double = 1.0
    @State private var v1: Double = 50
    @State private var c2: Double = 0.25

    // Data Lab
    @State private var csvData = "x,y\n1,2.1\n2,3.9\n3,6.2\n4,7.8\n5,10.3"

    // Simulation
    @State private var projVel: Double = 28
    @State private var projAngle: Double = 45
    @State private var mcSamples: Double = 2000
    @State private var mcPiEstimate: Double? = nil

    public init(initialTab: CalcSciTab = .scientific) {
        self._tab = State(initialValue: initialTab)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Calculators, Science & STEM",
                    subtitle: "AST expression solver, 18 unit categories, graphing, electronics, 118-element Periodic Table, regression & simulations.",
                    icon: "atom",
                    personality: DivisionSector.scienceMath.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 08 · 18 · 29 · 32 · 35 · 45 · 46"
                )
                OMNIOSSegmentedControl(items: CalcSciTab.allCases, selection: $tab, accent: OMNIOSColors.violet) { $0.rawValue }
                switch tab {
                case .scientific: scientificSection
                case .units: unitSection
                case .math: mathGraphSection
                case .electronics: electronicsSection
                case .chemistry: chemistrySection
                case .physics: constantsSection
                case .dataLab: dataLabSection
                case .simulation: simulationSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var scientificSection: some View {
        OMNIOSCard(accent: OMNIOSColors.violet) {
            VStack(alignment: .leading, spacing: 10) {
                OMNIOSSectionHeader("Scientific Expression Evaluator", eyebrow: "Shunting-Yard AST")
                TextField("Expression (sin, cos, sqrt, ln, ^, pi, e)", text: $expr)
                    .font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                Toggle("Degrees Mode (off = Radians)", isOn: $useDegrees).tint(OMNIOSColors.violet)
                if let err = evalError {
                    OMNIOSErrorBanner(err)
                } else {
                    Text("= \(evalResult)").font(.system(size: 32, weight: .bold, design: .monospaced)).foregroundStyle(OMNIOSColors.accent)
                }
                OMNIOSButton("Evaluate", icon: "equal", accent: OMNIOSColors.violet) {
                    do {
                        let v = try ExpressionEvaluator.evaluate(expr, degrees: useDegrees)
                        evalResult = String(format: "%.10g", v)
                        evalError = nil
                    } catch {
                        evalError = error.localizedDescription
                    }
                }
            }
        }
    }

    private var unitSection: some View {
        let list = unitCat.units
        let fIdx = min(fromIndex, max(0, list.count - 1))
        let tIdx = min(toIndex, max(0, list.count - 1))
        let inputVal = Double(unitInput) ?? 0
        let converted = unitCat.convert(inputVal, from: list[fIdx], to: list[tIdx])

        return OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(spacing: 10) {
                OMNIOSSectionHeader("18-Category Unit Converter")
                Picker("Category", selection: $unitCat) {
                    ForEach(UnitCategory.allCases) { Text($0.rawValue).tag($0) }
                }.onChange(of: unitCat) { _, _ in fromIndex = 0; toIndex = min(1, unitCat.units.count - 1) }
                TextField("Value", text: $unitInput).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder)
                HStack {
                    Picker("From", selection: $fromIndex) {
                        ForEach(Array(list.enumerated()), id: \.offset) { Text("\($0.element.name) (\($0.element.symbol))").tag($0.offset) }
                    }
                    Picker("To", selection: $toIndex) {
                        ForEach(Array(list.enumerated()), id: \.offset) { Text("\($0.element.name) (\($0.element.symbol))").tag($0.offset) }
                    }
                }
                OMNIOSMetricTile(label: "Result", value: "\(String(format: "%.8g", converted)) \(list[tIdx].symbol)", accent: OMNIOSColors.cyan)
            }
        }
    }

    private var mathGraphSection: some View {
        let pts: [OMNIOSXYPoint] = stride(from: -10.0, through: 10.0, by: 0.25).compactMap { x in
            guard let y = try? ExpressionEvaluator.evaluate(graphFormula, x: x, degrees: false), y.isFinite, abs(y) < 1e4 else { return nil }
            return OMNIOSXYPoint(x: x, y: y, series: "f(x)")
        }
        let disc = quadB * quadB - 4 * quadA * quadC
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.violet) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Function Plotter f(x)", eyebrow: "Div 08 · 45")
                    TextField("f(x) =", text: $graphFormula).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                    OMNIOSXYChart(points: pts, accent: OMNIOSColors.violet, height: 190)
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Quadratic Solver (ax² + bx + c = 0)")
                    OMNIOSSliderRow("a", value: $quadA, in: -10...10, step: 0.5, accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("b", value: $quadB, in: -20...20, step: 0.5, accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("c", value: $quadC, in: -20...20, step: 0.5, accent: OMNIOSColors.cyan)
                    if quadA == 0 {
                        Text("Linear root x = \(-quadC / max(quadB, 0.0001))").font(OMNIOSTypography.codeSmall)
                    } else if disc >= 0 {
                        let r1 = (-quadB + sqrt(disc)) / (2 * quadA)
                        let r2 = (-quadB - sqrt(disc)) / (2 * quadA)
                        Text(String(format: "Real roots: x₁ = %.4f, x₂ = %.4f (Δ = %.2f)", r1, r2, disc)).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                    } else {
                        let real = -quadB / (2 * quadA)
                        let imag = sqrt(-disc) / (2 * quadA)
                        Text(String(format: "Complex roots: %.3f ± %.3fi", real, abs(imag))).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.amber)
                    }
                }
            }
        }
    }

    private var electronicsSection: some View {
        let colors = ["Black", "Brown", "Red", "Orange", "Yellow", "Green", "Blue", "Violet", "Gray", "White"]
        let currentMA = (voltage / max(0.1, resistance)) * 1000.0
        let watts = (voltage * voltage) / max(0.1, resistance)
        let rVal = Double(band1 * 10 + band2) * pow(10.0, Double(multBand))
        let battHours = loadMa > 0 ? (batteryMah * 0.85) / loadMa : 0
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.violet) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Ohm's Law & Power", eyebrow: "Div 32")
                    OMNIOSSliderRow("Voltage", value: $voltage, in: 1...48, step: 0.5, unit: " V", accent: OMNIOSColors.violet)
                    OMNIOSSliderRow("Resistance", value: $resistance, in: 1...10000, step: 10, format: "%.0f", unit: " Ω", accent: OMNIOSColors.violet)
                    HStack(spacing: 8) {
                        OMNIOSMetricTile(label: "Current", value: String(format: "%.1f mA", currentMA), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "Power", value: String(format: "%.3f W", watts), accent: OMNIOSColors.amber)
                    }
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("4-Band Resistor Color Decoder")
                    Picker("Band 1", selection: $band1) { ForEach(0..<10, id: \.self) { Text(colors[$0]).tag($0) } }
                    Picker("Band 2", selection: $band2) { ForEach(0..<10, id: \.self) { Text(colors[$0]).tag($0) } }
                    Picker("Multiplier", selection: $multBand) { ForEach(0..<7, id: \.self) { Text("×10^\($0) (\(colors[$0]))").tag($0) } }
                    Text(rVal >= 1000 ? String(format: "Resistance: %.2f kΩ ±5%%", rVal / 1000) : String(format: "Resistance: %.0f Ω ±5%%", rVal))
                        .font(OMNIOSTypography.metric).foregroundStyle(OMNIOSColors.accent)
                    OMNIOSDivider()
                    OMNIOSSectionHeader("Battery Runtime (85% derated)")
                    OMNIOSSliderRow("Capacity", value: $batteryMah, in: 500...30000, step: 500, format: "%.0f", unit: " mAh")
                    OMNIOSSliderRow("Load Draw", value: $loadMa, in: 10...3000, step: 10, format: "%.0f", unit: " mA")
                    Text(String(format: "Estimated Runtime: %.1f hours", battHours)).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                }
            }
        }
    }

    private var chemistrySection: some View {
        let massRes = ChemistryMath.molarMass(formula: chemFormula)
        let filteredEls = ReferenceLibrary.elements.filter {
            elementQuery.isEmpty || $0.name.localizedCaseInsensitiveContains(elementQuery) || $0.symbol.localizedCaseInsensitiveContains(elementQuery) || "\($0.atomicNumber)" == elementQuery
        }
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.accent) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Molar Mass Formula Parser", eyebrow: "Div 46")
                    TextField("e.g. H2O, Ca(OH)2, C6H12O6", text: $chemFormula).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                    if let err = massRes.error {
                        OMNIOSErrorBanner(err)
                    } else {
                        Text(String(format: "%.3f g/mol", massRes.mass)).font(OMNIOSTypography.metricHero).foregroundStyle(OMNIOSColors.accent)
                        Text(massRes.breakdown.map { "\($0.0)×\($0.1) = \(String(format: "%.2f", $0.2))" }.joined(separator: "  ·  "))
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                    OMNIOSDivider()
                    OMNIOSSectionHeader("Dilution C₁V₁ = C₂V₂")
                    OMNIOSSliderRow("C₁", value: $c1, in: 0.1...10, step: 0.1, format: "%.1f", unit: " M")
                    OMNIOSSliderRow("V₁", value: $v1, in: 1...500, format: "%.0f", unit: " mL")
                    OMNIOSSliderRow("C₂", value: $c2, in: 0.05...5, step: 0.05, format: "%.2f", unit: " M")
                    Text(String(format: "Required Final Volume V₂ = %.1f mL", (c1 * v1) / max(0.01, c2))).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Periodic Table (118 Elements)", eyebrow: "IUPAC Ref")
                    OMNIOSSearchBar(text: $elementQuery, placeholder: "Search symbol, name, or atomic #...")
                    OMNIOSDataTable(
                        headers: ["#", "Sym", "Element", "Mass", "Group"],
                        rows: filteredEls.prefix(30).map { ["\($0.atomicNumber)", $0.symbol, $0.name, String(format: "%.3f", $0.atomicMass), $0.category] },
                        accent: OMNIOSColors.violet
                    )
                }
            }
        }
    }

    private var constantsSection: some View {
        OMNIOSCard(accent: OMNIOSColors.violet) {
            OMNIOSSectionHeader("SI & Physical Constants", eyebrow: "CODATA Reference")
            OMNIOSDataTable(
                headers: ["Constant", "Symbol", "Value"],
                rows: ReferenceLibrary.physicalConstants.map { [$0.name, $0.symbol, $0.value] },
                accent: OMNIOSColors.violet
            )
        }
    }

    private var dataLabSection: some View {
        let rows = ReportingEngine.parseCSV(csvData).dropFirst()
        let pairs: [(Double, Double)] = rows.compactMap { r in
            guard r.count >= 2, let x = Double(r[0].trimmingCharacters(in: .whitespaces)), let y = Double(r[1].trimmingCharacters(in: .whitespaces)) else { return nil }
            return (x, y)
        }
        let ys = pairs.map(\.1)
        let stats = StatisticsMath.describe(ys)
        let reg = StatisticsMath.linearRegression(xs: pairs.map(\.0), ys: ys)

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("CSV Regression & Stats Lab", eyebrow: "Div 29")
                    TextField("x,y CSV", text: $csvData, axis: .vertical).lineLimit(4...8).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                    if let s = stats {
                        Text(String(format: "n=%d · μ=%.3f · med=%.3f · σ=%.3f", s.count, s.mean, s.median, s.stdDev))
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                    }
                    if let r = reg {
                        Text(String(format: "y = %.4fx + %.4f   (R² = %.4f)", r.slope, r.intercept, r.rSquared))
                            .font(OMNIOSTypography.metricSmall).foregroundStyle(OMNIOSColors.accent)
                    }
                    OMNIOSXYChart(points: pairs.map { OMNIOSXYPoint(x: $0.0, y: $0.1, series: "Data") }, accent: OMNIOSColors.cyan, height: 180, showPoints: true)
                }
            }
        }
    }

    private var simulationSection: some View {
        let rad = projAngle * .pi / 180.0
        let vx = projVel * cos(rad), vy = projVel * sin(rad)
        let g = 9.80665
        let tFlight = max(0.01, 2.0 * vy / g)
        let pts = stride(from: 0.0, through: tFlight, by: tFlight / 30.0).map { t in
            OMNIOSXYPoint(x: vx * t, y: max(0, vy * t - 0.5 * g * t * t), series: "Trajectory")
        }
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.violet) {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Projectile Motion Simulation", eyebrow: "Div 35")
                    OMNIOSSliderRow("Velocity", value: $projVel, in: 5...100, format: "%.0f", unit: " m/s", accent: OMNIOSColors.violet)
                    OMNIOSSliderRow("Launch Angle", value: $projAngle, in: 5...85, format: "%.0f", unit: "°", accent: OMNIOSColors.violet)
                    OMNIOSXYChart(points: pts, accent: OMNIOSColors.violet, height: 170)
                    Text(String(format: "Range: %.1f m · Max Height: %.1f m · Flight: %.2f s", vx * tFlight, (vy * vy) / (2 * g), tFlight))
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                }
            }
            OMNIOSCard {
                VStack(spacing: 8) {
                    OMNIOSSectionHeader("Monte Carlo π Estimator")
                    OMNIOSSliderRow("Samples", value: $mcSamples, in: 500...25000, step: 500, format: "%.0f", unit: "")
                    OMNIOSButton("Run Sampling", icon: "dice.fill", compact: true) {
                        var inside = 0
                        let n = Int(mcSamples)
                        for _ in 0..<n {
                            let x = Double.random(in: 0...1), y = Double.random(in: 0...1)
                            if x*x + y*y <= 1.0 { inside += 1 }
                        }
                        mcPiEstimate = 4.0 * Double(inside) / Double(n)
                    }
                    if let est = mcPiEstimate {
                        Text(String(format: "π ≈ %.5f (error %.5f)", est, abs(est - Double.pi))).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                    }
                }
            }
        }
    }
}
