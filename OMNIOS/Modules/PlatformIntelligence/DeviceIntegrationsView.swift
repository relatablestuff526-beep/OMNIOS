import SwiftUI

public struct DeviceIntegrationsView: View {
    @State private var entries: [PermissionStatusEntry] = []

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Device Integration Center",
                    subtitle: "Lazy, transparent permission statuses for Apple native frameworks. Nothing prompts at launch.",
                    icon: "switch.2",
                    personality: DivisionSector.intelligence.personality,
                    provenance: .live,
                    divisionLabel: "DIV 59"
                )
                ForEach(entries) { entry in
                    OMNIOSCard(padding: 12) {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: entry.icon)
                                .font(.title3)
                                .foregroundStyle(entry.isGranted ? OMNIOSColors.accent : OMNIOSColors.textSecondary)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 3) {
                                HStack {
                                    Text(entry.name).font(OMNIOSTypography.subheadline.weight(.semibold))
                                    Spacer()
                                    OMNIOSStatusPill(entry.statusText, color: entry.isGranted ? OMNIOSColors.accent : OMNIOSColors.slate)
                                }
                                Text(entry.note).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textSecondary)
                            }
                        }
                    }
                }
                HStack(spacing: 8) {
                    OMNIOSButton("Refresh Statuses", icon: "arrow.clockwise", compact: true) {
                        Task { entries = await PermissionCenter.inspectAll() }
                    }
                    OMNIOSButton("Request Notifications", icon: "bell", kind: .secondary, compact: true) {
                        Task { _ = await NotificationService.requestPermission(); entries = await PermissionCenter.inspectAll() }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
        .task { entries = await PermissionCenter.inspectAll() }
    }
}
