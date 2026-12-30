# OMNIOS Feature Registry (68 Divisions)

Status key:
- `Source Complete (Pending CI)` — Full interactive SwiftUI view, shared Core engine, and/or SwiftData persistence implemented; awaiting `macos-15-intel` Xcode compilation & Simulator testing.
- `Platform-Restricted / Opt-In` — Real wrapper & honest fallback implemented; full capability depends on signed Apple hardware entitlements or physical sensors.

| # | Division | View / File | Core Capabilities | Status |
|---|---|---|---|---|
| 01 | Productivity Command Center | `ProductivitySuiteView.swift` | Tasks, subtasks schema, recurrence, Kanban, habits, goals, notes, Pomodoro, stopwatch, world clock, date math | Source Complete (Pending CI) |
| 02 | Weather & Atmospheric Intel | `WeatherCommandView.swift` | Dew point, RH, heat index, wind chill, wet-bulb, density alt, obs/storm logs, clouds, EF scale | Source Complete (Pending CI) |
| 03 | Security & Privacy / VaultOS | `SecurityVaultView.swift` | Keychain master key, Face ID gate, AES-256-GCM vault, TOTP/HOTP, CSPRNG generators, Crypto Lab, Ed25519, audit, `.omniosvault` | Source Complete (Pending CI) |
| 04 | Finance Command | `FinanceBusinessView.swift` | Accounts, net worth, transactions, DonutChart, loans, compound interest, margin/markup, manual FX | Source Complete (Pending CI) |
| 05 | Health & Wellness | `HealthWellnessView.swift` | Wellness logs, trend chart, hydration, meds, lazy HealthKit availability check | Source Complete (Pending CI) / Opt-In HealthKit |
| 06 | Maps & Navigation Utilities | `MapsGeoView.swift` | On-demand CoreLocation GPS/heading, DD/DMS/UTM, Haversine, bearing, bookmarks, GPX/KML/GeoJSON | Source Complete (Pending CI) |
| 07 | Files & Digital Organization | `FilesMediaView.swift` | Sandboxed browser, folders, PDF create/merge/split/extract engine, PKZIP, SHA-256 hashing | Source Complete (Pending CI) |
| 08 | Calculator Megacenter | `CalculatorScienceView.swift` | Shunting-yard AST evaluator, function grapher, quadratic solver, 18 unit categories | Source Complete (Pending CI) |
| 09 | Emergency & Preparedness | `EmergencyView.swift` | Supply inventory, incident timeline, First-Aid/CPR/Fire education & disclaimer | Source Complete (Pending CI) |
| 10 | Developer Workbench | `DeveloperWorkbenchView.swift` | JSON/XML, Regex, Base64/Hex/URL/Binary, UUID, Epoch, JWT unverified+HS256, LCS Diff, snippets | Source Complete (Pending CI) |
| 11 | Learning & Knowledge | `LearningKnowledgeView.swift` | SM-2 spaced-repetition flashcards & decks | Source Complete (Pending CI) |
| 12 | Travel & Planning | `OperationsDomainView.swift` | Trip logs & notes | Source Complete (Pending CI) |
| 13 | Home & Household | `OperationsDomainView.swift` | Maintenance/appliance logs (optional HomeKit listed in Permission Center) | Source Complete (Pending CI) / Opt-In HomeKit |
| 14 | Media Studio | `FilesMediaView.swift` | Unified local file/photo/audio/video workbench | Source Complete (Pending CI) |
| 15 | Network & Device Diagnostics | `DiagnosticsRadioView.swift` | Live NWPathMonitor, getifaddrs, CPU/RAM/disk/battery, optional manual DNS | Source Complete (Pending CI) |
| 16 | Radio & Communications | `DiagnosticsRadioView.swift` | Wavelength, dipole, FSPL, Fresnel, VSWR/return loss, QSO logs, NOAA & ham refs | Source Complete (Pending CI) |
| 17 | Personal Life Management | `ProductivitySuiteView.swift` | Journal category notes & goals | Source Complete (Pending CI) |
| 18 | Science & Astronomy | `CalculatorScienceView.swift` | CODATA constants & orbital math links | Source Complete (Pending CI) |
| 19 | Time & Scheduling | `ProductivitySuiteView.swift` | World clock, stopwatch+laps, Pomodoro timer, date math | Source Complete (Pending CI) |
| 20 | Automation & Command | `AutomationStudioView.swift` | Templates, custom step builder, validator, conditional execution, run history | Source Complete (Pending CI) |
| 21 | Automotive | `OperationsDomainView.swift` | Fuel/MPG calculator & vehicle service logs | Source Complete (Pending CI) |
| 22 | Aviation | `WeatherCommandView.swift` | Density/pressure alt, crosswind calc, METAR decoder, flight log | Source Complete (Pending CI) |
| 23 | Engineering & Construction | `OperationsDomainView.swift` | Concrete slab/80lb bags, AWG wire table, project logs | Source Complete (Pending CI) |
| 24 | Business Operations | `FinanceBusinessView.swift` | Invoices/Quotes/Orders/Clients + PDF invoice export | Source Complete (Pending CI) |
| 25 | Logistics & Inventory | `LogisticsInventoryView.swift` | SKU ledger, low-stock metrics, DIM weight, QR/Code128 labels | Source Complete (Pending CI) |
| 26 | Legal & Document Org | `OperationsDomainView.swift` | Case/contract logs with SHA-256 hash tags & disclaimer | Source Complete (Pending CI) |
| 27 | Agriculture & Environment | `OperationsDomainView.swift` | Irrigation volume calculator & crop/soil logs | Source Complete (Pending CI) |
| 28 | Project Management | `ProductivitySuiteView.swift` | Projects CRUD, budgets, visual progress/Gantt bars | Source Complete (Pending CI) |
| 29 | Research & Data Analysis | `CalculatorScienceView.swift` | CSV parser, descriptive stats, OLS linear regression, R², scatter plot | Source Complete (Pending CI) |
| 30 | Equipment & Asset Mgmt | `OperationsDomainView.swift` | Straight-line depreciation schedule & asset logs | Source Complete (Pending CI) |
| 31 | CAD & 3D Workshop | `CADWorkshopView.swift` | ASCII/Binary STL parser, SceneKit 3D orbit viewer, volume/area, filament calc | Source Complete (Pending CI) |
| 32 | Electronics Laboratory | `CalculatorScienceView.swift` | Ohm's law, 4-band resistor color decoder, battery runtime | Source Complete (Pending CI) |
| 33 | Space & Satellite Ops | `WeatherCommandView.swift` | Orbital/escape velocity, period, Julian Date, Hohmann Δv, planet catalog | Source Complete (Pending CI) |
| 34 | Geographic Intelligence | `MapsGeoView.swift` | Shared geodesic, DMS/UTM & GPX/KML/GeoJSON tools | Source Complete (Pending CI) |
| 35 | Simulation Laboratory | `CalculatorScienceView.swift` | Projectile motion plot & Monte Carlo π estimator | Source Complete (Pending CI) |
| 36 | Audio & Recording Studio | `FilesMediaView.swift` | AVAudioRecorder AAC memos & playback | Source Complete (Pending CI) |
| 37 | Photography & Imaging | `FilesMediaView.swift` | PhotosPicker, color controls, luminance histogram, EXIF inspect/strip | Source Complete (Pending CI) |
| 38 | Video Production | `FilesMediaView.swift` | Bitrate storage & total-frames estimator | Source Complete (Pending CI) |
| 39 | Examination & Certification | `LearningKnowledgeView.swift` | Practice quiz runner w/ explanations & score tracking | Source Complete (Pending CI) |
| 40 | OMNI Intelligence | `OmniIntelligenceView.swift` | Real cross-module SwiftData executive digest & bar chart | Source Complete (Pending CI) |
| 41 | Food & Nutrition | `HealthWellnessView.swift` | BMR/TDEE calculator, recipe library & serving scaler | Source Complete (Pending CI) |
| 42 | Sports & Fitness | `HealthWellnessView.swift` | Epley 1RM, running pace/speed, HR zones | Source Complete (Pending CI) |
| 43 | Language & Communication | `LearningKnowledgeView.swift` | Apple NaturalLanguage ID, sentiment, entities, keywords & AVSpeech TTS | Source Complete (Pending CI) |
| 44 | Design & Creative | `DesignCreativeView.swift` | WCAG 2.1 contrast checker, aspect ratio reducer, modular type scale | Source Complete (Pending CI) |
| 45 | Mathematics Workbench | `CalculatorScienceView.swift` | Function plotter & quadratic solver | Source Complete (Pending CI) |
| 46 | Chemistry & Biology | `CalculatorScienceView.swift` | 118-element Periodic Table, molar mass parser, C₁V₁=C₂V₂ dilution | Source Complete (Pending CI) |
| 47 | Transportation | `OperationsDomainView.swift` | Fuel/trip cost estimator & mileage logs | Source Complete (Pending CI) |
| 48 | Event Management | `OperationsDomainView.swift` | Event logs & scannable QR check-in pass generator | Source Complete (Pending CI) |
| 49 | Household Finance & Shop | `FinanceBusinessView.swift` | Unit price comparator & savings percentage | Source Complete (Pending CI) |
| 50 | Digital Archive | `OperationsDomainView.swift` | Long-term searchable records with SHA-256 hash tags | Source Complete (Pending CI) |
| 51 | Universal Dashboard Builder | `DashboardBuilderView.swift` | Layout presets, toggle/resize/reorder persistent widgets | Source Complete (Pending CI) |
| 52 | Workflow Designer | `AutomationStudioView.swift` | Shared automation composer & run log | Source Complete (Pending CI) |
| 53 | Universal Data Converter | `FilesMediaView.swift` | CSV→JSON, Base64, Hex, uppercase, line sort | Source Complete (Pending CI) |
| 54 | Offline Knowledge Base | `LearningKnowledgeView.swift` | Searchable bundled encyclopedia | Source Complete (Pending CI) |
| 55 | Universal Timeline | `UniversalTimelineView.swift` | Cross-module chronological feed | Source Complete (Pending CI) |
| 56 | Smart Inventory Engine | `LogisticsInventoryView.swift` | Multi-domain inventory, valuation, barcodes | Source Complete (Pending CI) |
| 57 | Universal Reporting Engine | `ReportingStudioView.swift` | Real PDF, CSV, JSON & OpenXML `.xlsx` exports | Source Complete (Pending CI) |
| 58 | Local Intelligence Framework | `LocalIntelligenceView.swift` | On-device NLP classification & linear trend forecast | Source Complete (Pending CI) |
| 59 | Device Integration Center | `DeviceIntegrationsView.swift` | Live lazy permission checks & notification trigger | Source Complete (Pending CI) |
| 60 | Custom Module Builder | `CustomModuleBuilderView.swift` | User-defined schemas, dynamic forms & CRUD | Source Complete (Pending CI) |
| 61 | Maritime & Boating | `ExpansionDivisionView.swift` | Nautical ETA, Rule-of-Twelfths tide, COLREG ref | Source Complete (Pending CI) |
| 62 | Outdoor, Camping & Fishing | `ExpansionDivisionView.swift` | Naismith hike time, solar sunrise/sunset approx | Source Complete (Pending CI) |
| 63 | Pet Management | `ExpansionDivisionView.swift` | Vet, vaccine, feeding & weight logs | Source Complete (Pending CI) |
| 64 | Career & Resume Builder | `ExpansionDivisionView.swift` | Offline PDF resume builder & export | Source Complete (Pending CI) |
| 65 | Energy & Solar Engineering | `ExpansionDivisionView.swift` | Solar array wattage & 48V LiFePO4 battery sizing | Source Complete (Pending CI) |
| 66 | Mechanical & Civil Utilities | `ExpansionDivisionView.swift` | Beam moment PL/4, gear ratio, slope/grade % | Source Complete (Pending CI) |
| 67 | DB & Network Admin | `ExpansionDivisionView.swift` | IPv4 CIDR subnetting, Unix chmod builder, TCP/UDP ports | Source Complete (Pending CI) |
| 68 | Accessibility & Assistive | `ExpansionDivisionView.swift` | Morse encoder, high-contrast card, haptic tester | Source Complete (Pending CI) |
