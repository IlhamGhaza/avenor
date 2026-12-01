# handoff.md — session state for the next agent

> Update this file at the end of every session. Keep it short; link docs instead of copying them.

**Last updated:** 2026-12-01 (Phase 4)

## Where we are

| Phase | State |
|---|---|
| 0 Foundation | **Implemented & verified (`M0-01`…`M0-10`).** |
| 1 Core | **Implemented & verified (`M1-01`…`M1-21`).** |
| 2 Advanced mobile | **Contract-complete (`M2-01`…`M2-14`).** |
| 3 Digital handover | **Contract-complete (`M3-01`…`M3-06`).** |
| 4 Enterprise operations | **Contract-complete (`M4-01`…`M4-07`).** All 70 unit, widget, contrast, golden, import-boundary, and Phase 1–4 tests pass; `dart run tool/check_imports.dart` clean (172 files, 4 entry points); 0 analyzer errors. Targets real `avenor-be` API (override with `--dart-define=API_BASE_URL=<url>`). |
| 5 Quality & production | Not started (`M5-01` next). |

Read first: `CLAUDE.md`, `docs/00-decisions/DECISIONS.md`, `docs/00-decisions/OPEN_QUESTIONS.md`, `docs/05-delivery/DEVELOPMENT_ROADMAP.md`, `docs/04-design/UI_SKILLS_PLAYBOOK.md`.

## What exists (Phase 0 + Phase 1 + Phase 2 + Phase 3 + Phase 4)

- **Core, Auth & Security (`M1-01/02`, `M2-13`, `M4-05`, `M4-07`):** `SessionService`, `PermissionService`, `DatabaseManager` (per-user/org SQLCipher DB), `AppPreferences`, `BiometricLockService` + `BiometricLockGate`, `DeepLinkRouter`, active sessions management (`GET/DELETE /v1/me/sessions` in `ProfilePage`), `TlsPinningPolicy` (`--dart-define=TLS_CERT_PINS`, `ADR-020`), non-blocking `DeviceIntegrityService` root/jailbreak telemetry (`SEC-16`), and `ScreenProtectionService` + `SecureScreenGuard` with native Android `FLAG_SECURE` (`MainActivity.kt`) & iOS app-switcher blur (`AppDelegate.swift`) (`SEC-14`) on signing and document verification screens.
- **Offline DB v3 & Sync v2 (`M0-07/08`, `M1-19`, `M2-01..03`, `M2-10`):** Drift `schemaVersion = 3`, `PlatformBackgroundSyncScheduler`, `Retry-After` + 8-attempt surfacing, `ConflictResolutionPage` (`F-SYN-02`), `BootstrapService`, `StorageWatchdog`.
- **Evidence, QR, Floor Plans, Comments, Reinspection & Inbox (`M1-10`, `M2-04..09`, `M2-11/12`, `M2-14`):** `ImageCompressor`, `LocationCaptureService`, `EvidenceViewerAnnotatePage` (`F-EVD-02`), `FieldCameraPage` (`F-EVD-01` with ghost overlay), `AdminUnitQrPage`, `FieldQrScanPage`, `AdminFloorPlansPage`, `FieldFloorPlanPage`, `DefectCommentsSection`, reinspection (`parent_inspection_id`), `InboxView`.
- **Digital Handover & Documents (`M3-01`…`M3-06`):** `HandoverStateMachine`, `HandoverRepositoryImpl`, `KSignaturePad` + `OnlineStatusChecker`, `AdminHandoverBoardView` (`A-HND-01`), `AdminHandoverDetailPage` (`A-HND-02`), `FieldHandoverPage` (`F-HND-01/02`), `FieldHandoverSignPage` (`F-HND-03`, `SecureScreenGuard`), `DocumentRepositoryImpl`, `DocumentsListView`, `DocumentViewerPage` (`SecureScreenGuard`), `DocumentVerifyPage` (`/verify/:qrToken`, `SecureScreenGuard`, no PII per Q-21).
- **Enterprise Operations (`M4-01`…`M4-07`):**
  - `AuditRepositoryImpl` (`GET /v1/projects/{id}/audit`) & `AdminAuditPage` (`A-AUD-01`, resource/action filters, cursor pagination, adaptive `ListDetailLayout`, `from_state → to_state` & field diff viewer).
  - `SlaEscalationRule` editor in `AdminSlaPage` (`A-SLA-01`, `PUT /v1/projects/{id}/sla`) + escalation level badges (`L1`–`L3`) in `AdminDefectsPage` / `AdminDefectDetailPage`.
  - `AdminContractorAnalyticsPage` (`A-ANL-01`, `GET /v1/projects/{id}/analytics/contractors`, date presets/range, sorting, responsive cards with `KProgressRuler` & expanded `DataTable`, drill-down to filtered defects).
  - Full dashboard filters in `AdminOverviewView` (`A-HOME-01`, building + date range, real `avenor-be` metric array parsing) and `AdminDefectsPage` (`A-DEF-01`, search + status/severity/overdue/contractor filters).
  - `AdminOrgSettingsPage` (`A-SET-02`, `GET/PATCH /v1/organization`, org name + `default_sla_hours`, gated by `member.manage`).

## How to run & verify

```powershell
flutter pub get
flutter gen-l10n
dart run tool/check_imports.dart
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
# Run against real backend (optional TLS pinning):
flutter run --flavor fieldDev -t lib/main_field.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
flutter run --flavor adminDev -t lib/main_admin.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Decisions / open questions notes

- All Phase 4 DTOs, query params, and payloads were verified directly against `D:\dev\avenor-be\internal\{audit,analytics,organization,identity,project,defect}` (real API, no fake API in production/feature code).
- `ADR-020` (`SEC-05`): TLS-only default with opt-in build-time SHA-256 DER certificate pinning via `--dart-define=TLS_CERT_PINS=...` so CDN/cert rotation never bricks offline field devices.
- `ApiClient` omits `X-Organization-Id` on `/v1/me/*` (matching backend non-tenant identity routes such as `/v1/me/sessions`).

## Next steps

1. Run live integration verification against `avenor-be` (`D:\dev\avenor-be`) with `--dart-define=API_BASE_URL=<url>` to promote Phase 1–4 from **Contract-complete** to **Integrated**.
2. Start **Phase 5 (`M5-01`…`M5-06`)**: coverage targets, DevTools performance profiling, TalkBack/VoiceOver accessibility audit, release pipelines, store listings, and support runbooks.
