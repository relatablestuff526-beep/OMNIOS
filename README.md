# OMNIOS — The Everything Platform

A native **iOS 17+ / SwiftUI / SwiftData** modular offline-first command center integrating **68 divisions** (60 core + 8 expansion) with **zero API keys**, **zero mandatory cloud services**, **zero third-party packages**, and **strict data-provenance labeling**.

## Key Highlights

- **Design System**: Adaptive **Graphite Dark** and **Frost Light** themes, centralized design tokens (`DesignTokens.swift`), module-specific visual personalities, Reduce Motion support, Dynamic Type typography, and reusable Swift Charts components.
- **Command Center**: Dynamic header & live clock, Universal Search + Command Palette (`⌘K`), 5 dashboard layout presets (`Compact`, `Balanced`, `Information-Dense`, `Minimal`, `Custom`), persistent widget toggles/sizing/ordering, real device telemetry (`ProcessInfo`, `FileManager`, `UIDevice`, `NWPathMonitor`), and quick capture.
- **68 Native Divisions**: Productivity, Weather/Atmospheric Math, VaultOS Security (AES-256-GCM + Keychain + TOTP/HOTP + Ed25519 + `.omniosvault` backups), Finance/Business/Unit Shop, Health/Nutrition/Fitness, Maps/Geo/GPX/KML/GeoJSON, Emergency Preparedness, Developer Workbench (JSON/XML/Regex/JWT/Diff/Snippets), Diagnostics & Radio/RF Lab, Learning (SM-2 Flashcards, Exams, NaturalLanguage NLP/TTS, Knowledge Base), Files/PDF/ZIP/Image EXIF/Histogram/Audio Studio/Video Tools/Data Converter, Calculators/Graphing/Electronics/118-Element Periodic Table/Molar Mass/Regression/Simulations, CAD/STL 3D SceneKit Viewer, Design/WCAG Lab, Operations & Logistics/QR/Barcodes, Automation Studio, OMNI Intelligence, Universal Reporting (`PDF`, `CSV`, `JSON`, native OpenXML `.xlsx`), Local Intelligence, Permission Center, Custom Module Builder, plus **8 Expansion Divisions** (Maritime, Outdoor/Camping/Fishing, Pet Care, Career/PDF Resume, Energy/Solar, Mechanical/Civil, DB/NetAdmin CIDR/chmod, Accessibility/Morse Lab).
- **Zero External Dependencies**: 100% Apple native frameworks (`SwiftUI`, `SwiftData`, `CryptoKit`, `CommonCrypto`, `Security`, `LocalAuthentication`, `CoreLocation`, `CoreMotion`, `HealthKit`, `PDFKit`, `AVFoundation`, `CoreImage`, `ImageIO`, `SceneKit`, `NaturalLanguage`, `Charts`, `Network`, `WidgetKit`, `UserNotifications`).

## Building

Requires **Xcode 16+ / macOS 15+** and **XcodeGen**:

```bash
xcodegen generate
open OMNIOS.xcodeproj
```

Or run via GitHub Actions on `macos-15-intel` (`.github/workflows/ios-ci.yml`), which runs `OMNIOSTests` on an iOS Simulator, builds an unsigned `arm64` Release `.ipa`, and computes its `SHA-256` checksum.

## Verified Build Status

- **CI Run:** [#52805171460](https://github.com/relatablestuff526-beep/OMNIOS/actions/runs/52805171460) (`success`, `macos-15-intel`, commit `2013737`)
- **Unit Tests (`OMNIOSCoreTests`):** **21 / 21 passed**, 0 failures (4.243s)
- **UI Tests (`OMNIOSUITests`):** Built, not yet executed by CI (`-only-testing:OMNIOSTests`)
- **Unsigned IPA:** `OMNIOS-unsigned.ipa` (**3,084,018 bytes** · 2.94 MiB / 3.08 MB)
- **SHA-256:** `25c958b86cf5b0a485643039bc4c048630d7b475f8af76bfaa0a42997657cdf3`

## Documentation

- [ARCHITECTURE.md](Documentation/ARCHITECTURE.md)
- [FEATURE_REGISTRY.md](Documentation/FEATURE_REGISTRY.md)
- [IMPLEMENTATION_STATUS.json](Documentation/IMPLEMENTATION_STATUS.json)
- [SECURITY.md](Documentation/SECURITY.md)
- [PRIVACY.md](Documentation/PRIVACY.md)
- [TESTING.md](Documentation/TESTING.md)
- [KNOWN_LIMITATIONS.md](Documentation/KNOWN_LIMITATIONS.md)
