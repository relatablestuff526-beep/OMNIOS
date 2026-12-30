# Security Architecture (VaultOS)

## Primitives Used

- **Master Key Storage**: Random 256-bit key generated once on-device via `SecRandomCopyBytes` and stored in iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. Zero hardcoded encryption keys exist anywhere in source code.
- **Record Encryption**: `CryptoKit` **AES-256-GCM** (`AES.GCM.seal` / `open`) with combined nonce + ciphertext + authentication tag.
- **Authenticated Encrypted Backups**: `.omniosvault` envelope using **PBKDF2-HMAC-SHA256** (120,000 iterations, random 32-byte salt via CommonCrypto `CCKeyDerivationPBKDF`) feeding **AES-256-GCM** with explicit AAD (`OMNIOS.v1.encrypted-backup`).
- **Digital Signatures**: **Ed25519** (`Curve25519.Signing`) keygen, signing, and verification.
- **Hashing & MAC**: **SHA-256 / SHA-384 / SHA-512**, **HMAC**, **HKDF-SHA256**, and constant-time equality checks.
- **Authenticators**: **RFC 4226 HOTP** and **RFC 6238 TOTP** (`SHA1`/`SHA256`/`SHA512`, 6/8 digits, `otpauth://` URI parsing). Secret seeds are stored encrypted in SwiftData.
- **CSPRNG Generators**: Rejection-sampled unbiased password, passphrase, PIN, and recovery-code generation via `SecRandomCopyBytes`.
- **Clipboard Hygiene**: `UIPasteboard.general.setItems` with `.localOnly: true` and configurable `.expirationDate` TTL (default 45s).
- **Search Isolation**: `UniversalSearchEngine` never decrypts or indexes VaultOS secret plaintext payloads.
- **JWT Honesty**: `CodeToolsEngine.inspectJWT` explicitly warns that Base64URL decoding does not verify authenticity; optional local HS256 verification uses constant-time comparison.

## Honest Limitations

- On iOS devices/simulators **without** a device passcode configured, `VaultAuthService` displays an explicit warning and unlocks the local Keychain session key directly for development testing.
- Standard APFS/NAND flash wear leveling means OMNIOS makes **no claim** of forensic physical block overwrite ("secure deletion") beyond removing references from SwiftData/Keychain/sandbox files.
- Secret logging is prohibited; no Vault plaintext is passed to `print`/`os_log`.
- **Security audit status**: Implemented natively using Apple frameworks; requires execution of `OMNIOSTests` and security review on real hardware before storing critical production credentials.
