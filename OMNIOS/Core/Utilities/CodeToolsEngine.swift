import Foundation

public struct JWTInspection {
    public let headerJSON: String
    public let payloadJSON: String
    public let algorithm: String
    public let signatureVerified: Bool
    public let verificationNote: String
}

public struct DiffLine: Identifiable {
    public let id = UUID()
    public let kind: String // "+", "-", " "
    public let text: String
}

public enum CodeToolsEngine {
    // MARK: - JSON

    public static func formatJSON(_ input: String, pretty: Bool = true) -> (output: String, error: String?) {
        guard let data = input.data(using: .utf8) else { return ("", "Invalid UTF-8 text.") }
        do {
            let obj = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
            let opts: JSONSerialization.WritingOptions = pretty ? [.prettyPrinted, .sortedKeys] : [.sortedKeys]
            let out = try JSONSerialization.data(withJSONObject: obj, options: opts)
            return (String(data: out, encoding: .utf8) ?? "", nil)
        } catch {
            return ("", error.localizedDescription)
        }
    }

    // MARK: - XML Formatting / Well-Formedness Check

    public static func validateXML(_ input: String) -> (valid: Bool, message: String) {
        guard let data = input.data(using: .utf8) else { return (false, "Invalid UTF-8.") }
        let parser = XMLParser(data: data)
        let ok = parser.parse()
        if ok {
            return (true, "Well-formed XML.")
        } else {
            return (false, parser.parserError?.localizedDescription ?? "Malformed XML.")
        }
    }

    // MARK: - Regex

    public static func regexMatches(pattern: String, in text: String) -> (matches: [String], error: String?) {
        do {
            let rx = try NSRegularExpression(pattern: pattern, options: [])
            let ns = text as NSString
            let found = rx.matches(in: text, range: NSRange(location: 0, length: ns.length))
            let list = found.map { ns.substring(with: $0.range) }
            return (list, nil)
        } catch {
            return ([], error.localizedDescription)
        }
    }

    // MARK: - JWT Decoder & Optional HS256 Verifier (honest distinction!)

    private static func base64URLDecode(_ part: String) -> Data? {
        var b64 = part.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        let rem = b64.count % 4
        if rem > 0 { b64 += String(repeating: "=", count: 4 - rem) }
        return Data(base64Encoded: b64)
    }

    private static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    public static func inspectJWT(_ token: String, hs256Secret: String = "") -> JWTInspection? {
        let parts = token.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: ".").map(String.init)
        guard parts.count == 3,
              let hData = base64URLDecode(parts[0]),
              let pData = base64URLDecode(parts[1]) else {
            return nil
        }
        let hPretty = formatJSON(String(data: hData, encoding: .utf8) ?? "{}").output
        let pPretty = formatJSON(String(data: pData, encoding: .utf8) ?? "{}").output
        let headerObj = (try? JSONSerialization.jsonObject(with: hData)) as? [String: Any]
        let alg = (headerObj?["alg"] as? String) ?? "unknown"

        if !hs256Secret.isEmpty && alg.uppercased() == "HS256" {
            let signingInput = Data("\(parts[0]).\(parts[1])".utf8)
            let expectedSig = base64URLEncode(CryptoEngine.hmac(signingInput, key: Data(hs256Secret.utf8), algorithm: .sha256))
            let matched = CryptoEngine.constantTimeEqual(Data(expectedSig.utf8), Data(parts[2].utf8))
            return JWTInspection(
                headerJSON: hPretty, payloadJSON: pPretty, algorithm: alg,
                signatureVerified: matched,
                verificationNote: matched ? "HS256 signature VERIFIED locally." : "HS256 signature INVALID for supplied secret."
            )
        }
        return JWTInspection(
            headerJSON: hPretty, payloadJSON: pPretty, algorithm: alg,
            signatureVerified: false,
            verificationNote: "DECODED ONLY — signature NOT verified. Decoding never proves authenticity."
        )
    }

    // MARK: - Line Diff (LCS)

    public static func diffLines(old: String, new: String) -> [DiffLine] {
        let a = old.components(separatedBy: .newlines)
        let b = new.components(separatedBy: .newlines)
        let m = a.count, n = b.count
        if m * n > 250_000 {
            return a.map { DiffLine(kind: "-", text: $0) } + b.map { DiffLine(kind: "+", text: $0) }
        }
        var dp = Array(repeating: Array(repeating: 0, count: n + 1), count: m + 1)
        for i in stride(from: m - 1, through: 0, by: -1) {
            for j in stride(from: n - 1, through: 0, by: -1) {
                if a[i] == b[j] { dp[i][j] = dp[i + 1][j + 1] + 1 }
                else { dp[i][j] = max(dp[i + 1][j], dp[i][j + 1]) }
            }
        }
        var out: [DiffLine] = []
        var i = 0, j = 0
        while i < m && j < n {
            if a[i] == b[j] {
                out.append(DiffLine(kind: " ", text: a[i])); i += 1; j += 1
            } else if dp[i + 1][j] >= dp[i][j + 1] {
                out.append(DiffLine(kind: "-", text: a[i])); i += 1
            } else {
                out.append(DiffLine(kind: "+", text: b[j])); j += 1
            }
        }
        while i < m { out.append(DiffLine(kind: "-", text: a[i])); i += 1 }
        while j < n { out.append(DiffLine(kind: "+", text: b[j])); j += 1 }
        return out
    }

    // MARK: - CSV <-> JSON

    public static func csvToJSON(_ csv: String) -> String {
        let rows = ReportingEngine.parseCSV(csv)
        guard let headers = rows.first, rows.count > 1 else { return "[]" }
        return ReportingEngine.makeJSON(headers: headers, rows: Array(rows.dropFirst()))
    }
}
