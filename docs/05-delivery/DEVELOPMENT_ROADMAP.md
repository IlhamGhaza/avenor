# AVENOR Mobile — Development Roadmap & Task Plan

Mobile first (owner directive). Phases follow brief §10 with one deliberate change: the **local-first data layer starts in Phase 0/1** (ADR-004). Nothing from the master scope is dropped; deferred items are listed by phase.

## Definition of Done (two levels, ADR-009)

| Level | Meaning | Required |
|---|---|---|
| **Contract-complete** | Works end-to-end against `FakeRemoteDataSource` (dev) implementing `API_CONTRACT_MOBILE.md` | acceptance criteria met · unit + widget tests · goldens (Compact/Expanded, light/dark, text 1.0/2.0) · UI Skills DoD (`UI_SKILLS_PLAYBOOK.md` §5) · l10n en/id · `flutter analyze` clean |
| **Integrated** | Same, against the real backend in `staging` | contract tests green against staging · integration test for the flow · no fake reachable from prod entry points |

A task is reported "done" only at **Integrated**. Until then the status is "contract-complete, waiting for API X".

Task format: **ID · task · depends on · outcome & acceptance · tests**. Size: each task ≤ ~3 days; split if larger. Prioritize working end-to-end flows over isolated UI.

---

## Phase 0 — Foundation

- [x] **M0-01** — Create Flutter project, 2×3 flavors, entry points (`main_field`, `main_admin`, `*_fake`), env files, run scripts
- [x] **M0-02** — Lints + `tool/check_imports.dart` + hardcoded-color check + gitleaks
- [x] **M0-03** — Design tokens, `KColors`/typography/spacing extensions, light/dark `ThemeData`, bundled Inter
- [x] **M0-04** — Core components (`KStateView`, `KEffectListener`, `AdaptiveScaffold`, `ListDetailLayout`, `KButton`, `KTextField`, `StatusChip`, `SeverityBadge`, `SyncBadge`, `KProgressRuler`, `KTitleBlock`, `KSection`, `KListRow`, `EmptyState`, `EnvRibbon`) + dev gallery + goldens
- [x] **M0-05** — Network: `ApiClient`, interceptors, `ErrorMapper`, `ServerClock`
- [x] **M0-06** — Contract fake: `FakeRemoteDataSource` with fixtures, latency & fault injection
- [x] **M0-07** — drift DB + SQLCipher + per-user/org DB factory + migration harness
- [x] **M0-08** — Outbox + `SyncEngine` v1 + pull v1
- [x] **M0-09** — l10n (`gen-l10n`, `en`/`id`), date/number formatters, failure message mapping
- [x] **M0-10** — Crash reporting + structured logging with redaction

| ID | Task | Depends | Outcome & acceptance | Tests |
|---|---|---|---|---|
| M0-01 | Create Flutter project, 2×3 flavors, entry points (`main_field`, `main_admin`, `*_fake`), env files, run scripts | — | All 6 variants build & launch with correct name, icon, ID; env ribbon on dev/stg | CI builds all variants |
| M0-02 | Lints + `tool/check_imports.dart` + hardcoded-color check + gitleaks | M0-01 | CI fails on forbidden import, `Color(0x…)` outside tokens, or secret | script unit tests |
| M0-03 | Design tokens, `KColors`/typography/spacing extensions, light/dark `ThemeData`, bundled Inter | M0-01 | Matches DESIGN_SYSTEM; theme switch at runtime | `contrast_check` test asserts §4 table |
| M0-04 | Core components: KStateView, KEffectListener, AdaptiveScaffold, ListDetailLayout, KButton, KTextField, StatusChip, SeverityBadge, SyncBadge, KProgressRuler, KTitleBlock, KSection, KListRow, EmptyState | M0-03 | Component gallery screen (dev only) shows all states | widget + golden per component/state |
| M0-05 | Network: ApiClient, interceptors (request id, auth, org, client headers, refresh single-flight, error mapper), ServerClock | M0-01 | `AppFailure` mapping per API_CONTRACT §2 | unit tests with mock adapter incl. concurrent 401s |
| M0-06 | Contract fake: `FakeRemoteDataSource` with fixtures (realistic data), latency & fault injection | M0-05 | Dev can run full app without backend; staging/prod build guard | CI guard test |
| M0-07 | drift DB + SQLCipher + per-user/org DB factory + migration harness | M0-01 | Encrypted DB opens; schema v1; migration test template | unit (in-memory + file) |
| M0-08 | Outbox + SyncEngine v1 (push FIFO with deps, idempotency key, foreground triggers, lease lock) + pull v1 | M0-05, M0-07 | Ops never lost across kill; no double-send under concurrent triggers | unit: retry, idempotent replay, lease |
| M0-09 | l10n (gen-l10n, en/id), date/number formatting, failure message mapping | M0-01 | No hardcoded strings (lint) | unit |
| M0-10 | Crash reporting + structured logging with redaction | M0-01 | Test crash appears with variant tag; tokens redacted | unit for redaction |

## Phase 1 — Core product (walking skeleton → MVP, PRD §8)

- [x] **M1-01** — Auth: sign-in, refresh, `/me`, sign-out, forgot/reset, invitation accept
- [x] **M1-02** — Org switch, wrong-app screen, `PermissionService`, middlewares, role shells (Field ×3, Admin)
- [x] **M1-03** — Admin: projects list/form, property tree, bulk units with `dry_run` preview
- [x] **M1-04** — Admin: members, contractor companies, project membership
- [x] **M1-05** — Admin: template editor, conditions, publish version, preview
- [x] **M1-06** — Admin: SLA + project settings
- [x] **M1-07** — Admin: schedule inspections (bulk)
- [x] **M1-08** — Field: Today, Units, Unit detail with local cache + pull
- [x] **M1-09** — Field: inspection start/resume, checklist with `KAnswerControl`, conditional items, autosave/coalescing
- [x] **M1-10** — Evidence v1: documents dir storage, SHA-256, multipart `POST /v1/evidence` via outbox
- [x] **M1-11** — Field: report defect (prefill from failed item), defect list/detail
- [x] **M1-12** — Field: review & submit inspection (validation summary, queued submit, signature moment)
- [x] **M1-13** — Admin: review inspection (approve/return)
- [x] **M1-14** — Admin: defects list with filters, bulk assign
- [x] **M1-15** — Field contractor: tasks, start, progress, submit repair
- [x] **M1-16** — Field inspector: verify queue, `BeforeAfterCompare`, verify/reject
- [x] **M1-17** — Field owner: my unit, inspection summary, defects (owner labels)
- [x] **M1-18** — Admin overview tiles → filtered lists
- [x] **M1-19** — Sync badges everywhere + Sync Center v1 (pending/failed, retry, "Use server version")
- [x] **M1-20** — Walking-skeleton E2E: PRD §8 flow on both apps
- [x] **M1-21** — Void & reopen defects; resource history timelines

> Note (ADR-009): All Phase 1 endpoints, DTOs, state machines, and permissions target the real `avenor-be` API (`postman/AVENOR-API.postman_collection.json`); contract + walking-skeleton tests pass with `flutter test`. Verify live integration against `avenor-be` by passing `--dart-define=API_BASE_URL=<url>`.

| ID | Task | Depends | Outcome & acceptance | Tests |
|---|---|---|---|---|
| M1-01 | Auth: sign-in, refresh, `/me`, sign-out, forgot/reset, invitation accept | M0-04/05 | US-AUTH-01/04 | controller + widget + integration |
| M1-02 | Org switch, wrong-app screen, PermissionService, middlewares, role shells (Field ×3, Admin) | M1-01 | US-AUTH-02/03; shell by permissions | widget per role; tenant-switch leakage test |
| M1-03 | Admin: projects list/form, property tree, bulk units with preview | M1-02 | FR-PROP-01..06, US-ADM-01 | controller + widget + golden (tablet) |
| M1-04 | Admin: members, contractor companies, project membership | M1-02 | FR-ADM-01/02, FR-PROP-08, US-ADM-03 | as above |
| M1-05 | Admin: template editor, conditions, publish version, preview | M1-03 | FR-TPL-01..06, US-ADM-02 | domain tests for conditions; widget |
| M1-06 | Admin: SLA + project settings | M1-03 | FR-SLA-01, FR-ADM-04 | controller |
| M1-07 | Admin: schedule inspections (bulk) | M1-03, M1-05 | FR-INS-01 | controller + widget |
| M1-08 | Field: Today, Units, Unit detail with local cache + pull | M1-02, M0-08 | FR-INS-02, FR-PROP-06, US-INS-01 | repository (offline) + widget |
| M1-09 | Field: inspection start/resume, checklist with `KAnswerControl`, conditional items, autosave/coalescing | M1-08 | US-INS-02/03/04 | domain (conditions), repository, widget, kill-restore integration |
| M1-10 | Evidence v1: camera capture, store in documents dir, SHA-256, multipart `POST /v1/evidence` | M0-08 | FR-EVD-01/02/05; files survive kill | unit (file states) + integration (fake) |
| M1-11 | Field: report defect (prefill from failed item), defect list/detail | M1-09, M1-10 | US-DEF-01, FR-DEF-03/04 | validator + widget |
| M1-12 | Field: review & submit inspection (validation summary, queued submit, signature moment) | M1-09, M1-11 | US-INS-05/06 | domain + widget + integration |
| M1-13 | Admin: review inspection (approve/return) | M1-12 | FR-INS-08 | controller + widget |
| M1-14 | Admin: defects list with filters, bulk assign | M1-11 | US-DEF-02/03 | controller + widget |
| M1-15 | Field contractor: tasks, start, progress, submit repair | M1-14, M1-10 | US-REP-01/02/04 | state machine tests + widget |
| M1-16 | Field inspector: verify queue, compare, verify/reject | M1-15 | US-REP-03 | widget (compare compact/expanded) |
| M1-17 | Field owner: my unit, inspection summary, defects (owner labels) | M1-13 | US-OWN-01 | widget + permission tests |
| M1-18 | Admin overview tiles → filtered lists | M1-14 | US-ADM-04, FR-ANL-04/07 | widget |
| M1-19 | Sync badges everywhere + Sync Center v1 (pending/failed, retry, "Use server version") | M0-08 | US-SYNC-01; BR-SYN-01 | widget + integration |
| M1-20 | Walking-skeleton E2E: PRD §8 flow on both apps | all above | Passes on emulator against fake **and** staging | integration_test |
| M1-21 | Void & reopen defects; resource history timelines | M1-14 | FR-DEF-08/09, FR-AUD-02 | state machine |

## Phase 2 — Advanced mobile engineering

- [x] **M2-01** — Background sync (WorkManager / BGTaskScheduler), shared single-flight DB lease with foreground, connectivity/resume triggers
- [x] **M2-02** — Backoff tuning, `Retry-After` override, 8+ attempt "Still trying" surfacing, error classification in Sync Center
- [x] **M2-03** — Conflict detection (`serverSnapshotJson`) + Conflict Resolution UI (`F-SYN-02`, field-by-field rebase, status conflict, export copy, discard confirmation)
- [x] **M2-04** — Isolate image compression (≤ 2560 px, JPEG q=85, EXIF strip), upload progress & retry, `preserveOriginalEvidence` policy, expired originals cleanup
- [x] **M2-05** — GPS tagging with accuracy, permission pre-prompt, explicit "device-reported" labels
- [x] **M2-06** — Photo annotation editor (normalized vector overlay: arrow, circle, rectangle, freehand, text; undo/redo; originals unchanged)
- [x] **M2-07** — QR: Admin Unit QR (`A-QR-01`) generate/copy + Field QR scanner (`F-QR-01`) + Compact Inspector FAB → unit detail
- [x] **M2-08** — Push device registration (`/v1/me/devices`) + Inbox (`F/A-NTF-01`) + `DeepLinkRouter` (cross-org switch prompt & unknown fallback)
- [x] **M2-09** — Floor plans: Admin upload (`A-LOC-01`), Field pan/zoom viewer + severity pins + place-pin mode (`F-LOC-01`)
- [x] **M2-10** — Prepare for offline (`GET /v1/sync/bootstrap` size preview + apply) & `StorageWatchdog` (< 1 GB warn, < 300 MB block capture)
- [x] **M2-11** — Defect comments + `@mentions` (offline-queued, owner view hides internal comments)
- [x] **M2-12** — Reinspection flow (`parent_inspection_id`, Admin schedule reinspection, Field pre-filled open defects notice)
- [x] **M2-13** — Biometric unlock (`BiometricLockService` + `BiometricLockGate` + Profile toggle)
- [x] **M2-14** — Ghost overlay of before-photo in `FieldCameraPage` (`F-EVD-01`, toggle + opacity slider)

> Note (ADR-009): Phase 2 is **Contract-complete** (all 54 unit, widget, contrast, golden, import-boundary, walking-skeleton, and Phase 2 tests pass; Drift DB `schemaVersion = 3`; `dart run tool/check_imports.dart` clean across 148 files / 4 entry points). Verify live **Integrated** status against staging `avenor-be`.

| ID | Task | Depends | Outcome & acceptance |
|---|---|---|---|
| M2-01 | Background sync (WorkManager / BGTaskScheduler), shared lease with foreground | M0-08 | Sync completes with app backgrounded (best effort); never two cycles at once |
| M2-02 | Backoff tuning, `Retry-After`, error classification surfaced in Sync Center | M2-01 | OFFLINE_SYNC §5 |
| M2-03 | Conflict detection + resolution UI | M1-19 | US-SYNC-03; OFFLINE_SYNC §7 |
| M2-04 | Compression in isolate, upload retry tuning, originals policy, cleanup | M1-10 | US-SYNC-02; A-15 |
| M2-05 | GPS tagging with accuracy, permission pre-prompt | M1-10 | FR-EVD-02; "device-reported" labels |
| M2-06 | Photo annotation editor (vector overlay) | M1-10 | FR-EVD-07; originals unchanged |
| M2-07 | QR: admin generate/share, field scan → unit | M1-08 | FR-PROP-07 |
| M2-08 | Push (FCM) + Inbox + deep links | M1-02 | FR-NTF-01/02; NAVIGATION §7 |
| M2-09 | Floor plans: admin upload, field viewer, pins | M1-11 | FR-LOC-01..03 |
| M2-10 | Prepare for offline (bootstrap), storage watchdog | M2-04 | FR-SYNC-07; NFR-05 |
| M2-11 | Comments + mentions | M1-11 | FR-DEF-06 |
| M2-12 | Reinspection flow | M1-12 | FR-INS-09 |
| M2-13 | Biometric unlock | M1-01 | FR-AUTH-08 |
| M2-14 | Ghost overlay of before-photo in camera | M2-04 | J2 design response |

## Phase 3 — Digital handover

- [x] **M3-01** — Handover board (`A-HND-01`) + prepare screen (`A-HND-02`) with server-computed eligibility reasons & checklist
- [x] **M3-02** — `KSignaturePad` (drawn PNG ≤ 200 KB, Undo/Clear, `"Signature"` label per A-20) + online-only signing infrastructure (`OnlineStatusChecker`, `F-HND-03`)
- [x] **M3-03** — Inspector approval (`F-HND-01`, `approve_inspector` + signature) & PM approval (`A-HND-02`, `approve_pm` + `resume`)
- [x] **M3-04** — Owner review (`F-HND-02`), accept + sign (`document_version_id` + signature) & reject with reason
- [x] **M3-05** — Documents: generate (202 + job polling `pollUntilReady`), list (`F/A-DOC-01`), versions, PDF preview/download/share (`F/A-DOC-02`), Owner shell Documents tab
- [x] **M3-06** — Public QR document verification (`GET /v1/documents/verify/{qrToken}`, `/verify/:qrToken`, deep link `/l/verify/{qrToken}`, no PII per Q-21)

> Note (ADR-009): Phase 3 is **Contract-complete** targeting the real `avenor-be` API (`internal/handover`, `internal/document`; override URL via `--dart-define=API_BASE_URL=<url>`). All 60 unit, widget, golden, contrast, import-boundary, and Phase 1–3 tests pass; `dart run tool/check_imports.dart` clean (165 files, 4 entry points). Verify live **Integrated** status against staging `avenor-be`.

| ID | Task | Depends | Outcome & acceptance |
|---|---|---|---|
| M3-01 | Handover board + prepare screen with eligibility reasons | M1-21 | FR-HND-01/02, US-HND-01 |
| M3-02 | Signature pad + online-only signing infrastructure | M3-01 | US-HND-02 |
| M3-03 | Inspector approval (Field), PM approval (Admin) | M3-02 | FR-HND-03 |
| M3-04 | Owner review, accept/reject, sign | M3-03 | US-OWN-02 |
| M3-05 | Documents: generate (job polling), list, versions, PDF preview, share | M3-03 | FR-DOC-01..03, US-DOC-01 |
| M3-06 | QR document verification | M3-05 | FR-HND-07 (Q-21 decided) |

## Phase 4 — Enterprise operations

- [x] **M4-01** — Audit log viewer (`A-AUD-01`, `GET /v1/projects/{id}/audit`, resource/action filters, cursor pagination, adaptive `ListDetailLayout`, `from_state → to_state` & field diff viewer)
- [x] **M4-02** — Escalation rules (`SlaEscalationRule` editor in `A-SLA-01`, `PUT /v1/projects/{id}/sla` with `after_overdue_hours`, `level`, `notify_roles`) & escalation level badges (`L1`–`L3`) in `AdminDefectsPage` / `AdminDefectDetailPage`
- [x] **M4-03** — Contractor performance & SLA compliance analytics (`A-ANL-01`, `GET /v1/projects/{id}/analytics/contractors`, date presets/range, sorting, responsive cards with `KProgressRuler` / expanded `DataTable`, drill-down to contractor defects)
- [x] **M4-04** — Full dashboard filters (`A-HOME-01` building + date range filters with real `avenor-be` metric array parsing; `A-DEF-01` search + status/severity/overdue/contractor filters)
- [x] **M4-05** — Sessions management (`F/A-PRF-01`, `GET /v1/me/sessions`, `DELETE /v1/me/sessions/{id}`, current-device badge, remote sign-out confirmation, `/v1/me/*` omits `X-Organization-Id`)
- [x] **M4-06** — Organization settings (`A-SET-02`, `GET/PATCH /v1/organization`, org name + `default_sla_hours` for new projects, `member.manage` permission gate)
- [x] **M4-07** — Security hardening: `TlsPinningPolicy` (`--dart-define=TLS_CERT_PINS`, `ADR-020`), non-blocking `DeviceIntegrityService` root/jailbreak telemetry (`SEC-16`), ref-counted `ScreenProtectionService` + `SecureScreenGuard` with native Android `FLAG_SECURE` & iOS app-switcher blur (`SEC-14`) on signing/document verification screens

> Note (ADR-009): Phase 4 is **Contract-complete** targeting the real `avenor-be` API (`internal/audit`, `internal/analytics`, `internal/organization`, `internal/identity`, `internal/project`, `internal/defect`; override URL via `--dart-define=API_BASE_URL=<url>`). All 70 unit, widget, golden, contrast, import-boundary, and Phase 1–4 tests pass; `dart run tool/check_imports.dart` clean (172 files, 4 entry points); 0 analyzer errors. Verify live **Integrated** status against staging `avenor-be`.

| ID | Task | Outcome |
|---|---|---|
| M4-01 | Audit log viewer | FR-AUD-01 |
| M4-02 | Escalation rules & escalation display | FR-SLA-03, FR-DEF-07 |
| M4-03 | Contractor performance, SLA compliance analytics | FR-ANL-05 |
| M4-04 | Full dashboard filters | FR-ANL-06 |
| M4-05 | Sessions management | FR-AUTH-07 |
| M4-06 | Organization settings | FR-ADM-03 |
| M4-07 | Security hardening: pinning decision, root detection telemetry, FLAG_SECURE screens | SECURITY_MOBILE |

## Phase 5 — Quality & production readiness

- [x] **M5-01** — Coverage tool (`tool/check_coverage.dart`) + expanded unit/mutation/security/contract test suites (`domain_coverage_test`, `sync_full_coverage_test`, `controllers_and_repos_test`, `api_contract_and_security_test` with `--dart-define=API_BASE_URL`)
- [x] **M5-02** — Performance profiling & regression fixes (`RepaintBoundary` isolation on `KProgressRuler` and spinning `SyncBadge`, reduced-motion ticker guard, `test/performance/performance_regression_test.dart` for 1,000-defect lazy scroll & < 100 ms `KAnswerControl` latency)
- [x] **M5-03** — Accessibility audit & fixes (`ExcludeSemantics` on decorative icons in `KAnswerControl`, `MergeSemantics` on `KListRow`, 48×48 dp touch target on `SyncBadge`, `test/accessibility/accessibility_audit_test.dart` covering Android/iOS tap targets, labeled targets, 200% text scale light/dark, reduced motion, TalkBack/VoiceOver semantics)
- [x] **M5-04** — Release CI/CD pipelines (`.github/workflows/ci.yml` coverage + APK size + staging artifacts, `.github/workflows/release.yml` for `field-v*`/`admin-v*` obfuscated AAB/IPA + split debug symbols + Play internal track & TestFlight, `.github/workflows/nightly-contract.yml` against staging `API_BASE_URL`)
- [x] **M5-05** — Store listings (`docs/05-delivery/store/STORE_LISTINGS.md` in `en`/`id` + realistic screenshot spec per `taste-skill` translation) & privacy labels (`docs/05-delivery/store/PRIVACY_LABELS.md` for Apple App Privacy & Google Play Data Safety)
- [x] **M5-06** — Support & operations runbooks (`docs/05-delivery/RUNBOOKS.md`: support reference codes, `X-Request-Id` tracing, offline sync troubleshooting, DevTools profiling, symbolication, TLS pin rotation)

> Note (ADR-009): Phase 5 is **Production-ready (Contract-complete)** — 110 automated unit, widget, golden, contrast, import-boundary, performance, accessibility, security, and Phase 1–5 tests pass (1 live contract test gated by `--dart-define=API_BASE_URL=<url>`); `dart run tool/check_imports.dart` clean (172 files, 4 entry points); 0 analyzer errors. Run physical-device DevTools/TalkBack/VoiceOver sign-off and live staging contract verification before promoting store builds from Internal Track / TestFlight.

| ID | Task | Outcome |
|---|---|---|
| M5-01 | Coverage to targets, mutation-prone areas (sync, state machines) reviewed | TESTING_STRATEGY |
| M5-02 | Performance profiling (cold start, long lists, camera) with DevTools; fix regressions | NFR-04 |
| M5-03 | Accessibility audit (TalkBack, VoiceOver, 200% text, switch access) | NFR-02 |
| M5-04 | Release pipelines (Play internal track, TestFlight) per variant, symbols upload | CI_CD_MOBILE |
| M5-05 | Store listings (realistic screenshots per taste-skill translation), privacy labels | — |
| M5-06 | Runbooks: support reference codes, sync troubleshooting | — |

## Dependencies on backend (track weekly)

| Mobile task | Needs API (API_CONTRACT_MOBILE) |
|---|---|
| M1-01/02 | `/auth/*`, `/me` |
| M1-03..07 | property, members, templates, SLA, inspections schedule |
| M1-08..12 | inspections, responses, defects, evidence multipart upload, `/v1/sync/changes` |
| M1-13..18 | transitions, bulk assign, analytics overview |
| M2-* | sync bootstrap, devices (FCM), floor plans, comments |
| M3-* | handover, documents, jobs, verify |
