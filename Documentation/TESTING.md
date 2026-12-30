# Testing Strategy & Status

## Included Test Suites

### Unit & Integration Tests (`Tests/OMNIOSTests/OMNIOSCoreTests.swift`)
- Division registry completeness (68 unique divisions 1–68)
- AES-256-GCM round-trip, AAD mismatch, and bit-flip tamper rejection
- SHA-256 NIST vector (`"abc"`)
- PBKDF2 + AES-256-GCM `.omniosvault` backup round-trip and wrong-passphrase rejection
- Ed25519 keygen, signing, and tampered-message rejection
- RFC 4226 HOTP known vectors (`counter = 0, 1, 9`) + `otpauth://` URI parsing
- CSPRNG password/passphrase/PIN generation and weak-vs-strong audit scoring
- Shunting-yard AST expression evaluation (precedence, right-associative powers, degrees trig, `x` variable, malformed errors)
- Atmospheric physics reference checks (dew point at 100% RH, NWS wind chill, pressure altitude, runway crosswind)
- Geodesic Haversine (Detroit → Chicago) & DMS formatting
- Finance math (loan amortization, profit margin & markup)
- RF dipole length & Space circular/escape velocity (`√2` ratio)
- 118-element Periodic Table count & molar mass parser (`H2O`, `Ca(OH)2`, `C6H12O6`, invalid symbol)
- OLS linear regression (`slope`, `intercept`, `R²`)
- Temperature unit conversion, IPv4 CIDR `/24` subnetting, WCAG `#000`/`#FFF` 21:1 contrast
- JSON/XML validation, Regex matching, unverified JWT flag, LCS line diff
- Native PKZIP creation/listing & OpenXML `.xlsx` structure validation
- ASCII STL 20mm calibration cube (`12 tris`, `8.0 cm³`, `2400 mm²`)
- SM-2 spaced repetition intervals & lapse reset
- In-memory SwiftData persistence, UniversalSearch indexing, and AutomationEngine workflow execution

### UI Tests (`Tests/OMNIOSUITests/OMNIOSUITests.swift`)
- Launch verification (`OMNIOS // COMMAND CORE`)
- Primary 5-tab switching (`Divisions`, `Workspace`, `Activity`, `Settings`, `Command`)
- Command Palette opening check

## Current Execution Status

- **Local VM (Linux)**: Static structural & import audit passed (`0` errors).
- **iOS Simulator XCTest (`OMNIOSCoreTests`)**: **21 / 21 passed, 0 failures** in 4.243s on [CI Run #52805171460](https://github.com/relatablestuff526-beep/OMNIOS/actions/runs/52805171460) (`macos-15-intel`).
- **iOS Simulator XCUITest (`OMNIOSUITests`)**: Built, not yet executed by CI (`-only-testing:OMNIOSTests`).
