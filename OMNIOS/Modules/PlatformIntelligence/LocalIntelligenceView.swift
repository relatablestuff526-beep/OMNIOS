import SwiftUI

public struct LocalIntelligenceView: View {
    @State private var textInput = "OMNIOS delivers fast, private, reliable offline productivity and science tools."
    @State private var seriesInput = "10, 13, 15, 19, 22, 27"

    public init() {}

    public var body: some View {
        let nlp = TextAnalysisEngine.analyze(textInput)
        let values = seriesInput.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
        let xs = values.indices.map { Double($0 + 1) }
        let reg = StatisticsMath.linearRegression(xs: xs, ys: values)
        let forecast = reg.map { [($0.predict(Double(values.count + 1))), ($0.predict(Double(values.count + 2))), ($0.predict(Double(values.count + 3)))] } ?? []

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Local Intelligence Framework",
                    subtitle: "100% on-device NaturalLanguage classification, entity extraction & linear trend forecasting.",
                    icon: "cpu",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 58"
                )
                DisclaimerBanner(icon: "cpu.fill", text: "Zero cloud AI APIs. All classification uses Apple's on-device NaturalLanguage framework and deterministic statistics. CoreML custom models can be loaded offline when added.", accent: OMNIOSColors.accent)
                OMNIOSCard(accent: OMNIOSColors.accent) {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("On-Device Classifier & Sentiment")
                        TextField("Enter text...", text: $textInput, axis: .vertical).lineLimit(3...6).textFieldStyle(.roundedBorder)
                        HStack(spacing: 8) {
                            OMNIOSMetricTile(label: "Language", value: nlp.languageCode, accent: OMNIOSColors.cyan)
                            OMNIOSMetricTile(label: "Sentiment", value: String(format: "%+.2f", nlp.sentimentScore), accent: nlp.sentimentScore >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                        }
                        if !nlp.entities.isEmpty {
                            Text("Detected Entities: " + nlp.entities.joined(separator: ", ")).font(OMNIOSTypography.codeSmall)
                        }
                    }
                }
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("Linear Trend Forecaster")
                        TextField("Comma-separated values", text: $seriesInput).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                        if let r = reg {
                            Text(String(format: "Slope %+.3f · Intercept %.2f · R² = %.3f", r.slope, r.intercept, r.rSquared))
                                .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                            Text("Next 3 periods: " + forecast.map { String(format: "%.1f", $0) }.joined(separator: " → "))
                                .font(OMNIOSTypography.metricSmall).foregroundStyle(OMNIOSColors.accent)
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
