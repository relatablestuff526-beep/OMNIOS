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

## Honest Build Status

Source code, XcodeGen manifest, CI workflow, docs, and tests were authored and statically audited on a Linux VM without `swiftc` or `xcodebuild`. **No CI build or Simulator test execution has been confirmed yet** until this repository is pushed to GitHub and `.github/workflows/ios-ci.yml` executes on `macos-15-intel`.

## Documentation

- [ARCHITECTURE.md](Documentation/ARCHITECTURE.md)
- [FEATURE_REGISTRY.md](Documentation/FEATURE_REGISTRY.md)
- [IMPLEMENTATION_STATUS.json](Documentation/IMPLEMENTATION_STATUS.json)
- [SECURITY.md](Documentation/SECURITY.md)
- [PRIVACY.md](Documentation/PRIVACY.md)
- [TESTING.md](Documentation/TESTING.md)
- [KNOWN_LIMITATIONS.md](Documentation/KNOWN_LIMITATIONS.md)
