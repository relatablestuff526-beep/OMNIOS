import SwiftUI

public struct DesignCreativeView: View {
    @State private var hexA = "#16D997"
    @State private var hexB = "#090C10"
    @State private var widthPx: Double = 1920
    @State private var heightPx: Double = 1080
    @State private var baseTypePT: Double = 16
    @State private var ratioScale: Double = 1.25

    public init() {}

    private func gcd(_ a: Int, _ b: Int) -> Int { b == 0 ? a : gcd(b, a % b) }

    public var body: some View {
        let ratio = ColorContrastMath.contrastRatio(hexA: hexA, hexB: hexB) ?? 1.0
        let w = max(1, Int(widthPx)), h = max(1, Int(heightPx))
        let g = gcd(w, h)

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Design & Creative Lab",
                    subtitle: "WCAG 2.1 contrast checker, gradient preview, SwiftUI token snippet, aspect ratios & type scale.",
                    icon: "paintpalette.fill",
                    personality: DivisionSector.operations.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 44"
                )
                OMNIOSCard(accent: OMNIOSColors.accent) {
                    VStack(alignment: .leading, spacing: 10) {
                        OMNIOSSectionHeader("WCAG 2.1 Contrast Checker")
                        HStack {
                            TextField("FG Hex", text: $hexA).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                            TextField("BG Hex", text: $hexB).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                        }
                        HStack(spacing: 8) {
                            OMNIOSMetricTile(label: "Ratio", value: String(format: "%.2f : 1", ratio), accent: ratio >= 4.5 ? OMNIOSColors.accent : OMNIOSColors.coral)
                            OMNIOSMetricTile(label: "AA Normal", value: ratio >= 4.5 ? "PASS" : "FAIL", detail: "AAA: \(ratio >= 7.0 ? "PASS" : "FAIL")", accent: ratio >= 4.5 ? OMNIOSColors.accent : OMNIOSColors.amber)
                        }
                    }
                }
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("Aspect Ratio & Modular Type Scale")
                        OMNIOSSliderRow("Width", value: $widthPx, in: 320...3840, step: 10, format: "%.0f", unit: " px")
                        OMNIOSSliderRow("Height", value: $heightPx, in: 240...2160, step: 10, format: "%.0f", unit: " px")
                        Text("Simplified Ratio: \(w / g) : \(h / g)").font(OMNIOSTypography.code).foregroundStyle(OMNIOSColors.cyan)
                        OMNIOSDivider()
                        OMNIOSSliderRow("Base Font", value: $baseTypePT, in: 12...24, step: 1, format: "%.0f", unit: " pt")
                        OMNIOSSliderRow("Scale Ratio", value: $ratioScale, in: 1.125...1.618, step: 0.025, format: "%.3f", unit: "")
                        OMNIOSDataTable(
                            headers: ["Step", "Size (pt)"],
                            rows: (-1...4).map { n in ["h\(max(0, 4 - n))", String(format: "%.1f pt", baseTypePT * pow(ratioScale, Double(n)))] },
                            accent: OMNIOSColors.violet
                        )
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
