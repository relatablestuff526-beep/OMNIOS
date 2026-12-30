import SwiftUI

// MARK: - Modern Card Surface

public struct OMNIOSCard<Content: View>: View {
    @Environment(\.omniosDensity) private var density
    public var accent: Color? = nil
    public var elevated: Bool = false
    public var padding: CGFloat? = nil
    private let content: () -> Content

    public init(
        accent: Color? = nil,
        elevated: Bool = false,
        padding: CGFloat? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.accent = accent
        self.elevated = elevated
        self.padding = padding
        self.content = content
    }

    public var body: some View {
        content()
            .padding(padding ?? density.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: OMNIOSRadii.lg, style: .continuous)
                    .fill(elevated ? OMNIOSColors.surfaceElevated : OMNIOSColors.surface)
                    .overlay {
                        if let accent {
                            RoundedRectangle(cornerRadius: OMNIOSRadii.lg, style: .continuous)
                                .fill(OMNIOSGradients.personalityWash(accent))
                        }
                    }
            }
            .overlay(
                RoundedRectangle(cornerRadius: OMNIOSRadii.lg, style: .continuous)
                    .stroke(
                        accent.map { $0.opacity(0.28) } ?? OMNIOSColors.borderSubtle,
                        lineWidth: OMNIOSBorders.hairline
                    )
            )
            .shadow(
                color: elevated ? OMNIOSShadows.card.color : Color.black.opacity(0.05),
                radius: elevated ? OMNIOSShadows.card.radius : 4,
                x: 0,
                y: elevated ? OMNIOSShadows.card.y : 2
            )
    }
}

// MARK: - Module Hero Header Panel

public struct OMNIOSModuleHeader: View {
    public let title: String
    public let subtitle: String
    public let icon: String
    public let personality: ModulePersonality
    public let provenance: DataProvenance
    public var divisionLabel: String? = nil

    public init(
        title: String,
        subtitle: String,
        icon: String,
        personality: ModulePersonality,
        provenance: DataProvenance = .offline,
        divisionLabel: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.personality = personality
        self.provenance = provenance
        self.divisionLabel = divisionLabel
    }

    public var body: some View {
        OMNIOSCard(accent: personality.accent, elevated: true) {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                HStack(alignment: .top, spacing: OMNIOSSpacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                            .fill(personality.accent.opacity(0.16))
                            .frame(width: OMNIOSIconSize.heroBadge, height: OMNIOSIconSize.heroBadge)
                        Image(systemName: icon)
                            .font(.system(size: OMNIOSIconSize.lg, weight: .semibold))
                            .foregroundStyle(personality.accent)
                    }
                    VStack(alignment: .leading, spacing: OMNIOSSpacing.xs) {
                        HStack(spacing: OMNIOSSpacing.xs) {
                            Text(divisionLabel ?? personality.headerTag)
                                .font(OMNIOSTypography.eyebrow)
                                .foregroundStyle(personality.accent)
                                .tracking(1.1)
                            ProvenanceBadge(provenance, compact: true)
                        }
                        Text(title)
                            .font(OMNIOSTypography.title2)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                        Text(subtitle)
                            .font(OMNIOSTypography.subheadline)
                            .foregroundStyle(OMNIOSColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

// MARK: - Metric Tile

public struct OMNIOSMetricTile: View {
    public let label: String
    public let value: String
    public var detail: String? = nil
    public var icon: String? = nil
    public var accent: Color = OMNIOSColors.accent

    public init(label: String, value: String, detail: String? = nil, icon: String? = nil, accent: Color = OMNIOSColors.accent) {
        self.label = label
        self.value = value
        self.detail = detail
        self.icon = icon
        self.accent = accent
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.xs) {
            HStack(spacing: OMNIOSSpacing.xs) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: OMNIOSIconSize.xs, weight: .semibold))
                        .foregroundStyle(accent)
                }
                Text(label.uppercased())
                    .font(OMNIOSTypography.eyebrow)
                    .foregroundStyle(OMNIOSColors.textTertiary)
                    .lineLimit(1)
            }
            Text(value)
                .font(OMNIOSTypography.metric)
                .foregroundStyle(OMNIOSColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if let detail, !detail.isEmpty {
                Text(detail)
                    .font(OMNIOSTypography.caption2)
                    .foregroundStyle(OMNIOSColors.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding(OMNIOSSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                .stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline)
        )
    }
}

// MARK: - Section Header

public struct OMNIOSSectionHeader: View {
    public let title: String
    public var eyebrow: String? = nil
    public var trailingTitle: String? = nil
    public var action: (() -> Void)? = nil

    public init(_ title: String, eyebrow: String? = nil, trailingTitle: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.eyebrow = eyebrow
        self.trailingTitle = trailingTitle
        self.action = action
    }

    public var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                if let eyebrow {
                    Text(eyebrow.uppercased())
                        .font(OMNIOSTypography.eyebrow)
                        .foregroundStyle(OMNIOSColors.accent)
                        .tracking(1.0)
                }
                Text(title)
                    .font(OMNIOSTypography.headline)
                    .foregroundStyle(OMNIOSColors.textPrimary)
            }
            Spacer()
            if let trailingTitle, let action {
                Button(action: action) {
                    Text(trailingTitle)
                        .font(OMNIOSTypography.caption)
                        .foregroundStyle(OMNIOSColors.accent)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Segmented Control

public struct OMNIOSSegmentedControl<T: Hashable & Identifiable>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var namespace
    public let items: [T]
    @Binding public var selection: T
    public var accent: Color = OMNIOSColors.accent
    public let titleProvider: (T) -> String

    public init(items: [T], selection: Binding<T>, accent: Color = OMNIOSColors.accent, title: @escaping (T) -> String) {
        self.items = items
        self._selection = selection
        self.accent = accent
        self.titleProvider = title
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(items) { item in
                    let isSelected = item == selection
                    Button {
                        OMNIOSHaptics.selection()
                        withAnimation(OMNIOSMotion.snappy(reduceMotion: reduceMotion)) {
                            selection = item
                        }
                    } label: {
                        Text(titleProvider(item))
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(isSelected ? OMNIOSColors.textInverse : OMNIOSColors.textSecondary)
                            .padding(.horizontal, OMNIOSSpacing.md)
                            .padding(.vertical, OMNIOSSpacing.sm)
                            .background {
                                if isSelected {
                                    Capsule()
                                        .fill(accent)
                                        .matchedGeometryEffect(id: "seg-pill", in: namespace)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
            }
            .padding(4)
            .background(OMNIOSColors.surfaceRecessed, in: Capsule())
            .overlay(Capsule().stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
        }
    }
}

// MARK: - Search Bar

public struct OMNIOSSearchBar: View {
    @Binding public var text: String
    public var placeholder: String = "Search divisions, tools, records..."
    public var onSubmit: (() -> Void)? = nil

    public init(text: Binding<String>, placeholder: String = "Search divisions, tools, records...", onSubmit: (() -> Void)? = nil) {
        self._text = text
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }

    public var body: some View {
        HStack(spacing: OMNIOSSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: OMNIOSIconSize.sm, weight: .semibold))
                .foregroundStyle(OMNIOSColors.accent)
            TextField(placeholder, text: $text)
                .font(OMNIOSTypography.body)
                .foregroundStyle(OMNIOSColors.textPrimary)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
                .onSubmit { onSubmit?() }
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(OMNIOSColors.textTertiary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, OMNIOSSpacing.md)
        .frame(minHeight: OMNIOSDimensions.searchBarHeight)
        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                .stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline)
        )
    }
}

// MARK: - Animated Buttons & Chips

public enum OMNIOSButtonStyleKind {
    case primary
    case secondary
    case destructive
    case ghost
}

public struct OMNIOSButton: View {
    public let title: String
    public var icon: String? = nil
    public var kind: OMNIOSButtonStyleKind = .primary
    public var compact: Bool = false
    public var accent: Color = OMNIOSColors.accent
    public let action: () -> Void

    public init(_ title: String, icon: String? = nil, kind: OMNIOSButtonStyleKind = .primary, compact: Bool = false, accent: Color = OMNIOSColors.accent, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.kind = kind
        self.compact = compact
        self.accent = accent
        self.action = action
    }

    public var body: some View {
        Button {
            OMNIOSHaptics.impact(.light)
            action()
        } label: {
            HStack(spacing: OMNIOSSpacing.xs) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: compact ? 13 : 15, weight: .semibold))
                }
                Text(title)
                    .font(compact ? OMNIOSTypography.caption : OMNIOSTypography.headline)
            }
            .foregroundStyle(foreground)
            .padding(.horizontal, compact ? OMNIOSSpacing.md : OMNIOSSpacing.lg)
            .frame(maxWidth: compact ? nil : .infinity)
            .frame(minHeight: compact ? OMNIOSDimensions.compactButtonHeight : OMNIOSDimensions.buttonHeight)
            .background(background, in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                    .stroke(borderColor, lineWidth: OMNIOSBorders.hairline)
            )
        }
        .buttonStyle(OMNIOSPressScaleStyle())
    }

    private var foreground: Color {
        switch kind {
        case .primary: OMNIOSColors.textInverse
        case .secondary: OMNIOSColors.textPrimary
        case .destructive: OMNIOSColors.coral
        case .ghost: accent
        }
    }

    private var background: Color {
        switch kind {
        case .primary: accent
        case .secondary: OMNIOSColors.surfaceElevated
        case .destructive: OMNIOSColors.coral.opacity(0.14)
        case .ghost: accent.opacity(0.10)
        }
    }

    private var borderColor: Color {
        switch kind {
        case .primary: accent.opacity(0.4)
        case .secondary: OMNIOSColors.borderSubtle
        case .destructive: OMNIOSColors.coral.opacity(0.35)
        case .ghost: accent.opacity(0.25)
        }
    }
}

public struct OMNIOSPressScaleStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(OMNIOSMotion.snappy(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

public struct OMNIOSActionChip: View {
    public let title: String
    public let icon: String
    public var accent: Color = OMNIOSColors.accent
    public var isSelected: Bool = false
    public let action: () -> Void

    public init(_ title: String, icon: String, accent: Color = OMNIOSColors.accent, isSelected: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.accent = accent
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button {
            OMNIOSHaptics.selection()
            action()
        } label: {
            HStack(spacing: OMNIOSSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(title)
                    .font(OMNIOSTypography.caption)
            }
            .foregroundStyle(isSelected ? OMNIOSColors.textInverse : OMNIOSColors.textPrimary)
            .padding(.horizontal, OMNIOSSpacing.md)
            .padding(.vertical, OMNIOSSpacing.sm)
            .background(isSelected ? accent : OMNIOSColors.surfaceElevated, in: Capsule())
            .overlay(Capsule().stroke(isSelected ? accent : OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline))
        }
        .buttonStyle(OMNIOSPressScaleStyle())
    }
}

// MARK: - Expandable Section

public struct OMNIOSExpandableSection<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public let title: String
    public var subtitle: String? = nil
    public var icon: String? = nil
    public var accent: Color = OMNIOSColors.accent
    @State private var isExpanded: Bool
    private let content: () -> Content

    public init(
        _ title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        accent: Color = OMNIOSColors.accent,
        initiallyExpanded: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.accent = accent
        self._isExpanded = State(initialValue: initiallyExpanded)
        self.content = content
    }

    public var body: some View {
        OMNIOSCard(padding: 0) {
            VStack(spacing: 0) {
                Button {
                    withAnimation(OMNIOSMotion.spring(reduceMotion: reduceMotion)) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: OMNIOSSpacing.md) {
                        if let icon {
                            Image(systemName: icon)
                                .foregroundStyle(accent)
                                .frame(width: 24)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(title)
                                .font(OMNIOSTypography.headline)
                                .foregroundStyle(OMNIOSColors.textPrimary)
                            if let subtitle {
                                Text(subtitle)
                                    .font(OMNIOSTypography.caption)
                                    .foregroundStyle(OMNIOSColors.textSecondary)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(OMNIOSColors.textTertiary)
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    }
                    .padding(OMNIOSSpacing.lg)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if isExpanded {
                    OMNIOSDivider()
                    VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                        content()
                    }
                    .padding(OMNIOSSpacing.lg)
                }
            }
        }
    }
}

// MARK: - Status Pill, Divider, Input Rows, Data Table, Empty / Loading / Error States

public struct OMNIOSStatusPill: View {
    public let label: String
    public var color: Color = OMNIOSColors.accent
    public var icon: String? = nil

    public init(_ label: String, color: Color = OMNIOSColors.accent, icon: String? = nil) {
        self.label = label
        self.color = color
        self.icon = icon
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
            } else {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
            }
            Text(label)
                .font(OMNIOSTypography.caption2)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.12), in: Capsule())
    }
}

public struct OMNIOSDivider: View {
    public init() {}
    public var body: some View {
        Rectangle()
            .fill(OMNIOSColors.divider)
            .frame(height: OMNIOSBorders.hairline)
    }
}

public struct OMNIOSSliderRow: View {
    public let title: String
    @Binding public var value: Double
    public let range: ClosedRange<Double>
    public var step: Double? = nil
    public var format: String = "%.1f"
    public var unit: String = ""
    public var accent: Color = OMNIOSColors.accent

    public init(_ title: String, value: Binding<Double>, in range: ClosedRange<Double>, step: Double? = nil, format: String = "%.1f", unit: String = "", accent: Color = OMNIOSColors.accent) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
        self.format = format
        self.unit = unit
        self.accent = accent
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.xs) {
            HStack {
                Text(title)
                    .font(OMNIOSTypography.subheadline)
                    .foregroundStyle(OMNIOSColors.textPrimary)
                Spacer()
                Text("\(String(format: format, value))\(unit)")
                    .font(OMNIOSTypography.metricSmall)
                    .foregroundStyle(accent)
            }
            if let step {
                Slider(value: $value, in: range, step: step)
                    .tint(accent)
            } else {
                Slider(value: $value, in: range)
                    .tint(accent)
            }
        }
    }
}

public struct OMNIOSDataTable: View {
    public let headers: [String]
    public let rows: [[String]]
    public var accent: Color = OMNIOSColors.accent

    public init(headers: [String], rows: [[String]], accent: Color = OMNIOSColors.accent) {
        self.headers = headers
        self.rows = rows
        self.accent = accent
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: OMNIOSSpacing.md) {
                    ForEach(Array(headers.enumerated()), id: \.offset) { _, header in
                        Text(header.uppercased())
                            .font(OMNIOSTypography.eyebrow)
                            .foregroundStyle(accent)
                            .frame(minWidth: 84, alignment: .leading)
                    }
                }
                .padding(.vertical, OMNIOSSpacing.sm)
                .padding(.horizontal, OMNIOSSpacing.md)
                .background(OMNIOSColors.surfaceRecessed)

                ForEach(Array(rows.enumerated()), id: \.offset) { rowIdx, row in
                    OMNIOSDivider()
                    HStack(spacing: OMNIOSSpacing.md) {
                        ForEach(Array(row.enumerated()), id: \.offset) { colIdx, cell in
                            Text(cell)
                                .font(colIdx == 0 ? OMNIOSTypography.caption : OMNIOSTypography.codeSmall)
                                .foregroundStyle(colIdx == 0 ? OMNIOSColors.textPrimary : OMNIOSColors.textSecondary)
                                .frame(minWidth: 84, alignment: .leading)
                                .lineLimit(2)
                        }
                    }
                    .padding(.vertical, OMNIOSSpacing.sm)
                    .padding(.horizontal, OMNIOSSpacing.md)
                    .background(rowIdx % 2 == 1 ? OMNIOSColors.surfaceRecessed.opacity(0.45) : Color.clear)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                    .stroke(OMNIOSColors.borderSubtle, lineWidth: OMNIOSBorders.hairline)
            )
        }
    }
}

public struct OMNIOSEmptyState: View {
    public let icon: String
    public let title: String
    public let message: String
    public var actionTitle: String? = nil
    public var action: (() -> Void)? = nil

    public init(icon: String, title: String, message: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            ZStack {
                Circle()
                    .fill(OMNIOSColors.accentSoft)
                    .frame(width: 58, height: 58)
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(OMNIOSColors.accent)
            }
            Text(title)
                .font(OMNIOSTypography.headline)
                .foregroundStyle(OMNIOSColors.textPrimary)
            Text(message)
                .font(OMNIOSTypography.subheadline)
                .foregroundStyle(OMNIOSColors.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
            if let actionTitle, let action {
                OMNIOSButton(actionTitle, icon: "plus", compact: true, action: action)
                    .padding(.top, OMNIOSSpacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, OMNIOSSpacing.xxxl)
    }
}

public struct OMNIOSLoadingView: View {
    public let message: String
    public init(_ message: String = "Processing locally...") { self.message = message }
    public var body: some View {
        HStack(spacing: OMNIOSSpacing.md) {
            ProgressView()
                .tint(OMNIOSColors.accent)
            Text(message)
                .font(OMNIOSTypography.subheadline)
                .foregroundStyle(OMNIOSColors.textSecondary)
        }
        .padding(OMNIOSSpacing.lg)
    }
}

public struct OMNIOSErrorBanner: View {
    public let message: String
    public var onDismiss: (() -> Void)? = nil

    public init(_ message: String, onDismiss: (() -> Void)? = nil) {
        self.message = message
        self.onDismiss = onDismiss
    }

    public var body: some View {
        HStack(spacing: OMNIOSSpacing.sm) {
            Image(systemName: "xmark.octagon.fill")
                .foregroundStyle(OMNIOSColors.coral)
            Text(message)
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textPrimary)
            Spacer()
            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(OMNIOSColors.textSecondary)
                }
            }
        }
        .padding(OMNIOSSpacing.md)
        .background(OMNIOSColors.coral.opacity(0.12), in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                .stroke(OMNIOSColors.coral.opacity(0.35), lineWidth: OMNIOSBorders.hairline)
        )
    }
}

public struct OMNIOSFloatingActionButton: View {
    public let icon: String
    public var label: String
    public var accent: Color = OMNIOSColors.accent
    public let action: () -> Void

    public init(icon: String, label: String, accent: Color = OMNIOSColors.accent, action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.accent = accent
        self.action = action
    }

    public var body: some View {
        Button {
            OMNIOSHaptics.impact(.medium)
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(OMNIOSColors.textInverse)
                .frame(width: 54, height: 54)
                .background(accent, in: Circle())
                .shadow(
                    color: OMNIOSShadows.floating.color,
                    radius: OMNIOSShadows.floating.radius,
                    x: 0,
                    y: 6
                )
        }
        .buttonStyle(OMNIOSPressScaleStyle())
        .accessibilityLabel(label)
    }
}

public struct OMNIOSTimelineRow: View {
    public let title: String
    public let subtitle: String
    public let timestamp: String
    public let icon: String
    public var accent: Color = OMNIOSColors.accent
    public var isLast: Bool = false

    public init(title: String, subtitle: String, timestamp: String, icon: String, accent: Color = OMNIOSColors.accent, isLast: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.timestamp = timestamp
        self.icon = icon
        self.accent = accent
        self.isLast = isLast
    }

    public var body: some View {
        HStack(alignment: .top, spacing: OMNIOSSpacing.md) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.16))
                        .frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(accent)
                }
                if !isLast {
                    Rectangle()
                        .fill(OMNIOSColors.divider)
                        .frame(width: 1.5)
                        .frame(maxHeight: .infinity)
                        .padding(.vertical, 4)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(title)
                        .font(OMNIOSTypography.subheadline.weight(.semibold))
                        .foregroundStyle(OMNIOSColors.textPrimary)
                    Spacer()
                    Text(timestamp)
                        .font(OMNIOSTypography.codeSmall)
                        .foregroundStyle(OMNIOSColors.textTertiary)
                }
                Text(subtitle)
                    .font(OMNIOSTypography.caption)
                    .foregroundStyle(OMNIOSColors.textSecondary)
            }
            .padding(.bottom, isLast ? 0 : OMNIOSSpacing.md)
        }
    }
}

public struct OMNIOSBreadcrumbBar: View {
    public let items: [String]
    public init(_ items: [String]) { self.items = items }
    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                    Text(item)
                        .font(OMNIOSTypography.caption2)
                        .foregroundStyle(idx == items.count - 1 ? OMNIOSColors.accent : OMNIOSColors.textTertiary)
                    if idx < items.count - 1 {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(OMNIOSColors.textTertiary)
                    }
                }
            }
        }
    }
}

// MARK: - Screen Wrapper with Layered Command Background

public struct OMNIOSScreen<Content: View>: View {
    public var accent: Color? = nil
    private let content: () -> Content

    public init(accent: Color? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.accent = accent
        self.content = content
    }

    public var body: some View {
        ZStack {
            OMNIOSColors.canvas.ignoresSafeArea()
            if let accent {
                VStack {
                    LinearGradient(
                        colors: [accent.opacity(0.08), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 220)
                    Spacer()
                }
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            content()
        }
    }
}
