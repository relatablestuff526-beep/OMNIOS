import Foundation
import CryptoKit

public struct PasswordAuditResult {
    public let score: Int // 0..100
    public let entropyBits: Double
    public let label: String
    public let findings: [String]
}

public enum PasswordEngine {
    private static let lowercase = Array("abcdefghijkmnopqrstuvwxyz")
    private static let uppercase = Array("ABCDEFGHJKLMNPQRSTUVWXYZ")
    private static let digits = Array("23456789")
    private static let symbols = Array("!@#$%^&*()-_=+[]{};:,.?/")

    private static let fullLower = Array("abcdefghijklmnopqrstuvwxyz")
    private static let fullUpper = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    private static let fullDigits = Array("0123456789")

    // Curated compact passphrase wordlist (offline, unambiguous English nouns/verbs/adjectives)
    private static let wordlist: [String] = [
        "amber", "anchor", "atlas", "aurora", "beacon", "birch", "boulder", "bridge", "canyon", "carbon",
        "cedar", "cipher", "citadel", "cloud", "cobalt", "comet", "compass", "copper", "coral", "cosmos",
        "crest", "crystal", "current", "cypress", "delta", "drift", "dune", "eclipse", "ember", "emerald",
        "engine", "epoch", "falcon", "fiber", "fjord", "flame", "flint", "forest", "forge", "fossil",
        "frost", "galaxy", "garnet", "glacier", "granite", "grove", "harbor", "harvest", "haven", "helix",
        "horizon", "indigo", "island", "ivory", "jasper", "journal", "juniper", "keel", "kernel", "kestrel",
        "lagoon", "lantern", "lattice", "ledger", "lichen", "linen", "lotus", "lunar", "magnet", "maple",
        "marble", "meadow", "meridian", "meteor", "mineral", "mirror", "monolith", "mosaic", "nebula", "nectar",
        "nordic", "nucleus", "oak", "oasis", "obsidian", "octave", "onyx", "optic", "orbit", "orchid",
        "osprey", "ozone", "paddle", "paladin", "parchment", "pebble", "pendulum", "pepper", "phantom", "phoenix",
        "photon", "pioneer", "planet", "plasma", "plume", "polar", "portal", "prism", "pulsar", "quartz",
        "quiver", "radar", "radius", "raven", "reactor", "redwood", "reef", "relay", "ridge", "ripple",
        "river", "rover", "ruby", "saddle", "saffron", "sage", "sapphire", "saturn", "scalar", "scribe",
        "sector", "seismic", "sentinel", "sequoia", "shadow", "shield", "sierra", "signal", "silicon", "silver",
        "slate", "solar", "solstice", "sonar", "spark", "spruce", "starlight", "stealth", "stellar", "strata",
        "stream", "summit", "sundial", "surge", "swift", "symbol", "syntax", "talon", "tarmac", "tempest",
        "tensor", "terra", "thicket", "thistle", "thunder", "timber", "titan", "topaz", "torch", "torrent",
        "tower", "tracer", "transit", "trench", "trident", "tundra", "turbine", "umber", "unity", "uplink",
        "valley", "valor", "valve", "vault", "vector", "velvet", "vertex", "vessel", "vigor", "violet",
        "vortex", "voyage", "warden", "watch", "willow", "window", "winter", "yarrow", "zenith", "zephyr"
    ]

    public static func generatePassword(
        length: Int = 20,
        includeLower: Bool = true,
        includeUpper: Bool = true,
        includeDigits: Bool = true,
        includeSymbols: Bool = true,
        avoidAmbiguous: Bool = true
    ) throws -> String {
        var pool: [Character] = []
        var requiredSets: [[Character]] = []
        if includeLower {
            let set = avoidAmbiguous ? lowercase : fullLower
            pool.append(contentsOf: set); requiredSets.append(set)
        }
        if includeUpper {
            let set = avoidAmbiguous ? uppercase : fullUpper
            pool.append(contentsOf: set); requiredSets.append(set)
        }
        if includeDigits {
            let set = avoidAmbiguous ? digits : fullDigits
            pool.append(contentsOf: set); requiredSets.append(set)
        }
        if includeSymbols {
            pool.append(contentsOf: symbols); requiredSets.append(symbols)
        }
        guard !pool.isEmpty else {
            throw OMNIOSCryptoError.invalidInput("Select at least one character class.")
        }
        let targetLen = max(requiredSets.count, min(128, length))
        var result: [Character] = []
        for set in requiredSets {
            result.append(set[try randomIndex(upperBound: set.count)])
        }
        while result.count < targetLen {
            result.append(pool[try randomIndex(upperBound: pool.count)])
        }
        // Fisher-Yates CSPRNG shuffle
        for i in stride(from: result.count - 1, through: 1, by: -1) {
            let j = try randomIndex(upperBound: i + 1)
            result.swapAt(i, j)
        }
        return String(result)
    }

    public static func generatePassphrase(wordCount: Int = 5, separator: String = "-", capitalize: Bool = true) throws -> String {
        let count = max(3, min(12, wordCount))
        var words: [String] = []
        for _ in 0..<count {
            let w = wordlist[try randomIndex(upperBound: wordlist.count)]
            words.append(capitalize ? w.capitalized : w)
        }
        return words.joined(separator: separator)
    }

    public static func generatePIN(digits count: Int = 6) throws -> String {
        let len = max(4, min(16, count))
        var out = ""
        for _ in 0..<len {
            out.append(String(try randomIndex(upperBound: 10)))
        }
        return out
    }

    public static func generateRecoveryCodes(count: Int = 8) throws -> [String] {
        let alphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        var codes: [String] = []
        for _ in 0..<count {
            var chars: [Character] = []
            for _ in 0..<8 {
                chars.append(alphabet[try randomIndex(upperBound: alphabet.count)])
            }
            let raw = String(chars)
            codes.append("\(raw.prefix(4))-\(raw.suffix(4))")
        }
        return codes
    }

    public static func estimateEntropyBits(_ password: String) -> Double {
        guard !password.isEmpty else { return 0 }
        var poolSize = 0
        if password.contains(where: { $0.isLowercase }) { poolSize += 26 }
        if password.contains(where: { $0.isUppercase }) { poolSize += 26 }
        if password.contains(where: { $0.isNumber }) { poolSize += 10 }
        if password.contains(where: { !$0.isLetter && !$0.isNumber && !$0.isWhitespace }) { poolSize += 32 }
        if password.contains(where: { $0.isWhitespace }) { poolSize += 1 }
        guard poolSize > 0 else { return 0 }
        return Double(password.count) * log2(Double(poolSize))
    }

    public static func audit(_ password: String) -> PasswordAuditResult {
        var findings: [String] = []
        let entropy = estimateEntropyBits(password)
        var score = Int(min(100, entropy * 1.15).rounded())

        if password.count < 8 {
            score -= 35
            findings.append("Shorter than 8 characters")
        } else if password.count < 12 {
            score -= 15
            findings.append("Consider 12+ characters")
        }

        let lower = password.lowercased()
        let common = ["password", "123456", "qwerty", "admin", "letmein", "welcome", "passw0rd"]
        if common.contains(where: { lower.contains($0) }) {
            score -= 40
            findings.append("Contains common weak pattern")
        }
        if Set(password).count <= max(2, password.count / 3) {
            score -= 15
            findings.append("Low character diversity / repeats")
        }
        if !password.contains(where: { $0.isNumber }) {
            findings.append("No digits")
        }
        if !password.contains(where: { !$0.isLetter && !$0.isNumber }) {
            findings.append("No symbols or spaces")
        }

        score = max(0, min(100, score))
        let label: String
        switch score {
        case 85...100: label = "Excellent"
        case 65..<85: label = "Strong"
        case 45..<65: label = "Moderate"
        default: label = "Weak"
        }
        return PasswordAuditResult(score: score, entropyBits: entropy, label: label, findings: findings)
    }

    public static func reuseFingerprint(_ password: String) -> String {
        String(CryptoEngine.hashHex(Data(("omnios.audit.v1:" + password).utf8)).prefix(16))
    }

    /// Unbiased rejection sampling using SecRandomCopyBytes
    private static func randomIndex(upperBound: Int) throws -> Int {
        guard upperBound > 0 else { return 0 }
        let bound = UInt32(upperBound)
        let threshold = (UInt32.max - bound + 1) % bound
        while true {
            let data = try CryptoEngine.randomBytes(count: 4)
            let value = data.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
            if value >= threshold {
                return Int(value % bound)
            }
        }
    }
}
