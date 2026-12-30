import Foundation
import Combine
import LocalAuthentication
import UIKit
import CryptoKit

@MainActor
public final class VaultAuthService: ObservableObject {
    @Published public private(set) var isUnlocked: Bool = false
    @Published public private(set) var lastAuthError: String? = nil
    @Published public var autoLockSeconds: Int = 180
    @Published public var clipboardTTLSeconds: Int = 45
    @Published public private(set) var lastActivity: Date = Date()

    private var cachedMasterKey: SymmetricKey? = nil

    public init() {}

    public var biometryDisplayName: String {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return "Device Passcode"
        }
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        default: return "Biometrics"
        }
    }

    public var isBiometryAvailable: Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    public func unlockWithDeviceAuth() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        var error: NSError?
        let policy: LAPolicy = context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
            ? .deviceOwnerAuthentication
            : .deviceOwnerAuthenticationWithBiometrics

        guard context.canEvaluatePolicy(policy, error: &error) else {
            // Simulator or device without passcode configured: explicit honest fallback note
            lastAuthError = "Device authentication is not configured on this device/simulator. Unlocking local session key only."
            do {
                cachedMasterKey = try KeychainService.loadOrCreateMasterKey()
                isUnlocked = true
                lastActivity = Date()
                return true
            } catch {
                lastAuthError = error.localizedDescription
                return false
            }
        }

        do {
            let ok = try await context.evaluatePolicy(policy, localizedReason: "Unlock your OMNIOS VaultOS encrypted storage.")
            if ok {
                cachedMasterKey = try KeychainService.loadOrCreateMasterKey()
                isUnlocked = true
                lastAuthError = nil
                lastActivity = Date()
            }
            return ok
        } catch {
            lastAuthError = error.localizedDescription
            return false
        }
    }

    public func lock() {
        cachedMasterKey = nil
        isUnlocked = false
    }

    public func touchActivity() {
        lastActivity = Date()
    }

    public func enforceAutoLockIfExpired() {
        guard isUnlocked, autoLockSeconds > 0 else { return }
        if Date().timeIntervalSince(lastActivity) > Double(autoLockSeconds) {
            lock()
        }
    }

    public func activeMasterKey() throws -> SymmetricKey {
        if let key = cachedMasterKey {
            return key
        }
        let key = try KeychainService.loadOrCreateMasterKey()
        cachedMasterKey = key
        return key
    }

    /// Copies a secret to the local-only pasteboard with automatic expiration.
    public func copySensitive(_ secret: String) {
        let expireAt = Date().addingTimeInterval(Double(max(10, clipboardTTLSeconds)))
        UIPasteboard.general.setItems(
            [[UIPasteboard.typeAutomatic: secret]],
            options: [
                .localOnly: true,
                .expirationDate: expireAt
            ]
        )
    }
}
