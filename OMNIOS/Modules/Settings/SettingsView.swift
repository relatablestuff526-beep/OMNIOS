import SwiftUI
import SwiftData

public struct SettingsView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @State private var exportStatus: String? = nil
    @State private var backupPassphrase = ""
    @State private var showBackupSheet = false

    public init() {}

    public var body: some View {
        OMNIOSScreen(accent: OMNIOSColors.slate) {
            ScrollView {
                VStack(alignment: .leading, spacing: OMNIOSSpacing.section) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("SYSTEM CONFIGURATION")
                            .font(OMNIOSTypography.eyebrow)
                            .foregroundStyle(OMNIOSColors.accent)
                        Text("Settings")
                            .font(OMNIOSTypography.title1)
                            .foregroundStyle(OMNIOSColors.textPrimary)
                    }

                    // Appearance & Density
                    OMNIOSCard {
                        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                            OMNIOSSectionHeader("Interface & Density", eyebrow: "Design System")
                            Picker("Appearance", selection: Binding(
                                get: { appState.appearance },
                                set: { appState.appearance = $0 }
                            )) {
                                ForEach(OMNIOSAppearance.allCases) { mode in
                                    Text(mode.title).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)

                            Picker("Density", selection: Binding(
                                get: { appState.density },
                                set: { appState.density = $0 }
                            )) {
                                ForEach(OMNIOSDensity.allCases) { d in
                                    Text(d.title).tag(d)
                                }
                            }
                            .pickerStyle(.segmented)

                            OMNIOSButton("Customize Dashboard Widgets", icon: "rectangle.grid.2x2", kind: .secondary) {
                                appState.navigate(to: .dashboardBuilder)
                            }
                        }
                    }

                    // Security & Auto-Lock
                    OMNIOSCard(accent: OMNIOSColors.mint) {
                        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                            OMNIOSSectionHeader("Security & VaultOS", eyebrow: "Local Protection")
                            Stepper("Auto-lock: \(appState.autoLockSeconds)s", value: $appState.autoLockSeconds, in: 30...900, step: 30)
                                .onChange(of: appState.autoLockSeconds) { _, val in appState.vaultAuth.autoLockSeconds = val }
                            Stepper("Clipboard expire: \(appState.clipboardTTLSeconds)s", value: $appState.clipboardTTLSeconds, in: 15...180, step: 15)
                                .onChange(of: appState.clipboardTTLSeconds) { _, val in appState.vaultAuth.clipboardTTLSeconds = val }
                            HStack(spacing: 10) {
                                OMNIOSButton("Open VaultOS", icon: "lock.shield", kind: .ghost, compact: true) {
                                    appState.navigate(to: .securityVault)
                                }
                                OMNIOSButton("Lock Now", icon: "lock.fill", kind: .destructive, compact: true) {
                                    appState.vaultAuth.lock()
                                }
                            }
                        }
                    }

                    // Data Portability & Backups
                    OMNIOSCard {
                        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
                            OMNIOSSectionHeader("Backup & Data Portability", eyebrow: "Zero Lock-In")
                            Text("Export non-secret workspace data as JSON or seal an encrypted .omniosvault backup with PBKDF2-HMAC-SHA256 + AES-256-GCM.")
                                .font(OMNIOSTypography.caption)
                                .foregroundStyle(OMNIOSColors.textSecondary)
                            HStack(spacing: 10) {
                                OMNIOSButton("Export JSON", icon: "square.and.arrow.up", kind: .secondary, compact: true) {
                                    exportJSON()
                                }
                                OMNIOSButton("Encrypted Backup", icon: "externaldrive.badge.checkmark", compact: true) {
                                    showBackupSheet = true
                                }
                            }
                            if let exportStatus {
                                OMNIOSStatusPill(exportStatus, color: OMNIOSColors.accent, icon: "checkmark.circle.fill")
                            }
                        }
                    }

                    // Offline Attestation & Permissions
                    OMNIOSCard {
                        VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                            OMNIOSSectionHeader("Offline Guarantee", eyebrow: "Privacy")
                            Text(OfflinePolicy.statement)
                                .font(OMNIOSTypography.caption)
                                .foregroundStyle(OMNIOSColors.textSecondary)
                            HStack(spacing: 8) {
                                OMNIOSStatusPill("0 API Keys", color: OMNIOSColors.accent)
                                OMNIOSStatusPill("0 Telemetry", color: OMNIOSColors.cyan)
                                OMNIOSStatusPill("0 3rd-Party SDKs", color: OMNIOSColors.mint)
                            }
                            OMNIOSButton("Open Permission Center", icon: "switch.2", kind: .secondary) {
                                appState.navigate(to: .deviceIntegrations)
                            }
                        }
                    }

                    OMNIOSCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("OMNIOS v1.0.0 — The Everything Platform")
                                .font(OMNIOSTypography.headline)
                                .foregroundStyle(OMNIOSColors.textPrimary)
                            Text("\(DivisionCatalog.totalDivisions) Divisions Registered · SwiftUI · SwiftData · CryptoKit · iOS 17+")
                                .font(OMNIOSTypography.caption)
                                .foregroundStyle(OMNIOSColors.textSecondary)
                            Text("Local Sandbox Used: \(ByteCountFormatter.string(fromByteCount: FileManagerService.appSandboxUsageBytes(), countStyle: .file))")
                                .font(OMNIOSTypography.codeSmall)
                                .foregroundStyle(OMNIOSColors.textTertiary)
                        }
                    }

                    Spacer(minLength: 92)
                }
                .padding(.horizontal, OMNIOSSpacing.screenHorizontal)
                .padding(.top, OMNIOSSpacing.sm)
            }
            .sheet(isPresented: $showBackupSheet) {
                NavigationStack {
                    Form {
                        SecureField("Backup Passphrase (8+ chars)", text: $backupPassphrase)
                        Text("Key derivation: PBKDF2-HMAC-SHA256 (120,000 rounds) + AES-256-GCM authenticated encryption.")
                            .font(OMNIOSTypography.caption)
                            .foregroundStyle(.secondary)
                    }
                    .navigationTitle("Encrypted Backup")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showBackupSheet = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Create") {
                                createEncryptedBackup()
                                showBackupSheet = false
                            }
                            .disabled(backupPassphrase.count < 8)
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }

    private func exportJSON() {
        do {
            let data = try OMNIOSWorkspaceExport.build(from: modelContext).encodeJSON()
            let url = try FileManagerService.writeData(data, named: "omnios-workspace-export.json")
            exportStatus = "Exported \(url.lastPathComponent)"
        } catch {
            exportStatus = "Error: \(error.localizedDescription)"
        }
    }

    private func createEncryptedBackup() {
        do {
            let payload = try OMNIOSWorkspaceExport.build(from: modelContext).encodeJSON()
            let sealed = try EncryptedBackupEngine.seal(payload: payload, passphrase: backupPassphrase)
            let url = try FileManagerService.writeData(sealed, named: "omnios-backup.omniosvault")
            backupPassphrase = ""
            exportStatus = "Encrypted: \(url.lastPathComponent)"
            OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div03.security", title: "Encrypted backup created", detail: url.lastPathComponent, icon: "lock.doc.fill", provenance: .offline)
        } catch {
            exportStatus = "Backup failed: \(error.localizedDescription)"
        }
    }
}
