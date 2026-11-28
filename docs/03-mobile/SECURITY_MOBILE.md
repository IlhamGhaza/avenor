# AVENOR Mobile — Security Requirements

Server-side controls (RBAC, tenant isolation, file validation, rate limiting) are the real boundary. The app's job is to protect data on the device, in transit, and to never pretend the UI is a security control (brief §6).

| ID | Requirement | Implementation |
|---|---|---|
| SEC-01 | Tokens only in secure storage | `flutter_secure_storage` (Android Keystore-backed, iOS Keychain `first_unlock_this_device`); never in SharedPreferences, logs or crash reports |
| SEC-02 | Short-lived access token, rotating refresh token | Single-flight refresh in Dio interceptor; refresh token rotation; on reuse detection server revokes session → app signs out |
| SEC-03 | Encrypted local DB | SQLCipher; 256-bit random key per DB in secure storage (ADR-016) |
| SEC-04 | Evidence files on device | App documents dir (sandboxed, excluded from iCloud/Google backup via `android:allowBackup="false"` / `NSURLIsExcludedFromBackupKey`); deleted after cleanup window |
| SEC-05 | TLS only | No cleartext (`usesCleartextTraffic=false`, ATS default). Certificate pinning: optional, decide before prod (pins rotate with CDN) — record in DECISIONS |
| SEC-06 | No secrets in repo | `env/*.json` non-secret only; CI secrets for signing, Firebase, store keys; `git-secrets`/gitleaks in CI |
| SEC-07 | Authorization never in UI only | `PermissionService` hides; every 403 handled (AUTHORIZATION_MATRIX §3) |
| SEC-08 | Tenant isolation on device | DB per user+org; org switch closes DB; caches keyed by org |
| SEC-09 | Input validation | Client validation for UX; server is authoritative |
| SEC-10 | File validation before upload | MIME sniffing (magic bytes) + size limit from server config; HEIC converted to JPEG; EXIF stripped of everything but orientation in the derivative (GPS kept separately as metadata with consent) |
| SEC-11 | Secure document access | Documents fetched via short-lived signed URLs; downloaded PDFs stored in app dir; sharing uses OS share sheet with explicit user action |
| SEC-12 | Logging hygiene | Redact `Authorization`, tokens, passwords, signature images, emails/phones; HTTP body logging only in dev |
| SEC-13 | Biometric unlock (optional) | `local_auth` gates opening the app after N minutes in background; it unlocks local access only — the server session is still required |
| SEC-14 | Screenshots | Allowed by default (site evidence workflows); signature and document-verification screens use `FLAG_SECURE` / iOS blur on app switcher |
| SEC-15 | Obfuscation | `--obfuscate --split-debug-info` for release builds; upload symbols to crash reporter |
| SEC-16 | Root/jailbreak | Detect and warn (do not block — field devices vary); log as telemetry signal |
| SEC-17 | Dependency hygiene | `flutter pub outdated` monthly; Dependabot/Renovate; review new packages for maintenance and permissions |
| SEC-18 | Permissions | Request camera/location at the moment of use with a pre-prompt explaining why; app works without location (GPS simply absent) |
| SEC-19 | Session management | Sessions list + remote sign-out (FR-AUTH-07); password change revokes other sessions |
| SEC-20 | Client update enforcement | Server `426 CLIENT_UPDATE_REQUIRED` → blocking update screen, sync queue preserved for after update |

Security tests: see `TESTING_STRATEGY.md` §5 (token storage, tenant switch leakage, 403 handling, log redaction, fake API excluded from prod).
