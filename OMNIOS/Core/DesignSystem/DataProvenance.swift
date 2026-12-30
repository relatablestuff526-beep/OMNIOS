import SwiftUI

/// Explicitly distinguishes data provenance across the entire platform.
/// OMNIOS never presents calculated, reference, cached, or user-entered values as live external data.
public enum DataProvenance: String, CaseIterable, Identifiable, Codable {
    case live = "LIVE"
    case calculated = "CALCULATED"
    case userEntered = "USER-ENTERED"
    case reference = "REFERENCE"
    case cached = "CACHED"
    case historical = "HISTORICAL"
    case offline = "OFFLINE"

    public var id: String { rawValue }

    public var icon: String {
        switch self {
        case .live: "dot.radiowaves.left.and.right"
        case .calculated: "function"
        case .userEntered: "person.fill"
        case .reference: "book.closed.fill"
        case .cached: "archivebox.fill"
        case .historical: "clock.arrow.circlepath"
        case .offline: "wifi.slash"
        }
    }

    public var color: Color {
        switch self {
        case .live: OMNIOSColors.accent
        case .calculated: OMNIOSColors.cyan
        case .userEntered: OMNIOSColors.teal
        case .reference: OMNIOSColors.violet
        case .cached: OMNIOSColors.amber
        case .historical: OMNIOSColors.slate
        case .offline: OMNIOSColors.slate
        }
    }

    public var description: String {
        switch self {
        case .live: "Read directly from an active on-device sensor or OS API."
        case .calculated: "Computed deterministically offline from your inputs."
        case .userEntered: "Manually entered and stored locally on this device."
        case .reference: "Curated offline educational or scientific reference table."
        case .cached: "Previously stored local snapshot."
        case .historical: "Archived past observation or log entry."
        case .offline: "Operates completely without internet connectivity."
        }
    }
}

public struct ProvenanceBadge: View {
    public let provenance: DataProvenance
    public var compact: Bool = false

    public init(_ provenance: DataProvenance, compact: Bool = false) {
        self.provenance = provenance
        self.compact = compact
    }

    public var body: some View {
        HStack(spacing: OMNIOSSpacing.xs) {
            Image(systemName: provenance.icon)
                .font(.system(size: compact ? 9 : 10, weight: .bold))
            Text(provenance.rawValue)
                .font(OMNIOSTypography.eyebrow)
                .tracking(0.6)
        }
        .foregroundStyle(provenance.color)
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 3 : 4)
        .background(provenance.color.opacity(0.12), in: Capsule())
        .overlay(Capsule().stroke(provenance.color.opacity(0.28), lineWidth: OMNIOSBorders.hairline))
        .accessibilityLabel("Data source: \(provenance.rawValue.lowercased())")
    }
}

public struct DisclaimerBanner: View {
    public let icon: String
    public let text: String
    public var accent: Color = OMNIOSColors.amber

    public init(icon: String = "exclamationmark.triangle.fill", text: String, accent: Color = OMNIOSColors.amber) {
        self.icon = icon
        self.text = text
        self.accent = accent
    }

    public var body: some View {
        HStack(alignment: .top, spacing: OMNIOSSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent)
                .padding(.top, 1)
            Text(text)
                .font(OMNIOSTypography.caption)
                .foregroundStyle(OMNIOSColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(OMNIOSSpacing.md)
        .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: OMNIOSRadii.md, style: .continuous)
                .stroke(accent.opacity(0.28), lineWidth: OMNIOSBorders.hairline)
        )
    }
}
