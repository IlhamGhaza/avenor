# handoff.md — session state for the next agent

> Update this file at the end of every session. Keep it short; link docs instead of copying them.

**Last updated:** 2026-12-01 (Phase 3)

## Where we are

| Phase | State |
|---|---|
| 0 Foundation | **Implemented & verified (`M0-01`…`M0-10`).** |
| 1 Core | **Implemented & verified (`M1-01`…`M1-21`).** |
| 2 Advanced mobile | **Contract-complete (`M2-01`…`M2-14`).** |
| 3 Digital handover | **Contract-complete (`M3-01`…`M3-06`).** All 60 unit, widget, contrast, golden, import-boundary, and Phase 1–3 tests pass; `dart run tool/check_imports.dart` clean (165 files, 4 entry points). Targets real `avenor-be` API (override with `--dart-define=API_BASE_URL=<url>`). |
| 4–5 | Not started (`M4-01` next). |

Read first: `CLAUDE.md`, `docs/00-decisions/DECISIONS.md`, `docs/00-decisions/OPEN_QUESTIONS.md`, `docs/05-delivery/DEVELOPMENT_ROADMAP.md`, `docs/04-design/UI_SKILLS_PLAYBOOK.md`.

## What exists (Phase 0 + Phase 1 + Phase 2 + Phase 3)

- **Core, Auth & Security (`M1-01/02`, `M2-13`):** `SessionService`, `PermissionService`, `DatabaseManager` (per-user/org SQLCipher DB), `AppPreferences`, `BiometricLockService` + `BiometricLockGate`, `DeepLinkRouter` (App Links, custom schemes, `/l/verify/{qrToken}`, cross-org switch prompt, inbox fallback).
- **Offline DB v3 & Sync v2 (`M0-07/08`, `M1-19`, `M2-01..03`, `M2-10`):** Drift `schemaVersion = 3`, `PlatformBackgroundSyncScheduler`, `Retry-After` + 8-attempt surfacing, `ConflictResolutionPage` (`F-SYN-02`), `BootstrapService`, `StorageWatchdog`.
- **Evidence, QR, Floor Plans, Comments, Reinspection & Inbox (`M1-10`, `M2-04..09`, `M2-11/12`, `M2-14`):** `ImageCompressor`, `LocationCaptureService`, `EvidenceViewerAnnotatePage` (`F-EVD-02`), `FieldCameraPage` (`F-EVD-01` with ghost overlay), `AdminUnitQrPage`, `FieldQrScanPage`, `AdminFloorPlansPage`, `FieldFloorPlanPage`, `DefectCommentsSection`, reinspection (`parent_inspection_id`), `InboxView`.
- **Digital Handover & Documents (`M3-01`…`M3-06`):**
  - `HandoverStateMachine` (pure Dart, Inspector → PM → Owner order + permission & ownership guards) & `HandoverRepositoryImpl` (real REST endpoints: `GET/POST /v1/units/{unitId}/handover`, `PUT /v1/handovers/{id}/checklist/{key}`, `POST /v1/handovers/{id}/transitions` with `Idempotency-Key` & `expected_status`).
  - `KSignaturePad` + `KSignatureController` (drawn PNG ≤ 200 KB, Undo/Clear, `"Signature"` label per A-20, disabled offline banner) & `OnlineStatusChecker` (`A-09`, `BR-HND-04`).
  - Admin: `AdminHandoverBoardView` (`A-HND-01`, 4th tab in `AdminShellPage`) & `AdminHandoverDetailPage` (`A-HND-02`, open handover, eligibility reasons with links, checklist editor, PM approval, resume after rejection, PDF generation).
  - Field: `FieldHandoverPage` (`F-HND-01/02`, Inspector approval + Owner accept/reject with reason) & `FieldHandoverSignPage` (`F-HND-03`, online-only signing), entry points from `FieldUnitDetailPage`, `AdminUnitDetailPage`, and `FieldOwnerMyUnitView`.
  - Documents & QR Verify: `DocumentRepositoryImpl` (`POST /v1/documents/generate` 202 + `pollUntilReady`, `GET /v1/documents`, `GET /v1/documents/{id}`, signed-URL PDF download without auth header, public `GET /v1/documents/verify/{qrToken}`), `DocumentsListView` (`F/A-DOC-01`, Owner shell Documents tab), `DocumentViewerPage` (`F/A-DOC-02`, version switcher, superseded warning, PDF download/share link, embedded QR), `DocumentVerifyPage` (`/verify/:qrToken`, public verification, no PII per Q-21).

## How to run & verify

```powershell
flutter pub get
flutter gen-l10n
dart run tool/check_imports.dart
flutter analyze --no-fatal-infos
flutter test
# Run against real backend:
flutter run --flavor fieldDev -t lib/main_field.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
flutter run --flavor adminDev -t lib/main_admin.dart --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Decisions / open questions notes

- All Phase 3 DTOs, transitions, and query parameters were verified directly against `D:\dev\avenor-be\internal\handover\*` and `D:\dev\avenor-be\internal\document\*` (real API, no fake API in production/feature code).
- `Q-21` (QR verification): `/verify/:qrToken` calls public `GET /v1/documents/verify/{qrToken}` (`Accept: application/json`) with zero auth headers and renders no personal data.
- `A-09` & `A-20`: Signing and handover approvals are strictly online-only (`OnlineStatusChecker`); UI always labels the pad `"Signature"` (never `"certified electronic signature"`).

## Next steps

1. Run live integration verification against `avenor-be` (`D:\dev\avenor-be`) with `--dart-define=API_BASE_URL=<url>` to promote Phase 1–3 from **Contract-complete** to **Integrated**.
2. Start **Phase 4 (`M4-01`…`M4-07`)**: Audit log viewer, escalation rules, contractor performance analytics, full dashboard filters, sessions management, org settings, security hardening.
