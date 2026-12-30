import Foundation
import CryptoKit
import CommonCrypto
import Security

public enum OMNIOSCryptoError: LocalizedError {
    case randomGenerationFailed(OSStatus)
    case keyDerivationFailed(Int32)
    case encryptionFailed
    case decryptionFailed
    case invalidInput(String)

    public var errorDescription: String? {
        switch self {
        case .randomGenerationFailed(let code): "Secure random generation failed (OSStatus \(code))."
        case .keyDerivationFailed(let code): "PBKDF2 key derivation failed (status \(code))."
        case .encryptionFailed: "AES-256-GCM encryption failed."
        case .decryptionFailed: "Decryption failed — key or ciphertext integrity tag mismatch."
        case .invalidInput(let msg): msg
        }
    }
}

public enum CryptoEngine {
    // MARK: - CSPRNG

    public static func randomBytes(count: Int) throws -> Data {
        guard count > 0 else { throw OMNIOSCryptoError.invalidInput("Byte count must be positive.") }
        var bytes = [UInt8](repeating: 0, count: count)
        let status = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
        guard status == errSecSuccess else {
            throw OMNIOSCryptoError.randomGenerationFailed(status)
        }
        return Data(bytes)
    }

    public static func generateSymmetricKey() -> SymmetricKey {
        SymmetricKey(size: .bits256)
    }

    // MARK: - AES-256-GCM Authenticated Encryption

    public static func encryptAESGCM(_ plaintext: Data, key: SymmetricKey, authenticating aad: Data? = nil) throws -> Data {
        let sealed: AES.GCM.SealedBox
        if let aad {
            sealed = try AES.GCM.seal(plaintext, using: key, authenticating: aad)
        } else {
            sealed = try AES.GCM.seal(plaintext, using: key)
        }
        guard let combined = sealed.combined else {
            throw OMNIOSCryptoError.encryptionFailed
        }
        return combined
    }

    public static func decryptAESGCM(_ combined: Data, key: SymmetricKey, authenticating aad: Data? = nil) throws -> Data {
        do {
            let box = try AES.GCM.SealedBox(combined: combined)
            if let aad {
                return try AES.GCM.open(box, using: key, authenticating: aad)
            } else {
                return try AES.GCM.open(box, using: key)
            }
        } catch {
            throw OMNIOSCryptoError.decryptionFailed
        }
    }

    // MARK: - Cryptographic Hashing

    public enum HashAlgorithm: String, CaseIterable, Identifiable {
        case sha256 = "SHA-256"
        case sha384 = "SHA-384"
        case sha512 = "SHA-512"
        public var id: String { rawValue }
    }

    public static func hash(_ data: Data, algorithm: HashAlgorithm = .sha256) -> Data {
        switch algorithm {
        case .sha256: Data(SHA256.hash(data: data))
        case .sha384: Data(SHA384.hash(data: data))
        case .sha512: Data(SHA512.hash(data: data))
        }
    }

    public static func hashHex(_ data: Data, algorithm: HashAlgorithm = .sha256) -> String {
        hash(data, algorithm: algorithm).hexString
    }

    // MARK: - HMAC

    public static func hmac(_ data: Data, key: Data, algorithm: HashAlgorithm = .sha256) -> Data {
        let symKey = SymmetricKey(data: key)
        switch algorithm {
        case .sha256: return Data(HMAC<SHA256>.authenticationCode(for: data, using: symKey))
        case .sha384: return Data(HMAC<SHA384>.authenticationCode(for: data, using: symKey))
        case .sha512: return Data(HMAC<SHA512>.authenticationCode(for: data, using: symKey))
        }
    }

    public static func hmacHex(_ data: Data, key: Data, algorithm: HashAlgorithm = .sha256) -> String {
        hmac(data, key: key, algorithm: algorithm).hexString
    }

    // MARK: - HKDF-SHA256

    public static func hkdfSHA256(inputKeyMaterial: Data, salt: Data, info: Data, outputByteCount: Int = 32) -> Data {
        let ikm = SymmetricKey(data: inputKeyMaterial)
        let derived = HKDF<SHA256>.deriveKey(inputKeyMaterial: ikm, salt: salt, info: info, outputByteCount: outputByteCount)
        return derived.withUnsafeBytes { Data($0) }
    }

    // MARK: - PBKDF2-HMAC-SHA256 (CommonCrypto)

    public static func pbkdf2SHA256(password: String, salt: Data, iterations: Int = 120_000, keyLength: Int = 32) throws -> Data {
        guard iterations >= 1_000, keyLength > 0 else {
            throw OMNIOSCryptoError.invalidInput("Invalid PBKDF2 parameters.")
        }
        let passwordBytes = Array(password.utf8)
        let saltBytes = Array(salt)
        var derived = [UInt8](repeating: 0, count: keyLength)

        let status = passwordBytes.withUnsafeBytes { pwdRaw in
            saltBytes.withUnsafeBytes { saltRaw in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    pwdRaw.bindMemory(to: Int8.self).baseAddress,
                    passwordBytes.count,
                    saltRaw.bindMemory(to: UInt8.self).baseAddress,
                    saltBytes.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                    UInt32(iterations),
                    &derived,
                    keyLength
                )
            }
        }
        guard status == kCCSuccess else {
            throw OMNIOSCryptoError.keyDerivationFailed(status)
        }
        return Data(derived)
    }

    // MARK: - Ed25519 Digital Signatures

    public static func generateEd25519KeyPair() -> (privateKeyHex: String, publicKeyHex: String) {
        let priv = Curve25519.Signing.PrivateKey()
        return (priv.rawRepresentation.hexString, priv.publicKey.rawRepresentation.hexString)
    }

    public static func signEd25519(message: Data, privateKeyRaw: Data) throws -> Data {
        let priv = try Curve25519.Signing.PrivateKey(rawRepresentation: privateKeyRaw)
        return try priv.signature(for: message)
    }

    public static func verifyEd25519(signature: Data, message: Data, publicKeyRaw: Data) -> Bool {
        guard let pub = try? Curve25519.Signing.PublicKey(rawRepresentation: publicKeyRaw) else {
            return false
        }
        return pub.isValidSignature(signature, for: message)
    }

    // MARK: - Constant-Time Equality

    public static func constantTimeEqual(_ lhs: Data, _ rhs: Data) -> Bool {
        guard lhs.count == rhs.count else { return false }
        var diff: UInt8 = 0
        for (a, b) in zip(lhs, rhs) {
            diff |= a ^ b
        }
        return diff == 0
    }
}

public extension Data {
    var hexString: String {
        map { String(format: "%02x", $0) }.joined()
    }

    init?(hexString: String) {
        let clean = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
        guard clean.count % 2 == 0 else { return nil }
        var data = Data(capacity: clean.count / 2)
        var idx = clean.startIndex
        while idx < clean.endIndex {
            let next = clean.index(idx, offsetBy: 2)
            guard let byte = UInt8(clean[idx..<next], radix: 16) else { return nil }
            data.append(byte)
            idx = next
        }
        self = data
    }
}
