import Foundation
import CryptoKit

/// Authenticated encrypted backup envelope (.omniosvault)
/// Format: PBKDF2-HMAC-SHA256 (120,000 iterations, random 32-byte salt) -> AES-256-GCM
public struct EncryptedBackupEnvelope: Codable {
    public let magic: String
    public let version: Int
    public let kdf: String
    public let iterations: Int
    public let saltBase64: String
    public let combinedCiphertextBase64: String
    public let createdAt: Date
}

public enum EncryptedBackupEngine {
    private static let magic = "OMNIOS_VAULT_BACKUP"
    private static let aad = Data("OMNIOS.v1.encrypted-backup".utf8)

    public static func seal(payload: Data, passphrase: String, iterations: Int = 120_000) throws -> Data {
        guard passphrase.count >= 8 else {
            throw OMNIOSCryptoError.invalidInput("Backup passphrase must be at least 8 characters.")
        }
        let salt = try CryptoEngine.randomBytes(count: 32)
        let keyData = try CryptoEngine.pbkdf2SHA256(password: passphrase, salt: salt, iterations: iterations, keyLength: 32)
        let key = SymmetricKey(data: keyData)
        let sealed = try CryptoEngine.encryptAESGCM(payload, key: key, authenticating: aad)
        let envelope = EncryptedBackupEnvelope(
            magic: magic,
            version: 1,
            kdf: "PBKDF2-HMAC-SHA256",
            iterations: iterations,
            saltBase64: salt.base64EncodedString(),
            combinedCiphertextBase64: sealed.base64EncodedString(),
            createdAt: Date()
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(envelope)
    }

    public static func open(envelopeData: Data, passphrase: String) throws -> Data {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let envelope = try decoder.decode(EncryptedBackupEnvelope.self, from: envelopeData)
        guard envelope.magic == magic,
              let salt = Data(base64Encoded: envelope.saltBase64),
              let combined = Data(base64Encoded: envelope.combinedCiphertextBase64) else {
            throw OMNIOSCryptoError.invalidInput("Invalid OMNIOS backup envelope format.")
        }
        let keyData = try CryptoEngine.pbkdf2SHA256(password: passphrase, salt: salt, iterations: envelope.iterations, keyLength: 32)
        let key = SymmetricKey(data: keyData)
        return try CryptoEngine.decryptAESGCM(combined, key: key, authenticating: aad)
    }
}
