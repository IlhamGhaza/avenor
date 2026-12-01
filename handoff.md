# handoff.md — session state for the next agent

> Update this file at the end of every session. Keep it short; link docs instead of copying them.

**Last updated:** 2026-12-01 (Phase 5)

## Where we are

| Phase | State |
|---|---|
| 0 Foundation | **Implemented & verified (`M0-01`…`M0-10`).** |
| 1 Core | **Implemented & verified (`M1-01`…`M1-21`).** |
| 2 Advanced mobile | **Contract-complete (`M2-01`…`M2-14`).** |
| 3 Digital handover | **Contract-complete (`M3-01`…`M3-06`).** |
| 4 Enterprise operations | **Contract-complete (`M4-01`…`M4-07`).** |
| 5 Quality & production | **Implemented & verified (`M5-01`…`M5-06`).** 110 tests pass (+1 live contract test gated by `--dart-define=API_BASE_URL=<url>`); `dart run tool/check_imports.dart` clean (172 files, 4 entry points); 0 analyzer errors. |

Read first: `CLAUDE.md`, `docs/00-decisions/DECISIONS.md`, `docs/00-decisions/OPEN_QUESTIONS.md`, `docs/05-delivery/DEVELOPMENT_ROADMAP.md`, `docs/04-design/UI_SKILLS_PLAYBOOK.md`, `docs/05-delivery/RUNBOOKS.md`.

## What exists (Phase 0–5)

- **Core, Auth & Security (`M1-01/02`, `M2-13`, `M4-05`, `M4-07`):** `SessionService`, `PermissionService`, `DatabaseManager` (per-user/org SQLCipher DB), `AppPreferences`, `BiometricLockService` + `BiometricLockGate`, `DeepLinkRouter`, active sessions management (`GET/DELETE /v1/me/sessions`), `TlsPinningPolicy` (`--dart-define=TLS_CERT_PINS`, `ADR-020`), `DeviceIntegrityService` (`SEC-16`), `ScreenProtectionService` + `SecureScreenGuard` (`FLAG_SECURE` / iOS blur, `SEC-14`).
- **Offline DB v3 & Sync v2 (`M0-07/08`, `M1-19`, `M2-01..03`, `M2-10`):** Drift `schemaVersion = 3`, `PlatformBackgroundSyncScheduler`, `Retry-After` + 8-attempt surfacing, `ConflictResolutionPage` (`F-SYN-02`), `BootstrapService`, `StorageWatchdog`.
- **Evidence, QR, Floor Plans, Comments, Reinspection & Inbox (`M1-10`, `M2-04..09`, `M2-11/12`, `M2-14`):** `ImageCompressor`, `LocationCaptureService`, `EvidenceViewerAnnotatePage` (`F-EVD-02`), `FieldCameraPage` (`F-EVD-01` with ghost overlay), `AdminUnitQrPage`, `FieldQrScanPage`, `AdminFloorPlansPage`, `FieldFloorPlanPage`, `DefectCommentsSection`, reinspection (`parent_inspection_id`), `InboxView`.
- **Digital Handover & Documents (`M3-01`…`M3-06`):** `HandoverStateMachine`, `HandoverRepositoryImpl`, `KSignaturePad` + `OnlineStatusChecker`, `AdminHandoverBoardView`, `AdminHandoverDetailPage`, `FieldHandoverPage`, `FieldHandoverSignPage`, `DocumentRepositoryImpl`, `DocumentsListView`, `DocumentViewerPage`, `DocumentVerifyPage`.
- **Enterprise Operations (`M4-01`…`M4-07`):** `AdminAuditPage` (`A-AUD-01`), `SlaEscalationRule` editor (`A-SLA-01`) + escalation badges (`L1`–`L3`), `AdminContractorAnalyticsPage` (`A-ANL-01`), full dashboard & defect filters (`A-HOME-01`, `A-DEF-01`), `AdminOrgSettingsPage` (`A-SET-02`).
- **Quality & Production Readiness (`M5-01`…`M5-06`):**
  - `tool/check_coverage.dart` layer coverage reporter + expanded mutation/domain/sync/controller/security/contract test suites (`test/features/domain/domain_coverage_test.dart`, `test/core/sync/sync_full_coverage_test.dart`, `test/features/controllers_and_repos_test.dart`, `test/contract/api_contract_and_security_test.dart`).
  - Performance hardening & regression suite (`RepaintBoundary` on `KProgressRuler` & spinning `SyncBadge`, reduced-motion ticker guard, `test/performance/performance_regression_test.dart` verifying 1,000-item lazy scroll & < 100 ms `KAnswerControl` latency).
  - Accessibility audit & fixes (`ExcludeSemantics` in `KAnswerControl`, `MergeSemantics` in `KListRow`, 48×48 dp touch target on `SyncBadge`, `test/accessibility/accessibility_audit_test.dart` covering Android/iOS tap targets, labeled targets, 200% text scale light/dark, reduced motion, TalkBack/VoiceOver semantics).
  - CI/CD & release pipelines: `.github/workflows/ci.yml` (coverage + APK size + staging artifacts), `.github/workflows/release.yml` (`field-v*`/`admin-v*` obfuscated AAB/IPA + split debug symbols + Play Internal Track & TestFlight), `.github/workflows/nightly-contract.yml` (staging `API_BASE_URL` contract test).
  - Store listings & privacy labels: `docs/05-delivery/store/STORE_LISTINGS.md` (`en`/`id` + `taste-skill` screenshot spec) & `docs/05-delivery/store/PRIVACY_LABELS.md` (Apple App Privacy + Google Play Data Safety).
  - Operations runbooks: `docs/05-delivery/RUNBOOKS.md` (support reference codes, `X-Request-Id` tracing, sync troubleshooting, DevTools profiling, symbolication, TLS pin rotation).

## How to run & verify

```powershell
flutter pub get
flutter gen-l10n
dart run tool/check_imports.dart
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test --coverage
dart run tool/check_coverage.dart
# Live contract check against real avenor-be:
flutter test test/contract/ --dart-define=API_BASE_URL=http://localhost:8080
# Run against real backend (optional TLS pinning):
flutter run --flavor fieldDev -t lib/main_field.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
flutter run --flavor adminDev -t lib/main_admin.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Next steps

1. Run `flutter test test/contract/ --dart-define=API_BASE_URL=<staging_url>` and walking-skeleton smoke test against live `avenor-be` (`D:\dev\avenor-be`) to promote all phases from **Contract-complete** to **Integrated** (`ADR-009`).
2. Configure GitHub Actions release secrets (Android keystore, Play service account, App Store Connect API key, `PROD_TLS_CERT_PINS`, `STAGING_API_BASE_URL`) and execute physical-device TalkBack/VoiceOver & DevTools cold-start sign-off before tagging `field-v1.0.0+1` / `admin-v1.0.0+1`.
