import SwiftUI
import SwiftData

public enum DevToolTab: String, CaseIterable, Identifiable {
    case json = "JSON/XML"
    case regex = "Regex"
    case encode = "Encode/ID"
    case jwt = "JWT"
    case diff = "Diff"
    case snippets = "Snippets"
    public var id: String { rawValue }
}

public struct DeveloperWorkbenchView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CodeSnippetRecord.updatedAt, order: .reverse) private var snippets: [CodeSnippetRecord]

    @State private var tab: DevToolTab = .json
    @State private var jsonInput = "{\"platform\":\"OMNIOS\",\"offline\":true,\"divisions\":68}"
    @State private var jsonOutput = ""
    @State private var jsonError: String? = nil

    @State private var regexPattern = "[A-Z]{2,}"
    @State private var regexSample = "OMNIOS runs AES-256-GCM and TOTP offline."

    @State private var encodeInput = "Hello OMNIOS"
    @State private var generatedUUID = UUID().uuidString
    @State private var epochInput = String(Int(Date().timeIntervalSince1970))

    @State private var jwtInput = ""
    @State private var jwtSecret = ""

    @State private var diffOld = "let offline = true\nlet apiKeys = 0\nlet theme = \"dark\""
    @State private var diffNew = "let offline = true\nlet apiKeys = 0\nlet theme = \"adaptive\""

    @State private var snippetTitle = ""
    @State private var snippetLang = "Swift"
    @State private var snippetCode = ""

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Developer Workbench",
                    subtitle: "JSON/XML validator, regex matcher, encoding suite, JWT inspector, LCS diff & code snippets.",
                    icon: "chevron.left.forwardslash.chevron.right",
                    personality: DivisionSector.developer.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 10"
                )
                OMNIOSSegmentedControl(items: DevToolTab.allCases, selection: $tab, accent: OMNIOSColors.cyan) { $0.rawValue }
                switch tab {
                case .json: jsonSection
                case .regex: regexSection
                case .encode: encodeSection
                case .jwt: jwtSection
                case .diff: diffSection
                case .snippets: snippetsSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var jsonSection: some View {
        OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(alignment: .leading, spacing: 8) {
                TextField("JSON or XML payload...", text: $jsonInput, axis: .vertical).lineLimit(4...10).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                HStack(spacing: 8) {
                    OMNIOSButton("Format JSON", compact: true, accent: OMNIOSColors.cyan) {
                        let r = CodeToolsEngine.formatJSON(jsonInput, pretty: true)
                        jsonOutput = r.output; jsonError = r.error
                    }
                    OMNIOSButton("Minify", kind: .secondary, compact: true) {
                        let r = CodeToolsEngine.formatJSON(jsonInput, pretty: false)
                        jsonOutput = r.output; jsonError = r.error
                    }
                    OMNIOSButton("Check XML", kind: .ghost, compact: true) {
                        let r = CodeToolsEngine.validateXML(jsonInput)
                        jsonOutput = r.message; jsonError = r.valid ? nil : r.message
                    }
                }
                if let err = jsonError { OMNIOSErrorBanner(err) }
                if !jsonOutput.isEmpty {
                    Text(jsonOutput).font(OMNIOSTypography.codeSmall).textSelection(.enabled).padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }

    private var regexSection: some View {
        let res = CodeToolsEngine.regexMatches(pattern: regexPattern, in: regexSample)
        return OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Regex pattern", text: $regexPattern).font(OMNIOSTypography.code).textFieldStyle(.roundedBorder)
                TextField("Test text", text: $regexSample, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                if let err = res.error { OMNIOSErrorBanner(err) }
                else {
                    OMNIOSStatusPill("\(res.matches.count) match(es)", color: OMNIOSColors.accent)
                    Text(res.matches.joined(separator: "  ·  ")).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                }
            }
        }
    }

    private var encodeSection: some View {
        let raw = Data(encodeInput.utf8)
        let epochDate = Double(epochInput).map { Date(timeIntervalSince1970: $0) }
        return OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Text to encode / hash", text: $encodeInput).textFieldStyle(.roundedBorder)
                OMNIOSDataTable(
                    headers: ["Format", "Output"],
                    rows: [
                        ["Base64", raw.base64EncodedString()],
                        ["Hex", raw.hexString],
                        ["URL", encodeInput.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""],
                        ["Binary", raw.prefix(6).map { String($0, radix: 2).leftPad(8, "0") }.joined(separator: " ")],
                        ["SHA-256", String(CryptoEngine.hashHex(raw).prefix(32)) + "..."]
                    ],
                    accent: OMNIOSColors.cyan
                )
                OMNIOSDivider()
                HStack {
                    Text(generatedUUID).font(OMNIOSTypography.codeSmall).textSelection(.enabled)
                    Spacer()
                    OMNIOSButton("New UUID", compact: true) { generatedUUID = UUID().uuidString }
                }
                TextField("Unix Epoch (seconds)", text: $epochInput).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                if let d = epochDate {
                    Text("ISO-8601: \(d.ISO8601Format())").font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                }
            }
        }
    }

    private var jwtSection: some View {
        let inspected = jwtInput.isEmpty ? nil : CodeToolsEngine.inspectJWT(jwtInput, hs256Secret: jwtSecret)
        return OMNIOSCard(accent: OMNIOSColors.amber) {
            VStack(alignment: .leading, spacing: 8) {
                DisclaimerBanner(text: "Base64-decoding a JWT NEVER verifies its authenticity. Supply a secret below only for local HS256 checks.", accent: OMNIOSColors.amber)
                TextField("Paste header.payload.signature", text: $jwtInput, axis: .vertical).lineLimit(2...4).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                SecureField("Optional HS256 secret to verify locally", text: $jwtSecret).textFieldStyle(.roundedBorder)
                if let info = inspected {
                    OMNIOSStatusPill(info.verificationNote, color: info.signatureVerified ? OMNIOSColors.accent : OMNIOSColors.amber)
                    Text("HEADER:\n\(info.headerJSON)\n\nPAYLOAD:\n\(info.payloadJSON)")
                        .font(OMNIOSTypography.codeSmall).textSelection(.enabled).padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }

    private var diffSection: some View {
        let diff = CodeToolsEngine.diffLines(old: diffOld, new: diffNew)
        return OMNIOSCard(accent: OMNIOSColors.cyan) {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Original text", text: $diffOld, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                TextField("Modified text", text: $diffNew, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(diff) { line in
                        Text("\(line.kind) \(line.text)")
                            .font(OMNIOSTypography.codeSmall)
                            .foregroundStyle(line.kind == "+" ? OMNIOSColors.accent : (line.kind == "-" ? OMNIOSColors.coral : OMNIOSColors.textSecondary))
                    }
                }
                .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private var snippetsSection: some View {
        VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: 8) {
                    TextField("Snippet title", text: $snippetTitle).textFieldStyle(.roundedBorder)
                    TextField("Language (Swift, Python, SQL...)", text: $snippetLang).textFieldStyle(.roundedBorder)
                    TextField("Code body", text: $snippetCode, axis: .vertical).lineLimit(3...6).font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                    OMNIOSButton("Save Snippet", compact: true, accent: OMNIOSColors.cyan) {
                        guard !snippetTitle.isEmpty, !snippetCode.isEmpty else { return }
                        modelContext.insert(CodeSnippetRecord(title: snippetTitle, language: snippetLang, code: snippetCode))
                        snippetTitle = ""; snippetCode = ""
                        try? modelContext.save()
                    }
                }
            }
            ForEach(snippets) { s in
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack { Text(s.title).font(OMNIOSTypography.headline); Spacer(); OMNIOSStatusPill(s.language, color: OMNIOSColors.cyan) }
                        Text(s.code).font(OMNIOSTypography.codeSmall).textSelection(.enabled)
                    }
                }
            }
        }
    }
}

private extension String {
    func leftPad(_ length: Int, _ char: Character) -> String {
        count >= length ? self : String(repeating: char, count: length - count) + self
    }
}
