import Foundation
import Security
import CryptoKit

public enum KeychainError: LocalizedError {
    case unhandled(OSStatus)
    case missingData

    public var errorDescription: String? {
        switch self {
        case .unhandled(let status): "Keychain operation failed (OSStatus \(status))."
        case .missingData: "Requested Keychain entry contains no data."
        }
    }
}

public enum KeychainService {
    private static let defaultService = "com.omnios.platform.vault"
    private static let masterKeyAccount = "vault.master.key.v1"

    public static func save(_ data: Data, account: String, service: String = defaultService) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)

        var addQuery = query
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unhandled(status)
        }
    }

    public static func load(account: String, service: String = defaultService) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw KeychainError.unhandled(status)
        }
        return result as? Data
    }

    public static func delete(account: String, service: String = defaultService) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }

    /// Loads or generates the per-device 256-bit Vault master key stored exclusively in Keychain.
    /// Zero hardcoded keys ever exist in source code or logs.
    public static func loadOrCreateMasterKey() throws -> SymmetricKey {
        if let existing = try load(account: masterKeyAccount), existing.count == 32 {
            return SymmetricKey(data: existing)
        }
        let generated = try CryptoEngine.randomBytes(count: 32)
        try save(generated, account: masterKeyAccount)
        return SymmetricKey(data: generated)
    }
}
