import Foundation

public struct ChemicalElement: Identifiable, Hashable {
    public let id: Int
    public let symbol: String
    public let name: String
    public let atomicMass: Double
    public let category: String
    public var atomicNumber: Int { id }
}

public struct ReferenceArticle: Identifiable, Hashable {
    public let id: String
    public let category: String
    public let title: String
    public let tags: [String]
    public let content: String
}

public struct ExamQuestion: Identifiable {
    public let id = UUID()
    public let category: String
    public let prompt: String
    public let options: [String]
    public let correctIndex: Int
    public let explanation: String
}

public enum ReferenceLibrary {
    // Full 118-element IUPAC Periodic Table (standard atomic weights)
    public static let elements: [ChemicalElement] = [
        .init(id: 1, symbol: "H", name: "Hydrogen", atomicMass: 1.008, category: "Nonmetal"),
        .init(id: 2, symbol: "He", name: "Helium", atomicMass: 4.0026, category: "Noble Gas"),
        .init(id: 3, symbol: "Li", name: "Lithium", atomicMass: 6.94, category: "Alkali Metal"),
        .init(id: 4, symbol: "Be", name: "Beryllium", atomicMass: 9.0122, category: "Alkaline Earth"),
        .init(id: 5, symbol: "B", name: "Boron", atomicMass: 10.81, category: "Metalloid"),
        .init(id: 6, symbol: "C", name: "Carbon", atomicMass: 12.011, category: "Nonmetal"),
        .init(id: 7, symbol: "N", name: "Nitrogen", atomicMass: 14.007, category: "Nonmetal"),
        .init(id: 8, symbol: "O", name: "Oxygen", atomicMass: 15.999, category: "Nonmetal"),
        .init(id: 9, symbol: "F", name: "Fluorine", atomicMass: 18.998, category: "Halogen"),
        .init(id: 10, symbol: "Ne", name: "Neon", atomicMass: 20.180, category: "Noble Gas"),
        .init(id: 11, symbol: "Na", name: "Sodium", atomicMass: 22.990, category: "Alkali Metal"),
        .init(id: 12, symbol: "Mg", name: "Magnesium", atomicMass: 24.305, category: "Alkaline Earth"),
        .init(id: 13, symbol: "Al", name: "Aluminum", atomicMass: 26.982, category: "Post-Transition"),
        .init(id: 14, symbol: "Si", name: "Silicon", atomicMass: 28.085, category: "Metalloid"),
        .init(id: 15, symbol: "P", name: "Phosphorus", atomicMass: 30.974, category: "Nonmetal"),
        .init(id: 16, symbol: "S", name: "Sulfur", atomicMass: 32.06, category: "Nonmetal"),
        .init(id: 17, symbol: "Cl", name: "Chlorine", atomicMass: 35.45, category: "Halogen"),
        .init(id: 18, symbol: "Ar", name: "Argon", atomicMass: 39.948, category: "Noble Gas"),
        .init(id: 19, symbol: "K", name: "Potassium", atomicMass: 39.098, category: "Alkali Metal"),
        .init(id: 20, symbol: "Ca", name: "Calcium", atomicMass: 40.078, category: "Alkaline Earth"),
        .init(id: 21, symbol: "Sc", name: "Scandium", atomicMass: 44.956, category: "Transition"),
        .init(id: 22, symbol: "Ti", name: "Titanium", atomicMass: 47.867, category: "Transition"),
        .init(id: 23, symbol: "V", name: "Vanadium", atomicMass: 50.942, category: "Transition"),
        .init(id: 24, symbol: "Cr", name: "Chromium", atomicMass: 51.996, category: "Transition"),
        .init(id: 25, symbol: "Mn", name: "Manganese", atomicMass: 54.938, category: "Transition"),
        .init(id: 26, symbol: "Fe", name: "Iron", atomicMass: 55.845, category: "Transition"),
        .init(id: 27, symbol: "Co", name: "Cobalt", atomicMass: 58.933, category: "Transition"),
        .init(id: 28, symbol: "Ni", name: "Nickel", atomicMass: 58.693, category: "Transition"),
        .init(id: 29, symbol: "Cu", name: "Copper", atomicMass: 63.546, category: "Transition"),
        .init(id: 30, symbol: "Zn", name: "Zinc", atomicMass: 65.38, category: "Transition"),
        .init(id: 31, symbol: "Ga", name: "Gallium", atomicMass: 69.723, category: "Post-Transition"),
        .init(id: 32, symbol: "Ge", name: "Germanium", atomicMass: 72.630, category: "Metalloid"),
        .init(id: 33, symbol: "As", name: "Arsenic", atomicMass: 74.922, category: "Metalloid"),
        .init(id: 34, symbol: "Se", name: "Selenium", atomicMass: 78.971, category: "Nonmetal"),
        .init(id: 35, symbol: "Br", name: "Bromine", atomicMass: 79.904, category: "Halogen"),
        .init(id: 36, symbol: "Kr", name: "Krypton", atomicMass: 83.798, category: "Noble Gas"),
        .init(id: 37, symbol: "Rb", name: "Rubidium", atomicMass: 85.468, category: "Alkali Metal"),
        .init(id: 38, symbol: "Sr", name: "Strontium", atomicMass: 87.62, category: "Alkaline Earth"),
        .init(id: 39, symbol: "Y", name: "Yttrium", atomicMass: 88.906, category: "Transition"),
        .init(id: 40, symbol: "Zr", name: "Zirconium", atomicMass: 91.224, category: "Transition"),
        .init(id: 41, symbol: "Nb", name: "Niobium", atomicMass: 92.906, category: "Transition"),
        .init(id: 42, symbol: "Mo", name: "Molybdenum", atomicMass: 95.95, category: "Transition"),
        .init(id: 43, symbol: "Tc", name: "Technetium", atomicMass: 98.0, category: "Transition"),
        .init(id: 44, symbol: "Ru", name: "Ruthenium", atomicMass: 101.07, category: "Transition"),
        .init(id: 45, symbol: "Rh", name: "Rhodium", atomicMass: 102.91, category: "Transition"),
        .init(id: 46, symbol: "Pd", name: "Palladium", atomicMass: 106.42, category: "Transition"),
        .init(id: 47, symbol: "Ag", name: "Silver", atomicMass: 107.87, category: "Transition"),
        .init(id: 48, symbol: "Cd", name: "Cadmium", atomicMass: 112.41, category: "Transition"),
        .init(id: 49, symbol: "In", name: "Indium", atomicMass: 114.82, category: "Post-Transition"),
        .init(id: 50, symbol: "Sn", name: "Tin", atomicMass: 118.71, category: "Post-Transition"),
        .init(id: 51, symbol: "Sb", name: "Antimony", atomicMass: 121.76, category: "Metalloid"),
        .init(id: 52, symbol: "Te", name: "Tellurium", atomicMass: 127.60, category: "Metalloid"),
        .init(id: 53, symbol: "I", name: "Iodine", atomicMass: 126.90, category: "Halogen"),
        .init(id: 54, symbol: "Xe", name: "Xenon", atomicMass: 131.29, category: "Noble Gas"),
        .init(id: 55, symbol: "Cs", name: "Cesium", atomicMass: 132.91, category: "Alkali Metal"),
        .init(id: 56, symbol: "Ba", name: "Barium", atomicMass: 137.33, category: "Alkaline Earth"),
        .init(id: 57, symbol: "La", name: "Lanthanum", atomicMass: 138.91, category: "Lanthanide"),
        .init(id: 58, symbol: "Ce", name: "Cerium", atomicMass: 140.12, category: "Lanthanide"),
        .init(id: 59, symbol: "Pr", name: "Praseodymium", atomicMass: 140.91, category: "Lanthanide"),
        .init(id: 60, symbol: "Nd", name: "Neodymium", atomicMass: 144.24, category: "Lanthanide"),
        .init(id: 61, symbol: "Pm", name: "Promethium", atomicMass: 145.0, category: "Lanthanide"),
        .init(id: 62, symbol: "Sm", name: "Samarium", atomicMass: 150.36, category: "Lanthanide"),
        .init(id: 63, symbol: "Eu", name: "Europium", atomicMass: 151.96, category: "Lanthanide"),
        .init(id: 64, symbol: "Gd", name: "Gadolinium", atomicMass: 157.25, category: "Lanthanide"),
        .init(id: 65, symbol: "Tb", name: "Terbium", atomicMass: 158.93, category: "Lanthanide"),
        .init(id: 66, symbol: "Dy", name: "Dysprosium", atomicMass: 162.50, category: "Lanthanide"),
        .init(id: 67, symbol: "Ho", name: "Holmium", atomicMass: 164.93, category: "Lanthanide"),
        .init(id: 68, symbol: "Er", name: "Erbium", atomicMass: 167.26, category: "Lanthanide"),
        .init(id: 69, symbol: "Tm", name: "Thulium", atomicMass: 168.93, category: "Lanthanide"),
        .init(id: 70, symbol: "Yb", name: "Ytterbium", atomicMass: 173.05, category: "Lanthanide"),
        .init(id: 71, symbol: "Lu", name: "Lutetium", atomicMass: 174.97, category: "Lanthanide"),
        .init(id: 72, symbol: "Hf", name: "Hafnium", atomicMass: 178.49, category: "Transition"),
        .init(id: 73, symbol: "Ta", name: "Tantalum", atomicMass: 180.95, category: "Transition"),
        .init(id: 74, symbol: "W", name: "Tungsten", atomicMass: 183.84, category: "Transition"),
        .init(id: 75, symbol: "Re", name: "Rhenium", atomicMass: 186.21, category: "Transition"),
        .init(id: 76, symbol: "Os", name: "Osmium", atomicMass: 190.23, category: "Transition"),
        .init(id: 77, symbol: "Ir", name: "Iridium", atomicMass: 192.22, category: "Transition"),
        .init(id: 78, symbol: "Pt", name: "Platinum", atomicMass: 195.08, category: "Transition"),
        .init(id: 79, symbol: "Au", name: "Gold", atomicMass: 196.97, category: "Transition"),
        .init(id: 80, symbol: "Hg", name: "Mercury", atomicMass: 200.59, category: "Transition"),
        .init(id: 81, symbol: "Tl", name: "Thallium", atomicMass: 204.38, category: "Post-Transition"),
        .init(id: 82, symbol: "Pb", name: "Lead", atomicMass: 207.2, category: "Post-Transition"),
        .init(id: 83, symbol: "Bi", name: "Bismuth", atomicMass: 208.98, category: "Post-Transition"),
        .init(id: 84, symbol: "Po", name: "Polonium", atomicMass: 209.0, category: "Post-Transition"),
        .init(id: 85, symbol: "At", name: "Astatine", atomicMass: 210.0, category: "Halogen"),
        .init(id: 86, symbol: "Rn", name: "Radon", atomicMass: 222.0, category: "Noble Gas"),
        .init(id: 87, symbol: "Fr", name: "Francium", atomicMass: 223.0, category: "Alkali Metal"),
        .init(id: 88, symbol: "Ra", name: "Radium", atomicMass: 226.0, category: "Alkaline Earth"),
        .init(id: 89, symbol: "Ac", name: "Actinium", atomicMass: 227.0, category: "Actinide"),
        .init(id: 90, symbol: "Th", name: "Thorium", atomicMass: 232.04, category: "Actinide"),
        .init(id: 91, symbol: "Pa", name: "Protactinium", atomicMass: 231.04, category: "Actinide"),
        .init(id: 92, symbol: "U", name: "Uranium", atomicMass: 238.03, category: "Actinide"),
        .init(id: 93, symbol: "Np", name: "Neptunium", atomicMass: 237.0, category: "Actinide"),
        .init(id: 94, symbol: "Pu", name: "Plutonium", atomicMass: 244.0, category: "Actinide"),
        .init(id: 95, symbol: "Am", name: "Americium", atomicMass: 243.0, category: "Actinide"),
        .init(id: 96, symbol: "Cm", name: "Curium", atomicMass: 247.0, category: "Actinide"),
        .init(id: 97, symbol: "Bk", name: "Berkelium", atomicMass: 247.0, category: "Actinide"),
        .init(id: 98, symbol: "Cf", name: "Californium", atomicMass: 251.0, category: "Actinide"),
        .init(id: 99, symbol: "Es", name: "Einsteinium", atomicMass: 252.0, category: "Actinide"),
        .init(id: 100, symbol: "Fm", name: "Fermium", atomicMass: 257.0, category: "Actinide"),
        .init(id: 101, symbol: "Md", name: "Mendelevium", atomicMass: 258.0, category: "Actinide"),
        .init(id: 102, symbol: "No", name: "Nobelium", atomicMass: 259.0, category: "Actinide"),
        .init(id: 103, symbol: "Lr", name: "Lawrencium", atomicMass: 266.0, category: "Actinide"),
        .init(id: 104, symbol: "Rf", name: "Rutherfordium", atomicMass: 267.0, category: "Transition"),
        .init(id: 105, symbol: "Db", name: "Dubnium", atomicMass: 268.0, category: "Transition"),
        .init(id: 106, symbol: "Sg", name: "Seaborgium", atomicMass: 269.0, category: "Transition"),
        .init(id: 107, symbol: "Bh", name: "Bohrium", atomicMass: 270.0, category: "Transition"),
        .init(id: 108, symbol: "Hs", name: "Hassium", atomicMass: 277.0, category: "Transition"),
        .init(id: 109, symbol: "Mt", name: "Meitnerium", atomicMass: 278.0, category: "Transition"),
        .init(id: 110, symbol: "Ds", name: "Darmstadtium", atomicMass: 281.0, category: "Transition"),
        .init(id: 111, symbol: "Rg", name: "Roentgenium", atomicMass: 282.0, category: "Transition"),
        .init(id: 112, symbol: "Cn", name: "Copernicium", atomicMass: 285.0, category: "Transition"),
        .init(id: 113, symbol: "Nh", name: "Nihonium", atomicMass: 286.0, category: "Post-Transition"),
        .init(id: 114, symbol: "Fl", name: "Flerovium", atomicMass: 289.0, category: "Post-Transition"),
        .init(id: 115, symbol: "Mc", name: "Moscovium", atomicMass: 290.0, category: "Post-Transition"),
        .init(id: 116, symbol: "Lv", name: "Livermorium", atomicMass: 293.0, category: "Post-Transition"),
        .init(id: 117, symbol: "Ts", name: "Tennessine", atomicMass: 294.0, category: "Halogen"),
        .init(id: 118, symbol: "Og", name: "Oganesson", atomicMass: 294.0, category: "Noble Gas")
    ]

    public static let physicalConstants: [(name: String, symbol: String, value: String)] = [
        ("Speed of light (vacuum)", "c", "299,792,458 m/s"),
        ("Gravitational constant", "G", "6.67430×10⁻¹¹ m³·kg⁻¹·s⁻²"),
        ("Standard gravity", "g₀", "9.80665 m/s²"),
        ("Planck constant", "h", "6.62607015×10⁻³⁴ J·s"),
        ("Boltzmann constant", "kB", "1.380649×10⁻²³ J/K"),
        ("Avogadro constant", "NA", "6.02214076×10²³ mol⁻¹"),
        ("Universal gas constant", "R", "8.314462618 J/(mol·K)"),
        ("Elementary charge", "e", "1.602176634×10⁻¹⁹ C"),
        ("Stefan-Boltzmann constant", "σ", "5.670374×10⁻⁸ W/(m²·K⁴)"),
        ("Vacuum permittivity", "ε₀", "8.8541878×10⁻¹² F/m"),
        ("Vacuum permeability", "μ₀", "1.256637×10⁻⁶ H/m"),
        ("Electron rest mass", "me", "9.1093837×10⁻³¹ kg"),
        ("Proton rest mass", "mp", "1.6726219×10⁻²⁷ kg"),
        ("Standard atmosphere", "atm", "101,325 Pa (29.9213 inHg)"),
        ("Astronomical Unit", "AU", "149,597,870.7 km"),
        ("Light-year", "ly", "9.4607×10¹² km")
    ]

    public static let noaaWeatherRadioChannels: [(channel: String, freqMHz: String)] = [
        ("WX1", "162.550"), ("WX2", "162.400"), ("WX3", "162.475"), ("WX4", "162.425"),
        ("WX5", "162.450"), ("WX6", "162.500"), ("WX7", "162.525")
    ]

    public static let amateurBands: [(band: String, freq: String, modeNote: String)] = [
        ("160m", "1.800–2.000 MHz", "MF Nighttime DX"),
        ("80m", "3.500–4.000 MHz", "Regional night/NVIS"),
        ("40m", "7.000–7.300 MHz", "All-day regional/DX"),
        ("20m", "14.000–14.350 MHz", "Premier daytime DX"),
        ("15m", "21.000–21.450 MHz", "Solar-max DX"),
        ("10m", "28.000–29.700 MHz", "Daytime / FM repeaters"),
        ("6m", "50.0–54.0 MHz", "Magic band sporadic-E"),
        ("2m", "144–148 MHz", "VHF local FM / APRS 144.39"),
        ("70cm", "420–450 MHz", "UHF FM repeaters / satellites")
    ]

    public static let solarSystemPlanets: [(name: String, distAU: String, radiusKM: String, day: String, moons: String)] = [
        ("Mercury", "0.39 AU", "2,440 km", "58.6 d", "0"),
        ("Venus", "0.72 AU", "6,052 km", "-243 d", "0"),
        ("Earth", "1.00 AU", "6,371 km", "23h 56m", "1"),
        ("Mars", "1.52 AU", "3,390 km", "24h 37m", "2"),
        ("Jupiter", "5.20 AU", "69,911 km", "9h 55m", "95"),
        ("Saturn", "9.58 AU", "58,232 km", "10h 33m", "146"),
        ("Uranus", "19.2 AU", "25,362 km", "-17h 14m", "28"),
        ("Neptune", "30.1 AU", "24,622 km", "16h 06m", "16")
    ]

    public static let cloudTypes: [(name: String, level: String, note: String)] = [
        ("Cirrus (Ci)", "High >20k ft", "Wispy ice crystals; fair weather or approaching warm front."),
        ("Cirrostratus (Cs)", "High >20k ft", "Thin sheet producing halos; precipitation often within 24h."),
        ("Altocumulus (Ac)", "Mid 6.5–20k ft", "Layered puffs; castellanus signals mid-level instability."),
        ("Altostratus (As)", "Mid 6.5–20k ft", "Gray sheet dimming sun; steady rain/snow possible."),
        ("Cumulus (Cu)", "Low <6.5k ft", "Puffy fair-weather clouds; towering Cu precedes storms."),
        ("Stratus (St)", "Low <6.5k ft", "Flat uniform deck; drizzle or fog aloft."),
        ("Stratocumulus (Sc)", "Low <6.5k ft", "Patchy gray/white rolls; weak vertical motion."),
        ("Nimbostratus (Ns)", "Low–Mid", "Thick dark rain/snow blanket without lightning."),
        ("Cumulonimbus (Cb)", "Vertical", "Thunderstorm anvil cloud; hail, gusts, lightning, tornadoes.")
    ]

    public static let commonPorts: [(port: String, proto: String, service: String)] = [
        ("22", "TCP", "SSH / SFTP"), ("53", "UDP/TCP", "DNS"), ("80", "TCP", "HTTP"),
        ("123", "UDP", "NTP"), ("443", "TCP/UDP", "HTTPS / QUIC"), ("5432", "TCP", "PostgreSQL"),
        ("3306", "TCP", "MySQL"), ("6379", "TCP", "Redis"), ("8080", "TCP", "HTTP Alt"),
        ("51820", "UDP", "WireGuard")
    ]

    public static let awgTable: [(awg: String, ohmsPer1000Ft: Double, ampacityNote: String)] = [
        ("14 AWG", 2.525, "15 A residential branch"), ("12 AWG", 1.588, "20 A residential branch"),
        ("10 AWG", 0.999, "30 A circuits"), ("8 AWG", 0.628, "40–50 A circuits"),
        ("6 AWG", 0.395, "55–65 A feeders"), ("4 AWG", 0.249, "70–85 A feeders")
    ]

    public static let natoPhonetic: [String: String] = [
        "A":"Alfa","B":"Bravo","C":"Charlie","D":"Delta","E":"Echo","F":"Foxtrot","G":"Golf",
        "H":"Hotel","I":"India","J":"Juliett","K":"Kilo","L":"Lima","M":"Mike","N":"November",
        "O":"Oscar","P":"Papa","Q":"Quebec","R":"Romeo","S":"Sierra","T":"Tango","U":"Uniform",
        "V":"Victor","W":"Whiskey","X":"X-ray","Y":"Yankee","Z":"Zulu"
    ]

    public static let morseCode: [Character: String] = [
        "A":".-","B":"-...","C":"-.-.","D":"-..","E":".","F":"..-.","G":"--.","H":"....","I":"..",
        "J":".---","K":"-.-","L":".-..","M":"--","N":"-.","O":"---","P":".--.","Q":"--.-","R":".-.",
        "S":"...","T":"-","U":"..-","V":"...-","W":".--","X":"-..-","Y":"-.--","Z":"--..",
        "0":"-----","1":".----","2":"..---","3":"...--","4":"....-","5":".....",
        "6":"-....","7":"--...","8":"---..","9":"----."
    ]

    public static let articles: [ReferenceArticle] = [
        ReferenceArticle(id: "kb.efscale", category: "Meteorology", title: "Enhanced Fujita (EF) Tornado Scale", tags: ["tornado", "wind", "storm"], content: "EF0: 65–85 mph (light damage)\nEF1: 86–110 mph (moderate)\nEF2: 111–135 mph (considerable)\nEF3: 136–165 mph (severe)\nEF4: 166–200 mph (devastating)\nEF5: >200 mph (incredible).\nNote: Ratings are assigned by NWS post-event damage surveys, never solely by radar."),
        ReferenceArticle(id: "kb.skywarn", category: "Meteorology", title: "SKYWARN Severe Report Format", tags: ["skywarn", "hail", "wind", "report"], content: "Report WHAT, WHERE, and WHEN: event type (tornado, wall cloud, hail size vs coin/ball, measured vs estimated wind gust, flooding depth), precise distance/direction from a known landmark, and observation time. Never place yourself in danger to gather a report."),
        ReferenceArticle(id: "kb.firstaid", category: "Emergency", title: "First-Aid & Hands-Only CPR Reference", tags: ["cpr", "first aid", "bleeding", "emergency"], content: "EDUCATIONAL REFERENCE ONLY — always call 911 or local emergency services immediately.\n\nHands-Only CPR (Adult): Check scene safety & responsiveness -> call emergency services & send for AED -> push hard and fast in center of chest at 100–120 compressions/min, ~2 in (5 cm) depth, allowing full recoil.\n\nSevere Bleeding: Apply firm direct pressure with clean gauze; do not remove soaked pads, add more on top."),
        ReferenceArticle(id: "kb.fire", category: "Emergency", title: "Fire Extinguisher Classes & PASS", tags: ["fire", "safety", "pass"], content: "Class A: Ordinary combustibles (wood, paper)\nClass B: Flammable liquids\nClass C: Energized electrical\nClass D: Combustible metals\nClass K: Kitchen oils/fats.\n\nPASS Method: Pull pin, Aim at base, Squeeze handle, Sweep side to side. Evacuate immediately if fire spreads."),
        ReferenceArticle(id: "kb.crypto", category: "Security", title: "Modern Cryptographic Primitives Guide", tags: ["aes", "sha256", "pbkdf2", "ed25519", "security"], content: "Confidentiality + Integrity: AES-256-GCM (authenticated encryption; never reuse nonces).\nHashing: SHA-256 / SHA-384 / SHA-512.\nKey Derivation: PBKDF2-HMAC-SHA256 (120k+ rounds for backups) or HKDF-SHA256 for high-entropy keys.\nSignatures: Ed25519 (Curve25519) for compact fast signing.\nRandomness: SecRandomCopyBytes CSPRNG only."),
        ReferenceArticle(id: "kb.http", category: "Developer", title: "Common HTTP Status Codes", tags: ["http", "api", "status", "web"], content: "200 OK · 201 Created · 204 No Content\n301 Moved Permanently · 304 Not Modified\n400 Bad Request · 401 Unauthorized · 403 Forbidden · 404 Not Found · 409 Conflict · 429 Too Many Requests\n500 Internal Server Error · 502 Bad Gateway · 503 Service Unavailable"),
        ReferenceArticle(id: "kb.sql", category: "Developer", title: "SQLite / SQL Quick Reference", tags: ["sql", "database", "sqlite"], content: "SELECT col, COUNT(*) FROM tbl WHERE active = 1 GROUP BY col HAVING COUNT(*) > 1 ORDER BY 2 DESC LIMIT 20;\nINDEX: CREATE INDEX idx_name ON tbl(col);\nTRANSACTION: BEGIN; ... COMMIT; (or ROLLBACK;)\nUPSERT: INSERT INTO t(id,v) VALUES(1,'a') ON CONFLICT(id) DO UPDATE SET v=excluded.v;"),
        ReferenceArticle(id: "kb.colreg", category: "Maritime", title: "Buoyage & COLREG Right-of-Way Quick Ref", tags: ["boat", "buoy", "marine", "navigation"], content: "US Lateral Markers (IALA-B): Red Right Returning (keep red nuns/lights on starboard when returning from sea). Green cans/lights on port.\nLights at night: Starboard = Green, Port = Red, Stern = White, Masthead = White.\nAlways keep a proper lookout and consult official nautical charts.")
    ]

    public static let examQuestions: [ExamQuestion] = [
        ExamQuestion(category: "Security", prompt: "Which encryption mode provides both confidentiality and integrity authentication?", options: ["AES-256-ECB", "AES-256-GCM", "AES-256-CBC (unauthenticated)", "Base64"], correctIndex: 1, explanation: "AES-GCM is an AEAD cipher combining encryption with a GHASH authentication tag."),
        ExamQuestion(category: "Meteorology", prompt: "What does a dew point equal to the air temperature indicate?", options: ["0% relative humidity", "100% relative humidity / saturation", "Strong downdraft", "Clear dry air"], correctIndex: 1, explanation: "When temperature equals dew point, the air is saturated (RH = 100%)."),
        ExamQuestion(category: "Radio", prompt: "Approximate length of a half-wave resonant dipole in feet is given by:", options: ["234 / f(MHz)", "468 / f(MHz)", "300 / f(GHz)", "984 / f(MHz)"], correctIndex: 1, explanation: "468 / f(MHz) accounts for wire velocity factor (~0.95) for a half-wave dipole."),
        ExamQuestion(category: "Aviation", prompt: "Higher air temperature and lower barometric pressure cause density altitude to:", options: ["Decrease", "Increase (worse climb performance)", "Stay constant", "Become negative"], correctIndex: 1, explanation: "Hot, thin air raises density altitude, reducing engine, propeller, and wing performance."),
        ExamQuestion(category: "Developer", prompt: "Does Base64-decoding a JWT payload prove the token is authentic?", options: ["Yes, if JSON parses cleanly", "No — signature must be verified cryptographically", "Yes, if exp is in the future", "Only on HTTPS"], correctIndex: 1, explanation: "Anyone can forge Base64URL JSON. Signature verification against a trusted key is mandatory."),
        ExamQuestion(category: "Physics", prompt: "Earth escape velocity relative to circular orbital velocity at the same radius is:", options: ["Equal (1×)", "√2 times (≈1.414×)", "2 times", "π times"], correctIndex: 1, explanation: "v_escape = √(2GM/r) = √2 · v_circular.")
    ]
}
