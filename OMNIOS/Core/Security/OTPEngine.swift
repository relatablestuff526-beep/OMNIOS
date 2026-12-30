import Foundation
import CryptoKit

public struct OTPAuthURI {
    public let mode: String // TOTP or HOTP
    public let issuer: String
    public let account: String
    public let secretBase32: String
    public let algorithm: String
    public let digits: Int
    public let period: Int
    public let counter: UInt64
}

public enum OTPEngine {
    public static func decodeBase32(_ input: String) -> Data? {
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ234567")
        var lookup: [Character: UInt8] = [:]
        for (i, ch) in alphabet.enumerated() { lookup[ch] = UInt8(i) }

        let cleaned = input.uppercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "=", with: "")
        guard !cleaned.isEmpty else { return nil }

        var bits = 0
        var buffer: UInt32 = 0
        var out = Data()
        for ch in cleaned {
            guard let val = lookup[ch] else { return nil }
            buffer = (buffer << 5) | UInt32(val)
            bits += 5
            if bits >= 8 {
                bits -= 8
                out.append(UInt8((buffer >> bits) & 0xFF))
            }
        }
        return out
    }

    /// RFC 4226 HOTP code generation
    public static func generateHOTP(secretBase32: String, counter: UInt64, digits: Int = 6, algorithm: String = "SHA1") -> String? {
        guard let keyData = decodeBase32(secretBase32) else { return nil }
        var beCounter = counter.bigEndian
        let counterData = withUnsafeBytes(of: &beCounter) { Data($0) }
        let symKey = SymmetricKey(data: keyData)

        let digest: Data
        switch algorithm.uppercased() {
        case "SHA256": digest = Data(HMAC<SHA256>.authenticationCode(for: counterData, using: symKey))
        case "SHA512": digest = Data(HMAC<SHA512>.authenticationCode(for: counterData, using: symKey))
        default: digest = Data(HMAC<Insecure.SHA1>.authenticationCode(for: counterData, using: symKey))
        }

        let offset = Int(digest[digest.count - 1] & 0x0F)
        guard offset + 3 < digest.count else { return nil }
        let binary =
            (UInt32(digest[offset] & 0x7F) << 24) |
            (UInt32(digest[offset + 1]) << 16) |
            (UInt32(digest[offset + 2]) << 8) |
            UInt32(digest[offset + 3])

        let d = (digits == 8) ? 8 : 6
        let modulus: UInt32 = (d == 8) ? 100_000_000 : 1_000_000
        let code = binary % modulus
        return String(format: "%0*u", d, code)
    }

    /// RFC 6238 TOTP code generation
    public static func generateTOTP(secretBase32: String, at date: Date = Date(), period: Int = 30, digits: Int = 6, algorithm: String = "SHA1") -> (code: String, secondsRemaining: Int)? {
        let p = max(10, period)
        let epoch = UInt64(max(0, date.timeIntervalSince1970))
        let counter = epoch / UInt64(p)
        guard let code = generateHOTP(secretBase32: secretBase32, counter: counter, digits: digits, algorithm: algorithm) else {
            return nil
        }
        let remaining = p - Int(epoch % UInt64(p))
        return (code, remaining)
    }

    /// Parses standard otpauth://totp/... or otpauth://hotp/... enrollment URI
    public static func parseURI(_ raw: String) -> OTPAuthURI? {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme?.lowercased() == "otpauth",
              let host = components.host?.uppercased(),
              host == "TOTP" || host == "HOTP" else {
            return nil
        }
        let query = Dictionary(uniqueKeysWithValues: (components.queryItems ?? []).compactMap { item in
            item.value.map { (item.name.lowercased(), $0) }
        })
        guard let secret = query["secret"], decodeBase32(secret) != nil else { return nil }

        let labelPath = components.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let decodedLabel = labelPath.removingPercentEncoding ?? labelPath
        let parts = decodedLabel.split(separator: ":", maxSplits: 1).map(String.init)
        let issuer = query["issuer"] ?? (parts.count == 2 ? parts[0] : "Account")
        let account = parts.count == 2 ? parts[1].trimmingCharacters(in: .whitespaces) : decodedLabel
        let algo = query["algorithm"]?.uppercased() ?? "SHA1"
        let digits = Int(query["digits"] ?? "6") ?? 6
        let period = Int(query["period"] ?? "30") ?? 30
        let counter = UInt64(query["counter"] ?? "0") ?? 0

        return OTPAuthURI(mode: host, issuer: issuer, account: account, secretBase32: secret, algorithm: algo, digits: digits, period: period, counter: counter)
    }
}
