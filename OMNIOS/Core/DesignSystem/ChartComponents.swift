import SwiftUI
import Charts

public struct OMNIOSChartPoint: Identifiable {
    public let id = UUID()
    public let label: String
    public let value: Double
    public let series: String

    public init(label: String, value: Double, series: String = "Value") {
        self.label = label
        self.value = value
        self.series = series
    }
}

public struct OMNIOSXYPoint: Identifiable {
    public let id = UUID()
    public let x: Double
    public let y: Double
    public let series: String

    public init(x: Double, y: Double, series: String = "f(x)") {
        self.x = x
        self.y = y
        self.series = series
    }
}

public struct OMNIOSBarChart: View {
    public let points: [OMNIOSChartPoint]
    public var accent: Color = OMNIOSColors.accent
    public var height: CGFloat = 170

    public init(points: [OMNIOSChartPoint], accent: Color = OMNIOSColors.accent, height: CGFloat = 170) {
        self.points = points
        self.accent = accent
        self.height = height
    }

    public var body: some View {
        if points.isEmpty {
            Text("No local data recorded yet.")
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textTertiary)
                .frame(maxWidth: .infinity, minHeight: height * 0.6)
        } else {
            Chart(points) { point in
                BarMark(
                    x: .value("Label", point.label),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(accent.gradient)
                .cornerRadius(OMNIOSRadii.xs)
            }
            .chartYAxis {
                AxisMarks(position: .leading) {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
                        .foregroundStyle(OMNIOSColors.borderSubtle)
                    AxisValueLabel()
                        .font(OMNIOSTypography.caption2)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                }
            }
            .chartXAxis {
                AxisMarks {
                    AxisValueLabel()
                        .font(OMNIOSTypography.caption2)
                        .foregroundStyle(OMNIOSColors.textSecondary)
                }
            }
            .frame(height: height)
        }
    }
}

public struct OMNIOSAreaChart: View {
    public let points: [OMNIOSChartPoint]
    public var accent: Color = OMNIOSColors.accent
    public var height: CGFloat = 170

    public init(points: [OMNIOSChartPoint], accent: Color = OMNIOSColors.accent, height: CGFloat = 170) {
        self.points = points
        self.accent = accent
        self.height = height
    }

    public var body: some View {
        if points.isEmpty {
            Text("No local series data yet.")
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textTertiary)
                .frame(maxWidth: .infinity, minHeight: height * 0.6)
        } else {
            Chart(points) { point in
                AreaMark(
                    x: .value("Label", point.label),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [accent.opacity(0.32), accent.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value("Label", point.label),
                    y: .value("Value", point.value)
                )
                .foregroundStyle(accent)
                .lineStyle(StrokeStyle(lineWidth: 2))
                .interpolationMethod(.catmullRom)
            }
            .chartYAxis {
                AxisMarks(position: .leading) {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 3]))
                        .foregroundStyle(OMNIOSColors.borderSubtle)
                    AxisValueLabel()
                        .font(OMNIOSTypography.caption2)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                }
            }
            .frame(height: height)
        }
    }
}

public struct OMNIOSDonutChart: View {
    public let segments: [OMNIOSChartPoint]
    public var height: CGFloat = 180

    public init(segments: [OMNIOSChartPoint], height: CGFloat = 180) {
        self.segments = segments.filter { $0.value > 0 }
        self.height = height
    }

    public var body: some View {
        if segments.isEmpty {
            Text("Add records to visualize breakdown.")
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textTertiary)
                .frame(maxWidth: .infinity, minHeight: height * 0.6)
        } else {
            Chart(segments) { seg in
                SectorMark(
                    angle: .value("Value", seg.value),
                    innerRadius: .ratio(0.62),
                    angularInset: 1.5
                )
                .cornerRadius(4)
                .foregroundStyle(by: .value("Category", seg.label))
            }
            .chartLegend(position: .bottom, spacing: 8)
            .frame(height: height)
        }
    }
}

public struct OMNIOSXYChart: View {
    public let points: [OMNIOSXYPoint]
    public var accent: Color = OMNIOSColors.cyan
    public var height: CGFloat = 200
    public var showPoints: Bool = false

    public init(points: [OMNIOSXYPoint], accent: Color = OMNIOSColors.cyan, height: CGFloat = 200, showPoints: Bool = false) {
        self.points = points
        self.accent = accent
        self.height = height
        self.showPoints = showPoints
    }

    public var body: some View {
        if points.isEmpty {
            Text("Enter parameters to plot data.")
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textTertiary)
                .frame(maxWidth: .infinity, minHeight: height * 0.6)
        } else {
            Chart(points) { pt in
                if showPoints {
                    PointMark(
                        x: .value("X", pt.x),
                        y: .value("Y", pt.y)
                    )
                    .foregroundStyle(by: .value("Series", pt.series))
                    .symbolSize(24)
                } else {
                    LineMark(
                        x: .value("X", pt.x),
                        y: .value("Y", pt.y)
                    )
                    .foregroundStyle(by: .value("Series", pt.series))
                    .lineStyle(StrokeStyle(lineWidth: 2))
                }
            }
            .chartForegroundStyleScale(range: [accent, OMNIOSColors.amber, OMNIOSColors.violet, OMNIOSColors.accent])
            .frame(height: height)
        }
    }
}

public struct OMNIOSProgressRing: View {
    public let progress: Double
    public var size: CGFloat = 64
    public var lineWidth: CGFloat = 7
    public var accent: Color = OMNIOSColors.accent
    public var centerText: String? = nil

    public init(progress: Double, size: CGFloat = 64, lineWidth: CGFloat = 7, accent: Color = OMNIOSColors.accent, centerText: String? = nil) {
        self.progress = min(max(progress, 0), 1)
        self.size = size
        self.lineWidth = lineWidth
        self.accent = accent
        self.centerText = centerText
    }

    public var body: some View {
        ZStack {
            Circle()
                .stroke(OMNIOSColors.surfaceRecessed, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(accent, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if let centerText {
                Text(centerText)
                    .font(OMNIOSTypography.metricSmall)
                    .foregroundStyle(OMNIOSColors.textPrimary)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .accessibilityValue("\(Int(progress * 100)) percent")
    }
}
