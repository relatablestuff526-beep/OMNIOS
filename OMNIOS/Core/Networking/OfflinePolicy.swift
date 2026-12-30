import Foundation

/// Central attestation of OMNIOS strict offline-first operation.
public enum OfflinePolicy {
    public static let apiKeysRequired: Int = 0
    public static let mandatoryCloudServices: Int = 0
    public static let thirdPartyPackages: Int = 0
    public static let telemetryEnabled: Bool = false

    public static let statement = """
    OMNIOS operates 100% locally by default. No account, no cloud server, \
    no API key, and no third-party SDK is required. Optional network diagnostics \
    (such as manual DNS resolution) run strictly when you press the button.
    """
}
