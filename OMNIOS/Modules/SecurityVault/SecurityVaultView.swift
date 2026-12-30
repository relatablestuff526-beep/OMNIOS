import SwiftUI
import SwiftData
import CryptoKit

public enum VaultTab: String, CaseIterable, Identifiable {
    case vault = "Vault"
    case totp = "Authenticator"
    case generator = "Generator"
    case crypto = "Crypto Lab"
    case audit = "Audit"
    public var id: String { rawValue }
}

public struct SecurityVaultView: View {
    @EnvironmentObject private var appState: OMNIOSAppState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \VaultItemRecord.updatedAt, order: .reverse) private var items: [VaultItemRecord]
    @Query(sort: \OTPAccountRecord.createdAt, order: .reverse) private var otpAccounts: [OTPAccountRecord]

    @State private var tab: VaultTab = .vault
    @State private var showAddItem = false
    @State private var newKind = "Password"
    @State private var newTitle = ""
    @State private var newUserHint = ""
    @State private var newSecret = ""
    @State private var revealedIDs: Set<UUID> = []
    @State private var statusBanner: String? = nil

    // OTP
    @State private var otpIssuer = ""
    @State private var otpAccount = ""
    @State private var otpSecret = ""
    @State private var otpURI = ""
    @State private var now = Date()

    // Generator
    @State private var genLength: Double = 20
    @State private var genSymbols = true
    @State private var genOutput = ""
    @State private var passphraseOutput = ""
    @State private var pinOutput = ""
    @State private var recoveryCodes: [String] = []

    // Crypto Lab
    @State private var cryptoInput = "OMNIOS local-first verification payload"
    @State private var cryptoKey = "shared-secret-key"
    @State private var hashAlgo: CryptoEngine.HashAlgorithm = .sha256
    @State private var encryptedHex = ""
    @State private var decryptedText = ""
    @State private var edKeys: (privateKeyHex: String, publicKeyHex: String)? = nil
    @State private var edSigHex = ""
    @State private var edVerifyResult: Bool? = nil

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "VaultOS Security Center",
                    subtitle: "AES-256-GCM encrypted local vault, Keychain master key, TOTP/HOTP, CSPRNG generator & Crypto Lab.",
                    icon: "lock.shield.fill",
                    personality: DivisionSector.security.personality,
                    provenance: .offline,
                    divisionLabel: "DIV 03"
                )

                if !appState.vaultAuth.isUnlocked {
                    lockedGate
                } else {
                    HStack {
                        OMNIOSStatusPill("Vault Unlocked (Keychain AES-256-GCM)", color: OMNIOSColors.mint, icon: "lock.open.fill")
                        Spacer()
                        Button("Lock") { appState.vaultAuth.lock(); revealedIDs.removeAll() }
                            .font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.coral)
                    }
                    if let statusBanner {
                        OMNIOSStatusPill(statusBanner, color: OMNIOSColors.cyan, icon: "checkmark.circle")
                    }

                    OMNIOSSegmentedControl(items: VaultTab.allCases, selection: $tab, accent: OMNIOSColors.mint) { $0.rawValue }

                    switch tab {
                    case .vault: vaultList
                    case .totp: totpSection
                    case .generator: generatorSection
                    case .crypto: cryptoLabSection
                    case .audit: auditSection
                    }
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
        .onReceive(timer) { d in
            now = d
            appState.vaultAuth.enforceAutoLockIfExpired()
        }
        .sheet(isPresented: $showAddItem) {
            addItemSheet
        }
    }

    private var lockedGate: some View {
        OMNIOSCard(accent: OMNIOSColors.mint, elevated: true) {
            VStack(spacing: OMNIOSSpacing.lg) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(OMNIOSColors.mint)
                Text("VaultOS Is Sealed")
                    .font(OMNIOSTypography.title2)
                Text("Secrets are encrypted with AES-256-GCM using a 256-bit key generated uniquely on this device and stored in Keychain (WhenUnlockedThisDeviceOnly). Zero hardcoded keys exist.")
                    .font(OMNIOSTypography.caption)
                    .foregroundStyle(OMNIOSColors.textSecondary)
                    .multilineTextAlignment(.center)
                if let err = appState.vaultAuth.lastAuthError {
                    DisclaimerBanner(text: err, accent: OMNIOSColors.amber)
                }
                OMNIOSButton("Unlock with \(appState.vaultAuth.biometryDisplayName)", icon: "faceid", accent: OMNIOSColors.mint) {
                    Task { _ = await appState.vaultAuth.unlockWithDeviceAuth() }
                }
            }
            .padding(.vertical, OMNIOSSpacing.md)
        }
    }

    private var vaultList: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSButton("Add Encrypted Item", icon: "plus.circle.fill", accent: OMNIOSColors.mint) {
                showAddItem = true
            }
            if items.isEmpty {
                OMNIOSEmptyState(icon: "key.fill", title: "Vault Empty", message: "Store passwords, encrypted notes, identities, or payment cards locally with AES-256-GCM.")
            } else {
                ForEach(items) { item in
                    let isRevealed = revealedIDs.contains(item.id)
                    OMNIOSCard(accent: OMNIOSColors.mint, padding: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.title).font(OMNIOSTypography.headline)
                                Spacer()
                                OMNIOSStatusPill(item.kind, color: OMNIOSColors.mint)
                            }
                            if !item.usernameHint.isEmpty {
                                Text(item.usernameHint).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                            }
                            if isRevealed {
                                Text(decryptSecret(item.encryptedPayload))
                                    .font(OMNIOSTypography.code)
                                    .foregroundStyle(OMNIOSColors.textPrimary)
                                    .padding(8)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                            }
                            HStack(spacing: 12) {
                                Button(isRevealed ? "Hide" : "Reveal") {
                                    appState.vaultAuth.touchActivity()
                                    if isRevealed { revealedIDs.remove(item.id) } else { revealedIDs.insert(item.id) }
                                }
                                .font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.mint)
                                Button("Copy (\(appState.clipboardTTLSeconds)s)") {
                                    appState.vaultAuth.touchActivity()
                                    appState.vaultAuth.copySensitive(decryptSecret(item.encryptedPayload))
                                    statusBanner = "Copied locally (expires in \(appState.clipboardTTLSeconds)s)"
                                }
                                .font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.cyan)
                                Spacer()
                                Button("Delete", role: .destructive) {
                                    modelContext.delete(item); try? modelContext.save()
                                }
                                .font(OMNIOSTypography.caption)
                            }
                        }
                    }
                }
            }
        }
    }

    private var totpSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: 8) {
                    TextField("Paste otpauth:// URI (optional)", text: $otpURI).textFieldStyle(.roundedBorder)
                    TextField("Issuer (e.g. GitHub)", text: $otpIssuer).textFieldStyle(.roundedBorder)
                    TextField("Account label", text: $otpAccount).textFieldStyle(.roundedBorder)
                    TextField("Base32 Secret", text: $otpSecret).textFieldStyle(.roundedBorder).autocorrectionDisabled()
                    OMNIOSButton("Enroll Authenticator", icon: "qrcode.viewfinder", accent: OMNIOSColors.mint) {
                        enrollOTP()
                    }
                }
            }
            ForEach(otpAccounts) { acct in
                let secret = decryptSecret(acct.encryptedSecret)
                if acct.mode == "HOTP" {
                    let code = OTPEngine.generateHOTP(secretBase32: secret, counter: acct.counter, digits: acct.digits, algorithm: acct.algorithm) ?? "------"
                    OMNIOSCard(accent: OMNIOSColors.cyan) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(acct.issuer) · \(acct.accountLabel)").font(OMNIOSTypography.subheadline.weight(.semibold))
                                Text(code).font(OMNIOSTypography.metricHero).foregroundStyle(OMNIOSColors.cyan)
                            }
                            Spacer()
                            OMNIOSButton("Next", compact: true) {
                                acct.counter += 1; try? modelContext.save()
                            }
                        }
                    }
                } else {
                    let totp = OTPEngine.generateTOTP(secretBase32: secret, at: now, period: acct.period, digits: acct.digits, algorithm: acct.algorithm)
                    OMNIOSCard(accent: OMNIOSColors.mint) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(acct.issuer).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                                Text(acct.accountLabel).font(OMNIOSTypography.subheadline.weight(.semibold))
                                Text(totp?.code ?? "INVALID").font(.system(size: 28, weight: .bold, design: .monospaced)).foregroundStyle(OMNIOSColors.mint)
                            }
                            Spacer()
                            OMNIOSProgressRing(progress: Double(totp?.secondsRemaining ?? 0) / Double(max(1, acct.period)), size: 48, lineWidth: 5, accent: OMNIOSColors.mint, centerText: "\(totp?.secondsRemaining ?? 0)s")
                        }
                        .onTapGesture {
                            if let code = totp?.code {
                                appState.vaultAuth.copySensitive(code)
                                statusBanner = "OTP copied (expires in \(appState.clipboardTTLSeconds)s)"
                            }
                        }
                    }
                }
            }
        }
    }

    private var generatorSection: some View {
        let audit = PasswordEngine.audit(genOutput)
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.mint) {
                VStack(alignment: .leading, spacing: OMNIOSSpacing.sm) {
                    OMNIOSSectionHeader("CSPRNG Password Generator", eyebrow: "SecRandomCopyBytes")
                    OMNIOSSliderRow("Length", value: $genLength, in: 8...64, step: 1, format: "%.0f", unit: " chars", accent: OMNIOSColors.mint)
                    Toggle("Include Symbols", isOn: $genSymbols).tint(OMNIOSColors.mint)
                    if !genOutput.isEmpty {
                        Text(genOutput).font(OMNIOSTypography.code).textSelection(.enabled).padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                        Text("Entropy: \(String(format: "%.1f", audit.entropyBits)) bits · \(audit.label) (\(audit.score)/100)")
                            .font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.mint)
                    }
                    HStack(spacing: 8) {
                        OMNIOSButton("Generate Password", icon: "key.fill", compact: true, accent: OMNIOSColors.mint) {
                            genOutput = (try? PasswordEngine.generatePassword(length: Int(genLength), includeSymbols: genSymbols)) ?? ""
                        }
                        OMNIOSButton("Copy", kind: .secondary, compact: true) {
                            if !genOutput.isEmpty { appState.vaultAuth.copySensitive(genOutput); statusBanner = "Generated password copied" }
                        }
                    }
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Passphrase, PIN & Recovery Codes")
                    HStack(spacing: 8) {
                        OMNIOSButton("5-Word Phrase", compact: true) { passphraseOutput = (try? PasswordEngine.generatePassphrase(wordCount: 5)) ?? "" }
                        OMNIOSButton("6-Digit PIN", kind: .secondary, compact: true) { pinOutput = (try? PasswordEngine.generatePIN(digits: 6)) ?? "" }
                        OMNIOSButton("Recovery", kind: .ghost, compact: true) { recoveryCodes = (try? PasswordEngine.generateRecoveryCodes(count: 6)) ?? [] }
                    }
                    if !passphraseOutput.isEmpty { Text(passphraseOutput).font(OMNIOSTypography.codeSmall).textSelection(.enabled) }
                    if !pinOutput.isEmpty { Text("PIN: \(pinOutput)").font(OMNIOSTypography.codeSmall).textSelection(.enabled) }
                    if !recoveryCodes.isEmpty { Text(recoveryCodes.joined(separator: "  ·  ")).font(OMNIOSTypography.codeSmall).textSelection(.enabled) }
                }
            }
        }
    }

    private var cryptoLabSection: some View {
        let data = Data(cryptoInput.utf8)
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Hashing, HMAC & AES-256-GCM", eyebrow: "CryptoKit")
                    TextField("Input plaintext", text: $cryptoInput).textFieldStyle(.roundedBorder)
                    TextField("HMAC / Demo Key Text", text: $cryptoKey).textFieldStyle(.roundedBorder)
                    Picker("Algorithm", selection: $hashAlgo) {
                        ForEach(CryptoEngine.HashAlgorithm.allCases) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    Text("DIGEST: \(CryptoEngine.hashHex(data, algorithm: hashAlgo))")
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan).textSelection(.enabled)
                    Text("HMAC: \(CryptoEngine.hmacHex(data, key: Data(cryptoKey.utf8), algorithm: hashAlgo))")
                        .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.mint).textSelection(.enabled)
                    HStack(spacing: 8) {
                        OMNIOSButton("Seal AES-GCM", compact: true) {
                            if let key = try? appState.vaultAuth.activeMasterKey(),
                               let ct = try? CryptoEngine.encryptAESGCM(data, key: key) {
                                encryptedHex = ct.hexString
                            }
                        }
                        OMNIOSButton("Open AES-GCM", kind: .secondary, compact: true) {
                            if let key = try? appState.vaultAuth.activeMasterKey(),
                               let ct = Data(hexString: encryptedHex),
                               let pt = try? CryptoEngine.decryptAESGCM(ct, key: key) {
                                decryptedText = String(data: pt, encoding: .utf8) ?? "(binary)"
                            } else {
                                decryptedText = "Decryption failed — integrity tag invalid."
                            }
                        }
                    }
                    if !encryptedHex.isEmpty { Text("CT: \(encryptedHex.prefix(96))...").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary) }
                    if !decryptedText.isEmpty { Text("PT: \(decryptedText)").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent) }
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Ed25519 Digital Signatures")
                    HStack(spacing: 8) {
                        OMNIOSButton("New Keypair", compact: true) { edKeys = CryptoEngine.generateEd25519KeyPair(); edVerifyResult = nil }
                        OMNIOSButton("Sign", kind: .secondary, compact: true) {
                            if let kp = edKeys, let priv = Data(hexString: kp.privateKeyHex),
                               let sig = try? CryptoEngine.signEd25519(message: data, privateKeyRaw: priv) {
                                edSigHex = sig.hexString
                            }
                        }
                        OMNIOSButton("Verify", kind: .ghost, compact: true) {
                            if let kp = edKeys, let pub = Data(hexString: kp.publicKeyHex), let sig = Data(hexString: edSigHex) {
                                edVerifyResult = CryptoEngine.verifyEd25519(signature: sig, message: data, publicKeyRaw: pub)
                            }
                        }
                    }
                    if let kp = edKeys { Text("PUB: \(kp.publicKeyHex.prefix(48))...").font(OMNIOSTypography.codeSmall) }
                    if let res = edVerifyResult {
                        OMNIOSStatusPill(res ? "VALID ED25519 SIGNATURE" : "INVALID SIGNATURE", color: res ? OMNIOSColors.accent : OMNIOSColors.coral)
                    }
                }
            }
        }
    }

    private var auditSection: some View {
        let passwords = items.filter { $0.kind == "Password" }
        let weak = passwords.filter { $0.passwordStrengthScore < 65 }
        let fps = Dictionary(grouping: passwords.filter { !$0.passwordFingerprint.isEmpty }, by: \.passwordFingerprint)
        let reused = fps.values.filter { $0.count > 1 }.flatMap { $0 }
        let avg = passwords.isEmpty ? 100 : passwords.reduce(0) { $0 + $1.passwordStrengthScore } / passwords.count

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: weak.isEmpty && reused.isEmpty ? OMNIOSColors.accent : OMNIOSColors.amber) {
                HStack(spacing: 12) {
                    OMNIOSProgressRing(progress: Double(avg) / 100.0, size: 68, lineWidth: 7, accent: avg >= 75 ? OMNIOSColors.accent : OMNIOSColors.amber, centerText: "\(avg)")
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Local Vault Health Score").font(OMNIOSTypography.headline)
                        Text("Weak: \(weak.count) · Reused: \(reused.count) · Total Passwords: \(passwords.count)")
                            .font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        Text("Checks non-reversible salted SHA-256 prefixes locally; never sends passwords anywhere.")
                            .font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.textTertiary)
                    }
                }
            }
        }
    }

    private var addItemSheet: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $newKind) {
                    ForEach(["Password", "SecureNote", "Identity", "Card"], id: \.self) { Text($0) }
                }
                TextField("Label / Service", text: $newTitle)
                TextField("Username / Hint (non-secret)", text: $newUserHint)
                SecureField("Secret Value (encrypted w/ AES-256-GCM)", text: $newSecret)
            }
            .navigationTitle("Add Encrypted Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showAddItem = false } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Encrypt & Save") {
                        guard !newTitle.isEmpty, !newSecret.isEmpty,
                              let key = try? appState.vaultAuth.activeMasterKey(),
                              let sealed = try? CryptoEngine.encryptAESGCM(Data(newSecret.utf8), key: key) else { return }
                        let audit = PasswordEngine.audit(newSecret)
                        let fp = newKind == "Password" ? PasswordEngine.reuseFingerprint(newSecret) : ""
                        modelContext.insert(VaultItemRecord(kind: newKind, title: newTitle, usernameHint: newUserHint, encryptedPayload: sealed, passwordStrengthScore: audit.score, passwordFingerprint: fp))
                        OMNIOSPersistence.logActivity(in: modelContext, moduleId: "div03.security", title: "Vault item sealed", detail: "\(newKind): \(newTitle)", icon: "lock.fill", provenance: .offline)
                        newTitle = ""; newUserHint = ""; newSecret = ""
                        try? modelContext.save()
                        showAddItem = false
                    }
                }
            }
        }
    }

    private func decryptSecret(_ data: Data) -> String {
        guard let key = try? appState.vaultAuth.activeMasterKey(),
              let plain = try? CryptoEngine.decryptAESGCM(data, key: key),
              let str = String(data: plain, encoding: .utf8) else {
            return "[Unable to decrypt]"
        }
        return str
    }

    private func enrollOTP() {
        let parsed = otpURI.isEmpty ? nil : OTPEngine.parseURI(otpURI)
        let issuer = parsed?.issuer ?? (otpIssuer.isEmpty ? "Account" : otpIssuer)
        let label = parsed?.account ?? otpAccount
        let secret = parsed?.secretBase32 ?? otpSecret
        let mode = parsed?.mode ?? "TOTP"
        let algo = parsed?.algorithm ?? "SHA1"
        let digits = parsed?.digits ?? 6
        let period = parsed?.period ?? 30
        let counter = parsed?.counter ?? 0

        guard OTPEngine.decodeBase32(secret) != nil,
              let key = try? appState.vaultAuth.activeMasterKey(),
              let sealed = try? CryptoEngine.encryptAESGCM(Data(secret.utf8), key: key) else {
            statusBanner = "Invalid Base32 secret or otpauth:// URI."
            return
        }
        modelContext.insert(OTPAccountRecord(issuer: issuer, accountLabel: label, mode: mode, algorithm: algo, digits: digits, period: period, counter: counter, encryptedSecret: sealed))
        otpURI = ""; otpIssuer = ""; otpAccount = ""; otpSecret = ""
        try? modelContext.save()
        statusBanner = "Enrolled \(issuer) (\(mode))"
    }
}
