# handoff.md — session state for the next agent

> Update this file at the end of every session. Keep it short; link docs instead of copying them.

**Last updated:** 2026-12-01 (Phase 1)

## Where we are

| Phase | State |
|---|---|
| 0 Foundation | **Implemented & verified (`M0-01`…`M0-10`).** |
| 1 Core | **Implemented & verified (`M1-01`…`M1-21`).** All 40 unit, widget, contrast, golden, import-boundary, and walking-skeleton tests pass; `dart run tool/check_imports.dart` clean (126 files, 4 entry points). |
| 2–5 | Not started (`M2-01` next). |

Read first: `CLAUDE.md`, `docs/00-decisions/DECISIONS.md`, `docs/00-decisions/OPEN_QUESTIONS.md`, `docs/05-delivery/DEVELOPMENT_ROADMAP.md`, `docs/04-design/UI_SKILLS_PLAYBOOK.md`.

## What exists (Phase 0 + Phase 1)

- **Core & Auth (`M1-01`, `M1-02`):** `SessionService` (`AuthTokenProvider` with single-flight refresh & cached `/v1/me` offline launch), `PermissionService` (`can(key, projectId)`, flavor compatibility, shell priority), `DatabaseManager` (per-user/org SQLCipher DB lifecycle), `AppPreferences` (runtime theme & `en`/`id` locale), `AuthRepositoryImpl`, middlewares (`AuthMiddleware`, `AppCompatibilityMiddleware`, `OrgContextMiddleware`, `PermissionMiddleware`), shared screens (`SplashPage`, `SignInPage`, `ForgotResetPasswordPage`, `AcceptInvitationPage`, `ChooseOrganizationPage`, `WrongAppPage`, `ForbiddenPage`, `ProfilePage`, `MorePage`).
- **Offline DB & Sync (`M0-07`, `M0-08`, `M1-19`):** Drift `schemaVersion = 2` (`CachedProjects`, `CachedBuildings`, `CachedFloors`, `CachedUnits`, `CachedRooms`, `CachedTemplateVersions`, `LocalInspections`, `LocalChecklistResponses`, `LocalDefects`, `LocalEvidence`), `SyncApplier` (upserts + tombstones without clobbering pending local writes), `DioSyncTransport` (inspections, responses, defects, multipart evidence, `/v1/sync/changes`), `SyncCoordinator`, `SyncCenterPage`.
- **Design System additions:** `KAnswerControl`, `SlaCountdown`, `BeforeAfterCompare`.
- **AVENOR Admin (`M1-03`…`07`, `M1-13`, `M1-14`, `M1-18`, `M1-21`):** `AdminShellPage` + `AdminPages`, `AdminOverviewView` (analytics tiles → filtered lists), `AdminProjectsView`, `AdminProjectTreePage` (buildings/floors/units/unit types/settings), `AdminBulkUnitsPage` (`dry_run` preview + create), `AdminUnitDetailPage` (rooms + owner invite), `AdminSlaPage`, `AdminMembersPage` (org members + contractor companies + tech invite), `AdminTemplatesPage` + `AdminTemplateEditorPage` (editor + live preview with `TemplateConditionEvaluator`), `AdminWorkView`, `AdminScheduleInspectionsPage`, `AdminInspectionReviewPage`, `AdminDefectsPage`, `AdminBulkAssignPage`, `AdminDefectDetailPage` (void/reopen/close/owner_visible/events timeline).
- **AVENOR Field (`M1-08`…`12`, `M1-15`…`17`, `M1-21`):** `FieldShellPage` (Inspector, Contractor, Owner shells) + `FieldPages`, `FieldTodayView`, `FieldUnitsView`, `FieldUnitDetailPage`, `FieldInspectionOverviewPage`, `FieldChecklistPage` (`KAnswerControl`, conditions, outbox autosave), `FieldInspectionReviewPage` (signature submit moment), `FieldReportDefectPage` + `EvidenceRepositoryImpl` (documents dir + SHA-256 + multipart outbox), `FieldDefectDetailPage` (SLA + events + void/reopen), `FieldVerifyQueueView`, `FieldVerifyComparePage` (`BeforeAfterCompare` + verify/reject), `FieldRepairTasksView`, `FieldRepairTaskPage`, `FieldOwnerMyUnitView`, `FieldOwnerDefectsView`.

## How to run & verify

```powershell
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart run tool/check_imports.dart
flutter analyze --no-fatal-infos
flutter test

# Run against real avenor-be (override API_BASE_URL as needed):
flutter run --flavor fieldDev -t lib/main_field.dart --dart-define-from-file=env/dev.json --dart-define=API_BASE_URL=http://localhost:8080
flutter run --flavor adminDev -t lib/main_admin.dart --dart-define-from-file=env/dev.json --dart-define=API_BASE_URL=http://localhost:8080
```

## Decisions / open questions notes

- `API_CONTRACT_MOBILE.md` & `avenor-be/tools/apidoc/endpoints.py` are used as the exact source of truth for all endpoints, payloads, and permission keys (no fake API in production/dev entry points `main_field.dart` / `main_admin.dart`).
- `EvidenceRepositoryImpl` writes captures to app documents dir with SHA-256 and queues multipart upload via `SyncEngine`; live camera UI integration (`camera` / `image_picker`) can be plugged into `FieldReportDefectController.addPhoto` / `FieldRepairTaskController.afterPhotos` in Phase 2 (`M2-04`).

## Next steps

1. Run live integration smoke test against running `avenor-be` (`D:\dev\avenor-be`) with seeded users (`inspector1@avenor.test`, `pm@avenor.test`, `contractor1@avenor.test`, `owner1@avenor.test`, password `Avenor#Dev2026`).
2. Start **Phase 2 (`M2-01`…`M2-14`)**: background sync (WorkManager), conflict resolution UI, isolate image compression + camera plugin wiring, GPS tagging, QR scan/share, FCM push + inbox, floor plans.
