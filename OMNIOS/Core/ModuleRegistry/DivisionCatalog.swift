import Foundation

/// Central scalable registry of all 60 core divisions plus 8 expansion divisions (68 total).
/// Every division maps to a real, interactive SwiftUI destination with shared Core engines.
public enum DivisionCatalog {
    public static let all: [ModuleDescriptor] = [
        // 1-10
        ModuleDescriptor(
            id: "div01.productivity", divisionNumber: 1,
            name: "Productivity Command Center", shortName: "Productivity",
            subtitle: "Tasks, Kanban, projects, habits, goals & focus timers",
            description: "Full offline personal execution hub with subtasks, deadlines, recurring rules, Kanban columns, Pomodoro/focus sessions, habits, goals, notes, meeting notes, and productivity charts.",
            sector: .command, icon: "checkmark.shield.fill", route: .productivity,
            capabilities: ["Tasks & Subtasks", "Kanban Board", "Habits & Streaks", "Goals", "Notes & Meetings", "Pomodoro Timer", "Time Tracking"],
            dataModels: ["TaskRecord", "ProjectRecord", "NoteRecord", "HabitRecord", "GoalRecord", "TimeSessionRecord"],
            actions: ["New Task", "Start Focus", "Add Habit", "New Note"],
            keywords: ["todo", "kanban", "pomodoro", "routine", "checklist", "deadline", "calendar", "time block"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div02.weather", divisionNumber: 2,
            name: "Weather & Atmospheric Intel", shortName: "Weather Lab",
            subtitle: "Atmospheric calculators, storm logs, clouds & SKYWARN prep",
            description: "Deterministic meteorological calculators (dew point, RH, heat index, wind chill, wet-bulb, density altitude, lapse rate), observation logs, station inventory, cloud reference, and SKYWARN report builder. No live weather feed fabricated.",
            sector: .atmospheric, icon: "cloud.bolt.rain.fill", route: .weather,
            capabilities: ["Dew Point / RH", "Heat Index / Wind Chill", "Wet-Bulb", "Density Altitude", "Observation Logs", "Storm Logs", "Cloud Reference", "SKYWARN Builder"],
            dataModels: ["WeatherObservationRecord"],
            actions: ["Log Observation", "Compute Dew Point", "Build SKYWARN Report"],
            keywords: ["meteorology", "tornado", "storm", "pressure", "barometer", "lapse rate", "radar", "humidity"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div03.security", divisionNumber: 3,
            name: "Security & Privacy / VaultOS", shortName: "VaultOS",
            subtitle: "AES-256-GCM vault, TOTP/HOTP, crypto lab & encrypted backups",
            description: "Hardware-backed Keychain master key, Face ID/passcode unlock, encrypted passwords/notes/identities/cards, CSPRNG password/passphrase/PIN generator, RFC 6238/4226 authenticator, Crypto Lab, audit, expiring clipboard, and .omniosvault backups.",
            sector: .security, icon: "lock.shield.fill", route: .securityVault,
            capabilities: ["Password Manager", "Encrypted Notes", "Identity & Card Vault", "TOTP/HOTP Auth", "Password Audit", "Crypto Lab", "AES-256-GCM", "Encrypted Backups"],
            permissions: ["Face ID / Passcode"],
            dataModels: ["VaultItemRecord", "OTPAccountRecord"],
            actions: ["Unlock Vault", "Generate Password", "Add TOTP", "Audit Passwords"],
            keywords: ["password", "2fa", "totp", "hotp", "aes", "sha256", "pbkdf2", "hkdf", "hmac", "ed25519", "encrypt", "passphrase"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div04.finance", divisionNumber: 4,
            name: "Finance Command", shortName: "Finance",
            subtitle: "Ledger, budgets, net worth, loans, tax & manual FX",
            description: "Manual account records, transactions, cash flow & net worth charts, budgets, debt payoff, compound interest, loan amortization, tax estimator, profit margin, and manual currency conversion.",
            sector: .finance, icon: "chart.line.uptrend.xyaxis", route: .finance,
            capabilities: ["Accounts & Net Worth", "Transactions", "Budgets", "Loan Amortization", "Compound Interest", "Tax & Margin", "Manual FX"],
            dataModels: ["FinancialAccountRecord", "TransactionRecord", "BudgetRecord"],
            actions: ["Log Transaction", "Add Account", "Loan Calculator"],
            keywords: ["budget", "expense", "income", "debt", "savings", "subscription", "interest", "currency", "cash flow"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div05.health", divisionNumber: 5,
            name: "Health & Wellness", shortName: "Wellness",
            subtitle: "Logs, meds, hydration, sleep, trends & optional HealthKit",
            description: "Manual wellness tracker for activity, sleep, hydration, weight, heart rate, blood pressure, medications, and health journals with optional lazy HealthKit reading. Not a medical diagnosis tool.",
            sector: .health, icon: "heart.text.square.fill", route: .health,
            capabilities: ["Metric Logs", "Trend Charts", "Medications", "Hydration", "Health Journal", "Optional HealthKit"],
            permissions: ["HealthKit (optional)"],
            dataModels: ["HealthMetricRecord", "MedicationRecord"],
            actions: ["Log Weight", "Log Hydration", "Add Medication"],
            keywords: ["sleep", "water", "workout", "calories", "medication", "blood pressure", "wellness", "appointments"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div06.maps", divisionNumber: 6,
            name: "Maps & Navigation Utilities", shortName: "Maps & Geo",
            subtitle: "Coordinate converter, compass, geodesic math & GPX/KML/GeoJSON",
            description: "Offline DD/DMS/DDM/UTM coordinate conversions, Haversine geodesic distance/bearing/midpoint, CoreLocation/CoreMotion compass on demand, location bookmarks, and GPX/KML/GeoJSON import/export.",
            sector: .field, icon: "location.north.circle.fill", route: .mapsGeo,
            capabilities: ["DD/DMS/DDM/UTM", "Compass", "GPS Readout", "Distance & Bearing", "Waypoints", "GPX/KML/GeoJSON"],
            permissions: ["Location When In Use (optional)", "Motion (optional)"],
            dataModels: ["LocationBookmarkRecord"],
            actions: ["Save Waypoint", "Compute Bearing", "Export GPX"],
            keywords: ["gps", "coordinates", "utm", "bearing", "haversine", "gpx", "kml", "geojson", "altitude", "compass"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div07.files", divisionNumber: 7,
            name: "Files & Digital Organization", shortName: "Files Studio",
            subtitle: "Browser, PDF studio, OCR, ZIP archives, hashing & diff",
            description: "Sandboxed file browser, folder management, PDF creation/merge/split/text extraction, Vision OCR, ZIP creation/inspection, SHA-256 checksums, byte diff, and batch metadata inspection.",
            sector: .filesMedia, icon: "folder.fill.badge.gearshape", route: .files,
            capabilities: ["File Browser", "Folders", "PDF Create/Merge/Split", "PDF Text Extract", "Vision OCR", "ZIP Archives", "File Hash & Diff"],
            permissions: ["Camera (optional for scan)", "Photos (optional)"],
            actions: ["Create Folder", "Create PDF", "Build ZIP", "Compute Hash"],
            keywords: ["pdf", "zip", "ocr", "scan", "folder", "sha256", "metadata", "archive", "document"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div08.calculators", divisionNumber: 8,
            name: "Calculator Megacenter", shortName: "Calculators",
            subtitle: "Scientific, graphing, matrix, stats, TVM & 18 unit categories",
            description: "Real shunting-yard AST scientific expression evaluator, Swift Charts function grapher, statistics, quadratics, linear systems, calculus numeric derivative/integral, matrices, combinatorics, fractions, and 18-category unit converter.",
            sector: .scienceMath, icon: "plus.forwardslash.minus", route: .calculators,
            capabilities: ["Scientific AST Eval", "Graph Plotter", "Unit Converter", "Statistics", "Matrices", "Calculus", "Fractions & Ratios"],
            actions: ["Evaluate", "Plot Function", "Convert Units"],
            keywords: ["scientific", "graph", "matrix", "trig", "algebra", "derivative", "integral", "unit", "percentage", "sig figs"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div09.emergency", divisionNumber: 9,
            name: "Emergency & Preparedness", shortName: "Emergency",
            subtitle: "Plans, contacts, supply inventory, incident logs & safety refs",
            description: "Emergency contacts, evacuation/outage/comms plans, expiring supply inventory, preparedness checklists, incident logs/timelines, and offline First-Aid/CPR/Fire educational references. Does not replace emergency services.",
            sector: .field, icon: "cross.case.fill", route: .emergency,
            capabilities: ["Emergency Contacts", "Supply Inventory", "Incident Logs", "Evacuation Plans", "First-Aid Reference", "CPR Reference", "Expiration Tracking"],
            dataModels: ["InventoryItemRecord", "DomainLogRecord"],
            actions: ["Log Incident", "Add Supply", "Check Kit"],
            keywords: ["sos", "first aid", "cpr", "preparedness", "evacuation", "outage", "fire", "kit", "supplies"],
            provenance: .reference
        ),
        ModuleDescriptor(
            id: "div10.developer", divisionNumber: 10,
            name: "Developer Workbench", shortName: "Dev Bench",
            subtitle: "JSON, XML, Regex, JWT, diff, hashes, Base64, snippets & Markdown",
            description: "Terminal-styled offline engineering toolkit: JSON/XML format & validate, Regex matcher, Base64/URL/Hex/Binary, UUID, epoch converter, Hash/HMAC, JWT inspector (explicit unverified badge + optional HS256 check), PEM inspector, line diff, CSV tools, Markdown preview, and snippets.",
            sector: .developer, icon: "chevron.left.forwardslash.chevron.right", route: .developer,
            capabilities: ["JSON/XML Tools", "Regex Tester", "Encoding Suite", "JWT Inspector", "PEM Info", "Line Diff", "Code Snippets", "Markdown Preview"],
            dataModels: ["CodeSnippetRecord"],
            actions: ["Format JSON", "Test Regex", "Decode JWT", "Save Snippet"],
            keywords: ["json", "xml", "regex", "jwt", "base64", "uuid", "diff", "pem", "hex", "binary", "timestamp", "markdown", "curl"],
            provenance: .calculated
        ),
        // 11-20
        ModuleDescriptor(
            id: "div11.learning", divisionNumber: 11,
            name: "Learning & Knowledge", shortName: "Learning",
            subtitle: "SM-2 flashcards, quizzes, study plans, reading & bookmarks",
            description: "Spaced-repetition flashcards using the real SM-2 scheduling algorithm, practice quizzes, study notes, formula reference, and learning analytics.",
            sector: .knowledge, icon: "graduationcap.fill", route: .learning,
            capabilities: ["SM-2 Flashcards", "Decks CRUD", "Quizzes", "Study Statistics", "Formula Library"],
            dataModels: ["FlashcardRecord", "NoteRecord"],
            actions: ["Review Due Cards", "New Flashcard", "Take Quiz"],
            keywords: ["flashcard", "spaced repetition", "sm2", "study", "quiz", "vocabulary", "reading"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div12.travel", divisionNumber: 12,
            name: "Travel & Planning", shortName: "Travel",
            subtitle: "Itineraries, packing lists, budgets, docs & time zones",
            description: "Trip timelines, itinerary records, packing checklists, destination notes, lodging/transport logs, and world time-zone comparison.",
            sector: .operations, icon: "airplane.departure", route: .travel,
            capabilities: ["Trip Logs", "Itineraries", "Packing Lists", "Travel Budgets", "Time Zones"],
            dataModels: ["DomainLogRecord", "InventoryItemRecord"],
            actions: ["Log Trip", "Add Packing Item"],
            keywords: ["trip", "itinerary", "packing", "hotel", "flight", "timezone", "passport"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div13.home", divisionNumber: 13,
            name: "Home & Household", shortName: "Household",
            subtitle: "Chores, maintenance, appliances, warranties & optional HomeKit",
            description: "Household inventory, appliance/warranty records, maintenance logs, room organization, cleaning checklists, and lazy HomeKit integration gate.",
            sector: .operations, icon: "house.fill", route: .home,
            capabilities: ["Household Inventory", "Warranties", "Maintenance Logs", "Room Lists", "Optional HomeKit"],
            permissions: ["HomeKit (optional)"],
            dataModels: ["InventoryItemRecord", "DomainLogRecord"],
            actions: ["Add Appliance", "Log Maintenance"],
            keywords: ["chore", "warranty", "appliance", "cleaning", "homekit", "maintenance", "shopping"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div14.media", divisionNumber: 14,
            name: "Media Studio", shortName: "Media",
            subtitle: "Local library, tags, metadata, duplicate hashes & conversion",
            description: "Unified browser linking local photo, audio, and video assets with metadata inspection, SHA-256 duplicate checks, and offline batch conversion.",
            sector: .filesMedia, icon: "play.rectangle.on.rectangle.fill", route: .mediaStudio,
            capabilities: ["Media Browser", "Metadata", "Duplicate Detection", "Format Conversion"],
            permissions: ["Photos (optional)"],
            keywords: ["photo", "video", "audio", "duplicate", "playlist", "tag"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div15.diagnostics", divisionNumber: 15,
            name: "Network & Device Diagnostics", shortName: "Diagnostics",
            subtitle: "Live NWPathMonitor, IPs, CPU, RAM, storage, battery & DNS",
            description: "Honest on-device telemetry via NWPathMonitor, getifaddrs, ProcessInfo, FileManager, and UIDevice battery APIs, plus optional user-triggered DNS lookup.",
            sector: .developer, icon: "gauge.with.dots.needle.67percent", route: .diagnostics,
            capabilities: ["Connectivity Status", "Interface IPs", "Device & OS Info", "Storage Breakdown", "Battery Readout", "Optional DNS Probe"],
            permissions: ["Local Network (optional for diagnostics)"],
            actions: ["Refresh Telemetry", "Run DNS Lookup"],
            keywords: ["wifi", "ip", "dns", "latency", "battery", "storage", "ram", "cpu", "ios", "network"],
            provenance: .live
        ),
        ModuleDescriptor(
            id: "div16.radio", divisionNumber: 16,
            name: "Radio & Communications", shortName: "Radio Lab",
            subtitle: "RF wavelength, antenna, FSPL, Fresnel, VSWR, QSO logs & NOAA",
            description: "Offline RF engineering calculators (wavelength, half-wave dipole, quarter-wave vertical, FSPL, Fresnel zone, VSWR/return loss, link budget), QSO logbook, NOAA Weather Radio table, and amateur radio band references. No RF transmission.",
            sector: .field, icon: "antenna.radiowaves.left.and.right", route: .radio,
            capabilities: ["Wavelength / Freq", "Antenna Sizing", "FSPL / Link Budget", "VSWR / Return Loss", "QSO Logbook", "NOAA & Ham Refs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Compute Dipole", "Log QSO"],
            keywords: ["rf", "ham", "antenna", "dipole", "fresnel", "vswr", "noaa", "mhz", "ghz", "qso"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div17.personal", divisionNumber: 17,
            name: "Personal Life Management", shortName: "Personal",
            subtitle: "Journal, reflections, milestones, birthdays & life timeline",
            description: "Private local journaling, reflections, milestone tracking, important dates, relationship notes, and personal chronological archives.",
            sector: .command, icon: "person.text.rectangle.fill", route: .personalLife,
            capabilities: ["Private Journal", "Milestones", "Birthdays & Dates", "Reflections"],
            dataModels: ["NoteRecord", "DomainLogRecord"],
            actions: ["New Journal Entry", "Add Milestone"],
            keywords: ["journal", "diary", "birthday", "milestone", "relationship", "reflection"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div18.science", divisionNumber: 18,
            name: "Science & Astronomy", shortName: "Science",
            subtitle: "Constants, orbital math, Julian date, stars, planets & lab logs",
            description: "SI physical constants, solar system and star references, Kepler orbital period/velocity, Julian Date & Sidereal Time calculators, and experiment logs.",
            sector: .scienceMath, icon: "atom", route: .scienceAstronomy,
            capabilities: ["Physical Constants", "Solar System Ref", "Orbital Math", "Julian Date", "Experiment Logs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Compute Orbit", "Log Experiment"],
            keywords: ["physics", "astronomy", "orbit", "kepler", "star", "planet", "constants", "julian"],
            provenance: .reference
        ),
        ModuleDescriptor(
            id: "div19.time", divisionNumber: 19,
            name: "Time & Scheduling", shortName: "Time Suite",
            subtitle: "World clock, stopwatch, countdown, intervals & date math",
            description: "Precision stopwatch with laps, countdown timer, HIIT/interval timer, customizable world clock time-zone converter, and exact calendar date arithmetic.",
            sector: .command, icon: "timer", route: .timeScheduling,
            capabilities: ["World Clock", "Stopwatch + Laps", "Countdown Timer", "Interval Timer", "Date Arithmetic"],
            permissions: ["Notifications (optional for alerts)"],
            actions: ["Start Stopwatch", "Start Timer", "Convert Time Zone"],
            keywords: ["clock", "timer", "stopwatch", "interval", "timezone", "date", "countdown"],
            provenance: .live
        ),
        ModuleDescriptor(
            id: "div20.automation", divisionNumber: 20,
            name: "Automation & Personal Command", shortName: "Automation",
            subtitle: "Visual workflow builder, templates, triggers & run history",
            description: "Create validated multi-step cross-module workflows (create task, log activity, append note, schedule local notification, snapshot stats) with honest iOS background execution boundaries.",
            sector: .intelligence, icon: "gearshape.2.fill", route: .automation,
            capabilities: ["Workflow Builder", "Conditional Steps", "Templates", "Manual Execution", "Local Scheduling", "Run History"],
            permissions: ["Notifications (optional)"],
            dataModels: ["AutomationWorkflowRecord", "AutomationRunRecord"],
            actions: ["New Workflow", "Run Template"],
            keywords: ["workflow", "trigger", "automation", "shortcut", "schedule", "macro"],
            provenance: .offline
        ),
        // 21-30
        ModuleDescriptor(
            id: "div21.automotive", divisionNumber: 21,
            name: "Automotive", shortName: "Automotive",
            subtitle: "Vehicles, VIN records, fuel MPG, tires, service & repairs",
            description: "Track fuel fill-ups and computed MPG, tire rotations, maintenance schedules, repair receipts, and VIN notes locally.",
            sector: .operations, icon: "car.fill", route: .automotive,
            capabilities: ["Fuel / MPG Log", "Service History", "VIN Notes", "Tire & Oil Logs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Log Fuel", "Log Service"],
            keywords: ["car", "vehicle", "vin", "mpg", "fuel", "tire", "oil", "repair", "mileage"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div22.aviation", divisionNumber: 22,
            name: "Aviation", shortName: "Aviation",
            subtitle: "Density/pressure altitude, crosswind, METAR decoder & logs",
            description: "Flight-math calculators (density altitude, pressure altitude, crosswind/headwind components, TAS estimate, glide ratio), offline METAR decoder, phonetic alphabet, and flight logbook. Not certified operational navigation.",
            sector: .atmospheric, icon: "airplane", route: .aviation,
            capabilities: ["Density Altitude", "Pressure Altitude", "Crosswind Calc", "METAR Decoder", "Flight Log", "Phonetic Ref"],
            dataModels: ["DomainLogRecord"],
            actions: ["Decode METAR", "Compute Crosswind", "Log Flight"],
            keywords: ["flight", "metar", "taf", "crosswind", "altitude", "pilot", "runway", "icao"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div23.engineering", divisionNumber: 23,
            name: "Engineering & Construction", shortName: "Construction",
            subtitle: "Concrete, lumber, tile, paint, wire gauge & voltage drop",
            description: "Practical job-site calculators for concrete slabs/cylinders, paint & tile area with waste factor, lumber board-feet, and AWG wire ampacity/voltage drop.",
            sector: .scienceMath, icon: "hammer.fill", route: .engineering,
            capabilities: ["Concrete Volume", "Area & Waste", "Board-Feet", "AWG Voltage Drop", "Project Logs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Concrete Calc", "Voltage Drop"],
            keywords: ["concrete", "lumber", "tile", "paint", "wire", "awg", "construction", "blueprint"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div24.business", divisionNumber: 24,
            name: "Business Operations", shortName: "Business",
            subtitle: "Invoices w/ PDF export, quotes, orders, customers & margins",
            description: "Manage customers, suppliers, quotes, orders, and invoices with real SwiftUI PDF invoice generation, markup/margin calculators, and revenue summaries.",
            sector: .finance, icon: "briefcase.fill", route: .businessOps,
            capabilities: ["Invoices + PDF", "Quotes", "Orders", "Customers", "Suppliers", "Margin Calc"],
            dataModels: ["BusinessDocumentRecord"],
            actions: ["New Invoice", "Export Invoice PDF"],
            keywords: ["invoice", "quote", "client", "supplier", "order", "margin", "profit", "crm"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div25.logistics", divisionNumber: 25,
            name: "Logistics & Inventory", shortName: "Logistics",
            subtitle: "Stock, SKUs, low-stock alerts, shipments & QR/Barcode labels",
            description: "Warehouse stock tracking, bin locations, shipment records, dimensional weight calculator, and native CoreImage QR / Code 128 barcode label rendering.",
            sector: .operations, icon: "shippingbox.fill", route: .logistics,
            capabilities: ["Stock Ledger", "Low-Stock Alerts", "DIM Weight", "QR & Code128 Labels", "Shipments"],
            dataModels: ["InventoryItemRecord"],
            actions: ["Add Stock Item", "Generate Barcode"],
            keywords: ["warehouse", "sku", "barcode", "qr", "shipment", "package", "stock"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div26.legal", divisionNumber: 26,
            name: "Legal & Document Org", shortName: "Legal Org",
            subtitle: "Contracts, deadlines, case notes & SHA-256 evidence logs",
            description: "Structured case note organization, contract tracking, deadline reminders, and evidence inventory with integrity hashing. Not legal advice.",
            sector: .operations, icon: "scale.3d", route: .legal,
            capabilities: ["Case Notes", "Contract Logs", "Deadline Tracker", "Evidence Inventory"],
            dataModels: ["DomainLogRecord", "NoteRecord"],
            actions: ["Log Contract", "Add Evidence"],
            keywords: ["contract", "case", "evidence", "deadline", "legal", "compliance"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div27.agriculture", divisionNumber: 27,
            name: "Agriculture & Environment", shortName: "Agri & Env",
            subtitle: "Crops, soil NPK, irrigation volume, rainfall & fertilizer calc",
            description: "Planting schedules, crop & garden records, soil pH/NPK notes, rainfall logs, irrigation runtime estimation, and fertilizer dilution ratio math.",
            sector: .operations, icon: "leaf.fill", route: .agriculture,
            capabilities: ["Crop Records", "Rainfall Log", "Irrigation Calc", "Fertilizer Ratio", "Soil Notes"],
            dataModels: ["DomainLogRecord"],
            actions: ["Log Rainfall", "Irrigation Calc"],
            keywords: ["crop", "garden", "soil", "rain", "irrigation", "fertilizer", "npk", "farm"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div28.projects", divisionNumber: 28,
            name: "Project Management", shortName: "Projects",
            subtitle: "Milestones, Gantt-style timeline, budgets, tasks & risks",
            description: "Dedicated project tracking integrated with Productivity tasks, status filters, budget tracking, Gantt timeline bars, and risk logs.",
            sector: .command, icon: "chart.bar.doc.horizontal.fill", route: .projectMgmt,
            capabilities: ["Projects CRUD", "Milestones", "Gantt Timeline", "Budgets", "Task Links"],
            dataModels: ["ProjectRecord", "TaskRecord"],
            actions: ["New Project", "View Gantt"],
            keywords: ["gantt", "milestone", "kanban", "risk", "resource", "dependency", "roadmap"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div29.research", divisionNumber: 29,
            name: "Research & Data Analysis", shortName: "Data Lab",
            subtitle: "CSV parser, descriptive stats, linear regression & R² charts",
            description: "Paste or import CSV datasets to compute mean, median, std dev, variance, quartiles, min/max, OLS linear regression, R², and scatter/line charts offline.",
            sector: .scienceMath, icon: "tablecells.badge.ellipsis", route: .researchData,
            capabilities: ["CSV Analyzer", "Descriptive Stats", "Linear Regression", "R² & Residuals", "Charts"],
            actions: ["Analyze CSV", "Fit Regression"],
            keywords: ["csv", "statistics", "regression", "correlation", "data", "analysis", "scatter"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div30.assets", divisionNumber: 30,
            name: "Equipment & Asset Mgmt", shortName: "Assets",
            subtitle: "Serials, warranties, inspections & depreciation schedules",
            description: "Track capital equipment, serial numbers, inspection dates, and compute straight-line and double-declining-balance depreciation tables.",
            sector: .operations, icon: "wrench.and.screwdriver.fill", route: .assetMgmt,
            capabilities: ["Asset Register", "Serial & Warranty", "Inspections", "Depreciation Calc"],
            dataModels: ["InventoryItemRecord"],
            actions: ["Register Asset", "Compute Depreciation"],
            keywords: ["asset", "serial", "depreciation", "inspection", "equipment", "warranty"],
            provenance: .calculated
        ),
        // 31-40
        ModuleDescriptor(
            id: "div31.cad", divisionNumber: 31,
            name: "CAD & 3D Workshop", shortName: "3D / CAD",
            subtitle: "ASCII/Binary STL parser, SceneKit 3D viewer & filament calc",
            description: "Inspect real STL meshes (bounding box, triangle count, surface area, signed volume), orbit interactively in SceneKit, estimate filament mass/length/cost, and log prints.",
            sector: .scienceMath, icon: "cube.transparent.fill", route: .cadWorkshop,
            capabilities: ["STL Parser", "3D SceneKit Viewer", "Volume & Area", "Filament Estimator", "Print Logs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Inspect Sample Mesh", "Estimate Filament"],
            keywords: ["stl", "3d", "cad", "filament", "pla", "petg", "print", "mesh", "scenekit"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div32.electronics", divisionNumber: 32,
            name: "Electronics Laboratory", shortName: "Electronics",
            subtitle: "Ohm's law, resistor color codes, RC/RLC, dividers & battery",
            description: "Interactive 4-band resistor color decoder, Ohm's law & power triangle, voltage divider, LED current-limiting resistor, RC time constant, reactance, and battery runtime.",
            sector: .scienceMath, icon: "cpu.fill", route: .electronics,
            capabilities: ["Ohm's Law", "Resistor Decoder", "Voltage Divider", "RC / Cutoff Freq", "LED Resistor", "Battery Runtime"],
            actions: ["Decode Resistor", "Solve Ohm's Law"],
            keywords: ["resistor", "capacitor", "ohm", "led", "circuit", "divider", "battery", "pcb"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div33.space", divisionNumber: 33,
            name: "Space & Satellite Ops", shortName: "Space Ops",
            subtitle: "Orbital mechanics, Kepler solver, planets, stars & missions",
            description: "Circular/escape velocity, orbital period, ground-track speed, Hohmann delta-v estimate, planetary data catalog, bright stars, and historic mission references.",
            sector: .atmospheric, icon: "sparkles", route: .space,
            capabilities: ["Orbital Velocity", "Escape Velocity", "Hohmann Δv", "Planet Catalog", "Star Reference"],
            actions: ["Compute Orbit", "Browse Planets"],
            keywords: ["satellite", "orbit", "delta-v", "hohmann", "kepler", "planet", "space", "star"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div34.geo", divisionNumber: 34,
            name: "Geographic Intelligence", shortName: "Geo Intel",
            subtitle: "Geodesic polygon area, bearings, waypoints & GeoJSON/KML",
            description: "Uses the shared Geo engine for multi-point polygon area, destination-point projection, great-circle tracks, and GPX/KML/GeoJSON generation.",
            sector: .field, icon: "globe.americas.fill", route: .mapsGeo,
            capabilities: ["Polygon Area", "Destination Point", "GPX/KML/GeoJSON", "Bookmarks"],
            dataModels: ["LocationBookmarkRecord"],
            keywords: ["geodesic", "gis", "polygon", "great circle", "geojson", "kml"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div35.simulation", divisionNumber: 35,
            name: "Simulation Laboratory", shortName: "Sim Lab",
            subtitle: "Projectile motion, Monte Carlo π, logistic growth & scenarios",
            description: "Run deterministic physics projectile trajectories, Monte Carlo probability experiments, logistic population dynamics, and compound financial scenarios plotted in Swift Charts.",
            sector: .scienceMath, icon: "waveform.path.ecg.rectangle.fill", route: .physicsSim,
            capabilities: ["Projectile Motion", "Monte Carlo π", "Logistic Growth", "Scenario Compare"],
            actions: ["Run Simulation"],
            keywords: ["simulation", "physics", "monte carlo", "projectile", "population", "model"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div36.audio", divisionNumber: 36,
            name: "Audio & Recording Studio", shortName: "Audio Lab",
            subtitle: "Voice memo recorder, playback, live meter & library",
            description: "Record high-quality local AAC voice memos with AVAudioRecorder, inspect live dB metering, play back locally, manage recordings, and inspect duration/size metadata.",
            sector: .filesMedia, icon: "waveform", route: .audioStudio,
            capabilities: ["AVAudio Recording", "Playback", "Live Level Meter", "Audio Library", "Metadata"],
            permissions: ["Microphone (on demand)"],
            actions: ["Record Memo", "Play Audio"],
            keywords: ["voice", "record", "audio", "waveform", "mic", "memo", "podcast"],
            provenance: .live
        ),
        ModuleDescriptor(
            id: "div37.photo", divisionNumber: 37,
            name: "Photography & Imaging", shortName: "Photo Lab",
            subtitle: "Resize, compress, CoreImage filters, histogram & EXIF strip",
            description: "Pick local images to resize, convert JPEG/PNG, apply brightness/contrast/saturation/grayscale filters, compute real RGB/luminance histograms, inspect EXIF, and strip metadata.",
            sector: .filesMedia, icon: "camera.aperture", route: .photoImaging,
            capabilities: ["Resize & Compress", "Color Grading", "RGB Histogram", "EXIF Inspector", "EXIF Stripper"],
            permissions: ["Photos (on demand)"],
            actions: ["Pick Image", "Inspect EXIF", "Strip Metadata"],
            keywords: ["exif", "histogram", "crop", "resize", "compress", "jpeg", "png", "image"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div38.video", divisionNumber: 38,
            name: "Video Production", shortName: "Video Lab",
            subtitle: "AVAsset metadata, frame extraction, bitrates & storyboards",
            description: "Inspect video duration/resolution/codec/tracks, estimate storage bitrate sizes for 1080p/4K/ProRes projects, and manage production logs locally.",
            sector: .filesMedia, icon: "film.stack.fill", route: .videoStudio,
            capabilities: ["Bitrate/Size Estimator", "Timecode Math", "Video Projects", "AVAsset Inspector"],
            dataModels: ["DomainLogRecord"],
            actions: ["Estimate Storage", "Timecode Calc"],
            keywords: ["video", "bitrate", "timecode", "4k", "fps", "subtitle", "frame"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div39.exams", divisionNumber: 39,
            name: "Examination & Certification", shortName: "Exams",
            subtitle: "Practice quizzes, question banks, scoring & cert records",
            description: "Integrated quiz runner across STEM, Security, Aviation, and Radio topics with instant explanations, scoring history, and credential expiration tracking.",
            sector: .knowledge, icon: "rosette", route: .exams,
            capabilities: ["Practice Quizzes", "Instant Scoring", "Credential Logs", "Study Analytics"],
            dataModels: ["DomainLogRecord", "FlashcardRecord"],
            actions: ["Start Exam", "Log Credential"],
            keywords: ["exam", "test", "quiz", "certification", "credential", "license"],
            provenance: .reference
        ),
        ModuleDescriptor(
            id: "div40.omni", divisionNumber: 40,
            name: "OMNI Intelligence", shortName: "Omni Intel",
            subtitle: "Cross-module insights strictly from your real local records",
            description: "Aggregates completion rates, habit streaks, vault password health, budget utilization, low-stock items, due flashcards, and storage into one honest executive command digest.",
            sector: .intelligence, icon: "brain.head.profile", route: .omniIntelligence,
            capabilities: ["Cross-Module Digest", "Real Metrics Only", "Actionable Alerts", "Quick Jumps"],
            provenance: .calculated
        ),
        // 41-50
        ModuleDescriptor(
            id: "div41.nutrition", divisionNumber: 41,
            name: "Food & Nutrition", shortName: "Nutrition",
            subtitle: "Recipes, ingredient scaling, macro calculator & grocery list",
            description: "Store recipes with real macro calculations per serving, dynamically scale ingredient multipliers, compute BMR/TDEE estimates, and track meals.",
            sector: .health, icon: "fork.knife", route: .nutrition,
            capabilities: ["Recipe Library", "Serving Scaler", "Macro Totals", "TDEE / BMR Calc"],
            dataModels: ["RecipeRecord"],
            actions: ["Add Recipe", "Scale Servings"],
            keywords: ["recipe", "calories", "protein", "macro", "meal", "grocery", "tdee", "bmr"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div42.fitness", divisionNumber: 42,
            name: "Sports & Fitness", shortName: "Fitness",
            subtitle: "Workouts, 1RM Epley/Brzycki, pace, HR zones & VO2 est",
            description: "Log training sessions and calculate one-rep max, running pace/splits, Karvonen heart-rate zones, and BMI/body-comp references.",
            sector: .health, icon: "figure.run", route: .fitness,
            capabilities: ["Workout Log", "1RM Calculator", "Pace Splits", "HR Zones"],
            dataModels: ["DomainLogRecord", "HealthMetricRecord"],
            actions: ["Log Workout", "Compute 1RM"],
            keywords: ["workout", "gym", "1rm", "pace", "running", "heart rate", "vo2", "training"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div43.language", divisionNumber: 43,
            name: "Language & Communication", shortName: "Language",
            subtitle: "NaturalLanguage analysis, sentiment, entities, TTS & vocab",
            description: "On-device Apple NaturalLanguage script/language ID, tokenization, lexical sentiment, named-entity extraction, readability stats, word frequency, and AVSpeechSynthesizer TTS.",
            sector: .knowledge, icon: "character.book.closed.fill", route: .languageLab,
            capabilities: ["Language Detection", "Sentiment Analysis", "Entity Extraction", "Readability Stats", "Text-to-Speech"],
            actions: ["Analyze Text", "Speak Text"],
            keywords: ["language", "nlp", "tts", "speech", "sentiment", "vocabulary", "readability", "dictionary"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div44.design", divisionNumber: 44,
            name: "Design & Creative", shortName: "Design Lab",
            subtitle: "Hex/RGB/HSL palettes, WCAG contrast, gradients & SwiftUI code",
            description: "Build accessible color palettes with exact WCAG 2.1 contrast ratios (AA/AAA), inspect gradients, copy SwiftUI Color code, type scale ratios, and aspect ratios.",
            sector: .operations, icon: "paintpalette.fill", route: .designCreative,
            capabilities: ["WCAG Contrast", "Palette Builder", "Gradient Code Gen", "Aspect Ratio Calc", "Type Scale"],
            actions: ["Check Contrast", "Copy SwiftUI Code"],
            keywords: ["color", "hex", "wcag", "contrast", "gradient", "typography", "svg", "layout"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div45.math", divisionNumber: 45,
            name: "Mathematics Workbench", shortName: "Math Lab",
            subtitle: "Matrices, linear systems, calculus, quadratics & complex nums",
            description: "Direct access to OMNIOS's high-precision math workbench covering 2x2/3x3 matrices, numeric derivatives/integrals, polynomial roots, complex arithmetic, and primes.",
            sector: .scienceMath, icon: "x.squareroot", route: .mathematics,
            capabilities: ["Matrices", "Quadratics", "Calculus", "Complex Numbers", "Prime Factorization"],
            actions: ["Solve Equation", "Compute Matrix"],
            keywords: ["algebra", "calculus", "matrix", "complex", "prime", "polynomial", "equation"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div46.chemistry", divisionNumber: 46,
            name: "Chemistry & Biology", shortName: "Chem & Bio",
            subtitle: "Full 118-element periodic table, molar mass, pH & dilutions",
            description: "Searchable 118-element periodic table with atomic numbers/masses/categories, real chemical formula molar mass parser (e.g., Ca(OH)2, C6H12O6), C1V1=C2V2 dilution, pH, and ideal gas PV=nRT.",
            sector: .scienceMath, icon: "flask.fill", route: .chemistryBiology,
            capabilities: ["118-Element Table", "Molar Mass Parser", "C1V1=C2V2 Dilution", "pH Calculator", "Ideal Gas Law"],
            actions: ["Parse Formula", "Search Elements"],
            keywords: ["periodic table", "molar mass", "molecule", "ph", "dilution", "chemistry", "biology", "gas law"],
            provenance: .reference
        ),
        ModuleDescriptor(
            id: "div47.transport", divisionNumber: 47,
            name: "Transportation", shortName: "Transport",
            subtitle: "Trip logs, fuel cost split, ETA & vehicle comparisons",
            description: "Shared logistics & mileage logbook with trip fuel cost estimation, speed/distance/ETA math, and EV vs ICE cost-per-mile comparisons.",
            sector: .field, icon: "tram.fill", route: .transport,
            capabilities: ["Trip Cost Calc", "Speed/ETA", "EV vs ICE Compare", "Mileage Logs"],
            dataModels: ["DomainLogRecord"],
            actions: ["Compare Vehicles", "Log Trip"],
            keywords: ["mileage", "eta", "route", "commute", "ev", "fuel cost"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div48.events", divisionNumber: 48,
            name: "Event Management", shortName: "Events",
            subtitle: "Events, guest counts, budgets, schedules & QR check-in codes",
            description: "Organize events, headcount budgets, run-of-show timelines, and generate scannable offline QR check-in passes via CoreImage.",
            sector: .operations, icon: "ticket.fill", route: .events,
            capabilities: ["Events Log", "Budget Per Guest", "QR Check-in Pass", "Timeline Notes"],
            dataModels: ["DomainLogRecord"],
            actions: ["New Event", "Generate Check-in QR"],
            keywords: ["event", "guest", "seating", "ticket", "qr", "schedule", "party"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div49.householdFinance", divisionNumber: 49,
            name: "Household Finance & Shopping", shortName: "Smart Shop",
            subtitle: "Unit price comparator, bulk savings, purchases & warranties",
            description: "Compare multiple product sizes/prices side-by-side to identify true lowest unit cost, track purchases, and monitor warranties.",
            sector: .finance, icon: "cart.fill", route: .householdFinance,
            capabilities: ["Unit Price Compare", "Discount / Tax Calc", "Purchase History", "Warranties"],
            dataModels: ["TransactionRecord", "InventoryItemRecord"],
            actions: ["Compare Prices"],
            keywords: ["shopping", "unit price", "discount", "bulk", "warranty", "purchase"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div50.archive", divisionNumber: 50,
            name: "Digital Archive", shortName: "Archive",
            subtitle: "Searchable long-term records, collections & export bundles",
            description: "Structured long-term digital record keeping with SHA-256 checksums, archival tags, and full workspace JSON export portability.",
            sector: .filesMedia, icon: "archivebox.fill", route: .digitalArchive,
            capabilities: ["Archive Ledger", "Collections", "Export JSON", "Integrity Tags"],
            dataModels: ["DomainLogRecord"],
            actions: ["Archive Record", "Export Snapshot"],
            keywords: ["archive", "collection", "history", "backup", "export", "record"],
            provenance: .historical
        ),
        // 51-60
        ModuleDescriptor(
            id: "div51.dashboardBuilder", divisionNumber: 51,
            name: "Universal Dashboard Builder", shortName: "Dashboards",
            subtitle: "Configure Command Center layout, widget order, size & visibility",
            description: "Choose from Compact, Balanced, Information-Dense, Minimal, or Custom presets; toggle, reorder, and resize widgets stored persistently in SwiftData.",
            sector: .intelligence, icon: "rectangle.grid.2x2.fill", route: .dashboardBuilder,
            capabilities: ["5 Layout Presets", "Toggle Widgets", "Reorder Widgets", "Half/Full Sizing"],
            dataModels: ["DashboardWidgetRecord"],
            actions: ["Apply Preset", "Edit Layout"],
            keywords: ["dashboard", "widget", "layout", "customize", "grid"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div52.workflowDesigner", divisionNumber: 52,
            name: "Workflow Designer", shortName: "Workflows",
            subtitle: "Compose multi-step cross-module automations visually",
            description: "Direct visual step editor for building, validating, enabling, and executing OMNIOS Automation workflows.",
            sector: .intelligence, icon: "point.3.connected.trianglepath.dotted", route: .automation,
            capabilities: ["Visual Step Editor", "Validation", "Templates", "Execution Log"],
            dataModels: ["AutomationWorkflowRecord", "AutomationRunRecord"],
            keywords: ["designer", "flow", "node", "trigger", "action", "template"],
            provenance: .offline
        ),
        ModuleDescriptor(
            id: "div53.dataConverter", divisionNumber: 53,
            name: "Universal Data Converter", shortName: "Converter",
            subtitle: "CSV↔JSON, Base64, Hex, Binary, URL, units & text cases",
            description: "Fast offline bidirectional conversion workbench for structured text, encodings, numeric radices, line endings, and case styles.",
            sector: .filesMedia, icon: "arrow.triangle.2.circlepath.circle.fill", route: .dataConverter,
            capabilities: ["CSV ↔ JSON", "Base64 / Hex / Binary", "URL Encode", "Case & Sort Transforms"],
            actions: ["Convert Data"],
            keywords: ["convert", "csv", "json", "base64", "hex", "binary", "encode", "decode"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div54.knowledgeBase", divisionNumber: 54,
            name: "Offline Knowledge Base", shortName: "Knowledge",
            subtitle: "Curated offline reference encyclopedias & user docs",
            description: "Searchable bundled reference cards covering physics, chemistry, aviation, meteorology, radio, security, networking, emergency preparedness, and ASCII/HTTP codes.",
            sector: .knowledge, icon: "books.vertical.fill", route: .knowledgeBase,
            capabilities: ["Curated Articles", "Instant Search", "Categories", "User Notes"],
            keywords: ["reference", "wiki", "docs", "manual", "ascii", "http", "guide", "offline"],
            provenance: .reference
        ),
        ModuleDescriptor(
            id: "div55.timeline", divisionNumber: 55,
            name: "Universal Timeline", shortName: "Timeline",
            subtitle: "Chronological view uniting tasks, logs, notes & activity",
            description: "Aggregates real timestamps across tasks, observations, notes, transactions, health logs, and platform events into a single filterable timeline.",
            sector: .command, icon: "clock.arrow.2.circlepath", route: .timeline,
            capabilities: ["Cross-Module Feed", "Filters", "Search", "Date Grouping"],
            provenance: .historical
        ),
        ModuleDescriptor(
            id: "div56.smartInventory", divisionNumber: 56,
            name: "Smart Inventory Engine", shortName: "Inventory",
            subtitle: "Unified inventory across home, emergency, warehouse & assets",
            description: "Single high-performance engine powering physical/digital stock tracking, low-stock detection, valuation totals, expirations, and barcode labels.",
            sector: .operations, icon: "barcode.viewfinder", route: .logistics,
            capabilities: ["Multi-Domain Stock", "Valuation", "Expiration Alerts", "Barcode Labels"],
            dataModels: ["InventoryItemRecord"],
            keywords: ["inventory", "stock", "barcode", "qr", "valuation", "expiration"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div57.reporting", divisionNumber: 57,
            name: "Universal Reporting Engine", shortName: "Reports",
            subtitle: "Generate real PDF, CSV, JSON & XLSX reports from your data",
            description: "Build real multi-page styled PDF reports, valid CSV, JSON snapshots, and genuine OpenXML XLSX spreadsheets packaged natively offline via ZIP.",
            sector: .intelligence, icon: "doc.richtext.fill", route: .reporting,
            capabilities: ["PDF Reports", "CSV Export", "JSON Snapshot", "Native XLSX Export", "Share Sheet"],
            actions: ["Generate PDF Report", "Export XLSX", "Export CSV"],
            keywords: ["report", "pdf", "csv", "xlsx", "excel", "export", "summary"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div58.localIntel", divisionNumber: 58,
            name: "Local Intelligence Framework", shortName: "Local AI",
            subtitle: "On-device NLP classification, entities, sentiment & forecasting",
            description: "100% offline text classification, sentiment polarity, named-entity extraction, keyword density, and linear time-series trend forecasting with zero cloud AI.",
            sector: .intelligence, icon: "cpu", route: .localIntelligence,
            capabilities: ["On-Device NLP", "Sentiment Score", "Entity Tagging", "Linear Trend Forecast", "Zero Cloud AI"],
            actions: ["Run Local Analysis", "Forecast Series"],
            keywords: ["ai", "ml", "coreml", "nlp", "local", "forecast", "sentiment", "classify"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div59.deviceCenter", divisionNumber: 59,
            name: "Device Integration Center", shortName: "Integrations",
            subtitle: "On-demand status & lazy permissions for Apple frameworks",
            description: "Transparent permission hub for Face ID, Camera, Photos, Location, Motion, Microphone, Notifications, Speech, HealthKit, HomeKit, and Widgets. Never prompts on launch.",
            sector: .intelligence, icon: "switch.2", route: .deviceIntegrations,
            capabilities: ["Permission Status", "On-Demand Prompts", "Hardware Checks", "Honest Fallbacks"],
            actions: ["Check Permissions"],
            keywords: ["healthkit", "homekit", "location", "camera", "microphone", "permissions", "widgets"],
            provenance: .live
        ),
        ModuleDescriptor(
            id: "div60.customModules", divisionNumber: 60,
            name: "Custom Module Builder", shortName: "Module Builder",
            subtitle: "Design custom schemas, typed fields, CRUD forms & exports",
            description: "Define your own offline OMNIOS modules with custom names, icons, and typed fields (Text, Number, Date, Toggle, Notes). Automatically generates forms, lists, and CSV export.",
            sector: .intelligence, icon: "plus.square.dashed", route: .customModules,
            capabilities: ["Custom Schemas", "Typed Fields", "Dynamic Forms", "Record CRUD", "CSV Export"],
            dataModels: ["CustomModuleSchemaRecord", "CustomModuleEntryRecord"],
            actions: ["Create Custom Module"],
            keywords: ["custom", "builder", "schema", "form", "nocode", "database", "fields"],
            provenance: .userEntered
        ),

        // MARK: - Expansion Divisions (61–68: Unlimited Expansion Architecture)
        ModuleDescriptor(
            id: "div61.maritime", divisionNumber: 61,
            name: "Maritime & Boating", shortName: "Maritime",
            subtitle: "Knots/NM/ETA, Rule-of-Twelfths tides, float plans & buoys",
            description: "Expansion division: nautical speed/fuel/ETA calculator, Rule-of-Twelfths tide height estimator, buoy/COLREG quick reference, and vessel float/voyage logs.",
            sector: .expansion, icon: "ferry.fill", route: .maritime,
            capabilities: ["Nautical ETA & Fuel", "Tide Rule-of-Twelfths", "COLREG Ref", "Vessel Log"],
            dataModels: ["DomainLogRecord"],
            keywords: ["boat", "nautical", "knots", "tide", "marine", "buoy", "colreg"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div62.outdoor", divisionNumber: 62,
            name: "Outdoor, Camping & Fishing", shortName: "Outdoors",
            subtitle: "Naismith hike time, solar rise/set calc, gear lists & logs",
            description: "Expansion division: hiking ETA via Naismith's rule with elevation gain, astronomical local sunrise/sunset approximation, fishing catch logs, and camping pack checklist.",
            sector: .expansion, icon: "tent.fill", route: .outdoorCamping,
            capabilities: ["Naismith Hike Calc", "Solar Rise/Set Calc", "Gear Inventory", "Catch & Trail Logs"],
            dataModels: ["DomainLogRecord", "InventoryItemRecord"],
            keywords: ["camp", "hike", "trail", "fish", "sunrise", "sunset", "gear", "wildlife"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div63.pets", divisionNumber: 63,
            name: "Pet Management", shortName: "Pet Care",
            subtitle: "Profiles, vet visits, vaccine schedules, feeding & weight logs",
            description: "Expansion division: local records for pets, feeding amounts, medication/vaccine reminders, weight logs, and emergency vet contacts.",
            sector: .expansion, icon: "pawprint.fill", route: .pets,
            capabilities: ["Pet Records", "Vet & Vaccine Log", "Weight Tracking", "Feeding Notes"],
            dataModels: ["DomainLogRecord"],
            keywords: ["pet", "dog", "cat", "vet", "vaccine", "feeding"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div64.career", divisionNumber: 64,
            name: "Career & Resume Builder", shortName: "Career",
            subtitle: "Experience entries, STAR interview bank & PDF resume export",
            description: "Expansion division: build structured work history, skills, and STAR interview prep stories, then render a clean printable PDF resume completely offline.",
            sector: .expansion, icon: "person.badge.shield.checkmark.fill", route: .careerResume,
            capabilities: ["Resume Builder", "PDF Resume Export", "STAR Interview Bank", "Job Applications"],
            dataModels: ["DomainLogRecord"],
            actions: ["Export Resume PDF"],
            keywords: ["resume", "cv", "career", "interview", "job", "star", "skills"],
            provenance: .userEntered
        ),
        ModuleDescriptor(
            id: "div65.energy", divisionNumber: 65,
            name: "Energy & Solar Engineering", shortName: "Solar / Energy",
            subtitle: "Solar array sizing, battery banks, kWh cost & appliance loads",
            description: "Expansion division: calculate daily Wh loads, panel wattage with loss derating, LiFePO4/lead-acid battery bank Ah, inverter headroom, and utility cost savings.",
            sector: .expansion, icon: "sun.max.trianglebadge.exclamationmark.fill", route: .energySolar,
            capabilities: ["Solar Array Sizing", "Battery Bank Calc", "kWh Cost Estimator", "Load Logs"],
            dataModels: ["DomainLogRecord"],
            keywords: ["solar", "battery", "kwh", "energy", "inverter", "lifepo4", "watts", "offgrid"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div66.mechanical", divisionNumber: 66,
            name: "Mechanical & Civil Utilities", shortName: "Mech / Civil",
            subtitle: "Beam bending, gear ratios, torque/RPM, pipe flow & slope/grade",
            description: "Expansion division: simply-supported beam moment & deflection, gear train ratio/torque/speed, hydraulic flow velocity, Reynolds number, and civil slope/grade %.",
            sector: .expansion, icon: "gearshape.fill", route: .mechanicalCivil,
            capabilities: ["Beam Bending", "Gear Ratio & Torque", "Pipe Flow / Reynolds", "Slope & Grade"],
            keywords: ["beam", "gear", "torque", "rpm", "pipe", "reynolds", "slope", "civil", "mechanical"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div67.dbNetAdmin", divisionNumber: 67,
            name: "Database & Network Admin", shortName: "Net / DB Admin",
            subtitle: "IPv4 CIDR subnetting, chmod calc, cron parser & SQL/port ref",
            description: "Expansion division: exact IPv4 CIDR subnet calculator (network, broadcast, host range, netmask, wildcard), Unix chmod octal/rwx builder, cron expression inspector, TCP/UDP port table, and SQL cheat sheet.",
            sector: .expansion, icon: "server.rack", route: .dbNetAdmin,
            capabilities: ["IPv4 CIDR Calculator", "Unix chmod Builder", "Cron Inspector", "Port & SQL Reference"],
            keywords: ["cidr", "subnet", "ipv4", "chmod", "cron", "sql", "sqlite", "port", "sysadmin", "devops"],
            provenance: .calculated
        ),
        ModuleDescriptor(
            id: "div68.accessibility", divisionNumber: 68,
            name: "Accessibility & Assistive Lab", shortName: "Assistive",
            subtitle: "Magnifier card, Morse code audio/flash, haptics & contrast",
            description: "Expansion division: high-visibility large-type reading card, Morse code encoder/decoder + CoreHaptics/AVSpeech cueing, Dynamic Type preview, and WCAG ratio tester.",
            sector: .expansion, icon: "accessibility", route: .accessibilityKit,
            capabilities: ["Large-Print Card", "Morse Code Lab", "Dynamic Type Test", "Haptic Tester", "Contrast Check"],
            keywords: ["accessibility", "morse", "magnifier", "contrast", "voiceover", "haptics", "braille"],
            provenance: .offline
        )
    ]

    public static func descriptor(for id: String) -> ModuleDescriptor? {
        all.first { $0.id == id }
    }

    public static func descriptor(for route: ModuleRoute) -> ModuleDescriptor? {
        all.first { $0.route == route }
    }

    public static func modules(in sector: DivisionSector) -> [ModuleDescriptor] {
        all.filter { $0.sector == sector }
    }

    public static var totalDivisions: Int { all.count }
}
