# handoff.md — session state for the next agent

> Update this file at the end of every session. Keep it short; link docs instead of copying them.

**Last updated:** 2026-12-01 (Phase 2)

## Where we are

| Phase | State |
|---|---|
| 0 Foundation | **Implemented & verified (`M0-01`…`M0-10`).** |
| 1 Core | **Implemented & verified (`M1-01`…`M1-21`).** |
| 2 Advanced mobile | **Contract-complete (`M2-01`…`M2-14`).** All 54 unit, widget, contrast, golden, import-boundary, walking-skeleton, and Phase 2 tests pass; `dart run tool/check_imports.dart` clean (148 files, 4 entry points). |
| 3–5 | Not started (`M3-01` next). |

Read first: `CLAUDE.md`, `docs/00-decisions/DECISIONS.md`, `docs/00-decisions/OPEN_QUESTIONS.md`, `docs/05-delivery/DEVELOPMENT_ROADMAP.md`, `docs/04-design/UI_SKILLS_PLAYBOOK.md`.

## What exists (Phase 0 + Phase 1 + Phase 2)

- **Core, Auth & Security (`M1-01/02`, `M2-13`):** `SessionService`, `PermissionService`, `DatabaseManager` (per-user/org SQLCipher DB), `AppPreferences`, `BiometricLockService` + `BiometricLockGate` (5-min background timeout, Profile toggle), `DeepLinkRouter` (App Links, custom schemes, cross-org switch prompt, inbox fallback).
- **Offline DB v3 & Sync v2 (`M0-07/08`, `M1-19`, `M2-01..03`, `M2-10`):** Drift `schemaVersion = 3` (adds `serverSnapshotJson`, `FileBlobs.uploadSha256/preserveOriginal`, `LocalInspections.parentInspectionId`, `LocalEvidence` GPS/annotations columns, `CachedFloorPlans`, `LocalDefectMarkers`, `LocalDefectComments`, `CachedNotifications`), `PlatformBackgroundSyncScheduler` (shared DB single-flight lease with foreground), connectivity + lifecycle resume triggers, `Retry-After` + 8-attempt "Still trying" surfacing, `ConflictResolutionPage` (`F-SYN-02`), `BootstrapService` ("Prepare for offline" with size preview), `StorageWatchdog` (< 1 GB warn, < 300 MB block capture, 14-day expired original cleanup).
- **Evidence & Camera (`M1-10`, `M2-04..06`, `M2-14`):** `ImageCompressor` (`Isolate.run`, ≤ 2560 px, JPEG q=85, EXIF strip), `preserveOriginalEvidence` dependent upload op, `LocationCaptureService` (GPS with pre-prompt, "device-reported" labels), `EvidenceViewerAnnotatePage` (`F-EVD-02`, normalized vector overlay with undo/redo, originals untouched), `FieldCameraPage` (`F-EVD-01`, storage gate + adjustable before-photo ghost overlay).
- **QR, Floor Plans, Comments, Reinspection & Inbox (`M2-07..09`, `M2-11/12`):** `AdminUnitQrPage` (`A-QR-01`) + `FieldQrScanPage` (`F-QR-01`) + Inspector Compact QR FAB, `FloorPlanRepositoryImpl` + `AdminFloorPlansPage` (`A-LOC-01`) + `FieldFloorPlanPage` (`F-LOC-01`, severity pins + place-pin mode), `DefectCommentsSection` (`@mentions`, offline queue, owner hides internal notes), reinspection (`parent_inspection_id`, Admin schedule + Field notice), `NotificationRepositoryImpl` + `InboxView` (`F/A-NTF-01`, FCM device registration, Today/Earlier groups).
- **Phase 0/1 Core Flows:** Full Admin & Field shells, projects/property tree, bulk units, templates + conditions, SLA, inspections, defects, repairs, verification compare, owner views, void/reopen, timelines.

## How to run & verify

```powershell
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart run tool/check_imports.dart
flutter analyze --no-fatal-infos
flutter test
```

## Decisions / open questions notes

- `API_CONTRACT_MOBILE.md` & `D:\dev\avenor-be\tools\apidoc\endpoints.py` remain the exact source of truth for all Phase 2 endpoints (`/v1/me/devices`, `/v1/notifications*`, `/v1/units/{id}/qr`, `/v1/units/by-qr/{token}`, `/v1/projects/{id}/floor-plans`, `/v1/defects/{id}/marker`, `/v1/defects/{id}/comments`, `/v1/evidence/{id}/original`, `/v1/evidence/{id}/annotations`, `/v1/sync/bootstrap`).
- Platform-specific native hooks (WorkManager/BGTaskScheduler channel, native GPS channel, native camera/QR stream) are abstracted behind injectable interfaces so all business logic, DB v3, and UI flows are tested cleanly and ready for native platform glue on device builds.

## Next steps

1. Run live integration verification against `avenor-be` (`D:\dev\avenor-be`) for Phase 1 + Phase 2 endpoints to promote from **Contract-complete** to **Integrated**.
2. Start **Phase 3 (`M3-01`…`M3-06`)**: Digital handover board, online-only signature pad (`KSignaturePad`), Inspector/PM/Owner approvals, server PDF generation polling + viewer, QR document verification.
