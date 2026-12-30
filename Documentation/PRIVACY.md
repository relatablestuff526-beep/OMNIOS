# Privacy Policy (Local-First)

- **Data Collection**: **None.** OMNIOS includes zero analytics SDKs, zero crash-reporting trackers, zero advertising identifiers, and zero telemetry beacons.
- **Storage**: All tasks, notes, transactions, logs, flashcards, inventory items, files, and encrypted vault entries are stored strictly on-device in SwiftData, Keychain, and the sandboxed app Documents directory.
- **Accounts & API Keys**: Zero user accounts required. Zero API keys embedded or requested.
- **Permissions**: Every sensitive permission (Face ID, Camera, Photos, Location, Microphone, Motion, Notifications, HealthKit, HomeKit, Speech) is requested strictly **on demand** when a user activates the corresponding feature — never at launch.
- **Optional Network Actions**: The Diagnostics module contains a manual user-triggered DNS lookup (`getaddrinfo`). No automatic background network calls are performed.
