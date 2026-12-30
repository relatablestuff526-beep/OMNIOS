# Known Limitations & Platform Restrictions

1. **No Live External Feeds**: Weather radar, satellite imagery, live stock/FX quotes, live traffic/routing, and cloud AI are intentionally absent to preserve strict offline, zero-API-key integrity. Values are never fabricated.
2. **iOS Background Automation**: iOS prohibits arbitrary continuous background scripts. Automation workflows run on manual user trigger or schedule local `UNTimeIntervalNotificationTrigger` reminders only.
3. **Unsigned Builds & Entitlements**: `.github/workflows/ios-ci.yml` packages an unsigned `arm64` `.ipa` (`CODE_SIGNING_ALLOWED=NO`). Installing onto a physical iPhone requires sideloading/re-signing with an Apple Developer certificate. HealthKit, HomeKit, and shared App Group WidgetKit containers require matching signed entitlements on device; the widget currently uses `UserDefaults.standard` safely without requiring an unsigned App Group entitlement.
4. **HealthKit & HomeKit**: Optional frameworks are gated behind availability checks and never prompted automatically at launch. Full accessory/record sync requires signed entitlements on physical hardware.
5. **No RF Transmission**: Radio & Communications Lab is strictly reference, calculation, and logging — iPhones cannot transmit amateur radio frequencies.
6. **Non-Certified Safety / Medical / Legal / Aviation**: Emergency references, health logs, legal document tools, and aviation flight math are personal/educational utilities only.
7. **ZIP Method**: `ArchiveEngine` uses PKZIP `STORE` (uncompressed with IEEE CRC-32) for zero-dependency reliability and valid `.xlsx` packaging. Deflate compression can be added via `zlib` in a future iteration.
8. **Current Verification Status**: Codebase authored on Ubuntu Linux without Xcode; compilation, Simulator XCTest results, UI screenshot inspection, and `.ipa` checksum await the first `macos-15-intel` GitHub Actions run.
