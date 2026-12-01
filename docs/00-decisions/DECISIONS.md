# AVENOR Mobile — Architecture Decision Records

> Status legend: **Accepted** = binding for implementation. **Proposed** = default until the owner confirms; see `OPEN_QUESTIONS.md`.
> When this file conflicts with the Master Product Definition (`docs/source/MASTER_BRIEF.md`), **this file wins** — every deviation is recorded here with its reason.

---

## ADR-001 — GetX replaces BLoC for state management, DI and routing

- **Status:** Accepted (owner directive)
- **Context:** The master brief (§5.2, §7.2) recommends BLoC. The product owner chose **GetX**.
- **Decision:** Use the `get` package for state management (`GetxController`, `Rx`, `Obx`), dependency injection (`Bindings`, `Get.put/lazyPut`, `GetxService`) and routing (`GetPage`, `GetMiddleware`).
- **Consequences / guardrails** (because GetX makes it easy to skip layers):
  1. Controllers never call `Dio`, `drift` or platform plugins directly — only repositories/use cases.
  2. Screen state is an explicit sealed `ViewState<T>` (loading/empty/error/offline/forbidden/success), never a set of loose booleans.
  3. No `Get.context`, `Get.snackbar`, `Get.dialog` or `Get.to` inside controllers — controllers emit UI effects; views render them (see `STATE_MANAGEMENT_GETX.md`).
  4. Every controller is unit-tested with fake repositories; `Get.reset()` runs in `tearDown`.
  5. Route middlewares are a UX convenience only. Authorization is enforced by the backend.

## ADR-002 — Two app flavors × three environment flavors

- **Status:** Accepted (owner directive: "admin di mobile, pisahkan pakai flavor")
- **Decision:** Build two installable apps from one codebase:

| App flavor | Product name | Roles served | Connectivity model |
|---|---|---|---|
| `field` | AVENOR Field | Inspector, Contractor, Unit Owner | Offline-first (Inspector, Contractor); online-first with cache (Unit Owner) |
| `admin` | AVENOR Admin | Project Manager, Organization Admin | Online-first with read cache |

  Each app flavor is built for `dev`, `staging`, `prod` → 6 variants (`fieldDev`, `fieldStaging`, `fieldProd`, `adminDev`, …).
- **Reconciling with the brief:** the brief says "do not use flavors as a replacement for RBAC". This decision keeps that rule:
  - The flavor decides **which modules are compiled into the binary** and which navigation shell is offered.
  - The **backend** decides what a user may see and do, on every request. A Project Manager who installs AVENOR Field gets no extra power; a Contractor who installs AVENOR Admin is refused at login (role-compatibility check) and by every API call anyway.
- **Consequence:** Field-only code is not shipped in the admin binary and vice versa (separate entry points and route tables), which reduces attack surface and APK size.

## ADR-003 — No web admin; administration lives in AVENOR Admin

- **Status:** Accepted (brief §2.1 + owner directive)
- Project setup, property tree, templates, SLA, assignments, team membership, handover approval and audit review are mobile screens in the `admin` flavor, designed responsively so they are comfortable on tablets.

## ADR-004 — Local-first data layer from Phase 1

- **Status:** Accepted
- **Context:** The brief places offline-first in Phase 2. Retrofitting offline into an online-only data layer means rewriting every repository.
- **Decision:** From the first feature, repositories in offline-capable modules **read from the local database and write through an outbox**. Phase 1 ships the outbox with a simple foreground sync; Phase 2 adds background sync, backoff tuning, conflict UI and evidence upload resilience.
- **Consequence:** Slightly more work in Phase 1; no rewrite later.

## ADR-005 — drift (on SQLite) for local persistence

- **Status:** Accepted
- **Decision:** `drift` + `sqlite3_flutter_libs` (SQLite as the brief requires) for typed queries, migrations and reactive streams. Encryption at rest via SQLCipher (`sqlcipher_flutter_libs`), key stored in Flutter Secure Storage — see ADR-016.
- **Rejected:** raw `sqflite` (no type safety, manual migrations), Hive/Isar (not SQLite, weak relational integrity).

## ADR-006 — Client-generated UUIDv7 identifiers for offline-creatable records

- **Status:** Accepted — the backend accepts client UUIDs as primary keys (Q-01 answered; backend `DATABASE_SCHEMA.md` §1)
- **Decision:** Inspections, checklist responses, defects, evidence, repair submissions and comments get a UUIDv7 generated on the device. That ID is the server primary key too. No local-ID ↔ server-ID remapping.
- **Why:** remapping IDs across dependent offline records (defect → evidence → transition) is the most common source of duplicates and orphaned records.

## ADR-007 — Outbox + delta-pull synchronization

- **Status:** Accepted (endpoint shapes defined by the backend catalog; see `API_CONTRACT_MOBILE.md`)
- **Push:** every local mutation enqueues a `SyncOperation` whose ID is sent as the `Idempotency-Key` header. Operations are ordered and may declare dependencies.
- **Pull:** `GET /v1/sync/changes?scope=…&cursor=…` returns upserts and tombstones since a cursor.
- Full design: `docs/03-mobile/OFFLINE_SYNC_DESIGN.md`.

## ADR-008 — Dio with an interceptor chain

- **Status:** Accepted
- Interceptors, in order: request ID → auth header → organization context → client app/version headers → idempotency header passthrough → token refresh (single-flight) → error mapping to `AppFailure`. Logging interceptor in `dev` only, with redaction.

## ADR-009 — Contract fakes are allowed only for dev and tests

- **Status:** Accepted
- **Context:** The brief says "do not use mock data as a substitute for implemented production workflows". The backend does not exist yet, but the owner wants mobile first.
- **Decision:** A `FakeRemoteDataSource` implementing `API_CONTRACT_MOBILE.md` may be bound **only** in the `dev` environment and in tests. `staging` and `prod` builds fail at startup if a fake is bound (assert in bootstrap + CI check).
- **Definition of Done** has two levels (see `DEVELOPMENT_ROADMAP.md`): **Contract-complete** (works end-to-end against the fake) and **Integrated** (works against the real backend). A feature is never reported "done" at the first level.

## ADR-010 — WCAG-safe token variants without changing brand hexes

- **Status:** Proposed (needs brand owner sign-off, Q-14) — re-measured for the AVENOR palette (ADR-019)
- Measured contrast: Burnished Copper `#A65F3F` passes as text on Porcelain (4.85) but not on Limestone (4.27) → `accentText #9B5638` (brand §6); Stone Taupe `#D8CFC2` is 1.54:1 on Porcelain, too low for input outlines → `controlBorder #8F8274`; success/warning text need darker variants (`#147A3A`, `#A3480A`) on Limestone. Brand hexes stay as they are for fills and accents; text uses validated "text-safe" variants. Details and measurements: `docs/04-design/DESIGN_SYSTEM.md` §4.

## ADR-011 — Inter is bundled as an asset

- **Status:** Accepted
- `google_fonts` fetches fonts at runtime, which breaks first launch offline. Ship Inter (variable or 400/500/600/700) under `assets/fonts/` with its licence.

## ADR-012 — Responsive layout via Material 3 window size classes

- **Status:** Accepted
- Compact `<600`, Medium `600–839`, Expanded `840–1199`, Large `≥1200` (logical px). Shells switch between bottom navigation, navigation rail and rail + list-detail. Details: `RESPONSIVE_LAYOUT.md`.

## ADR-013 — Handover approval and signature capture are online-only

- **Status:** Proposed (Q-08)
- Signing must be confirmed by the server immediately so two parties never sign different versions of a handover document. The UI shows a clear "Connect to sign" state when offline.

## ADR-014 — GetX named routes with middlewares; deep links map to named routes

- **Status:** Accepted
- Route names live in one `AppRoutes` class per app flavor. Middlewares handle auth redirect, role-shell selection and flavor compatibility. Details: `NAVIGATION_SPECIFICATION.md`.

## ADR-015 — Photo annotations are a vector overlay; originals are never edited

- **Status:** Accepted
- Annotations (arrows, circles, freehand, text) are stored as normalized-coordinate JSON next to the evidence. A rendered (flattened) preview may be generated for reports, but the original capture file and its hash are kept unchanged.

## ADR-016 — Encrypt the local database and scope it per user

- **Status:** Proposed (Q-09 device sharing)
- One encrypted database file per `userId + organizationId`. Logout with pending operations shows the pending list and requires an explicit choice (sync now / keep for this user / discard with confirmation). Data is never silently deleted.

## ADR-017 — Modular feature folders, not a package-per-feature monorepo

- **Status:** Accepted
- One Flutter app package with feature-first folders. Split into local packages only when a measurable need appears (build time, reuse). Matches the brief's "avoid overengineering".

## ADR-018 — Backend contract: Go + Echo API documented by Postman, files in a server folder

- **Status:** Accepted (owner directive for the backend, 2026-11)
- The API is documented by the backend's Postman collection (`avenor-be/postman/`), not OpenAPI. `API_CONTRACT_MOBILE.md` points to it.
- Files are stored in a folder on the API server (no object storage). Uploads are `multipart/form-data` to `POST /v1/evidence`; downloads use short-lived signed `/v1/files/...` URLs. The presigned-upload flow drafted earlier is replaced; upload retry restarts the file with the same Idempotency-Key.
- Server accepts JPEG/PNG only; the app converts HEIC and compresses before upload (A-15).

## ADR-019 — Rebrand to AVENOR (brand revision)

- **Status:** Accepted (owner, `docs/source/BRAND_REVISION_AVENOR.md`)
- Product name KENSORA → **AVENOR** in all documentation, identifiers and placeholders (app names AVENOR Field / AVENOR Admin, IDs `id.avenor.*`, domains `*.avenor.id`, repos `avenor-mobile` / `avenor-be`). The original master brief in `docs/source/` keeps its old name as a historical source.
- Visual direction "Architectural Warmth — Premium, Minimal, Precise" with Limestone / Warm Charcoal / Burnished Copper replaces brief §8 (navy/ivory/brass). Brand revision wins on name and visuals; the master brief and these ADRs still govern everything functional and technical — nothing else changes.
- Token roles, measured contrast and the remaining sign-off items: `DESIGN_SYSTEM.md` §2 and §4 (ADR-010, Q-14).

## ADR-020 — Optional build-time TLS certificate pinning (SEC-05)

- **Status:** Accepted (Phase 4, M4-07)
- **Context:** `SECURITY_MOBILE.md` SEC-05 requires TLS-only traffic (`usesCleartextTraffic=false`, ATS default) and a recorded decision on certificate pinning before production. Hardcoding a single leaf certificate pin risks bricking offline field devices on CDN/CA rotation.
- **Decision:** Keep standard OS CA validation as the default and support opt-in SHA-256 DER certificate pinning via build-time `--dart-define=TLS_CERT_PINS=sha256/<pin1>,sha256/<backupPin>` (`TlsPinningPolicy` in `lib/core/security/security_hardening.dart`). When pins are configured in release CI, always include at least one backup pin (intermediate/next cert) before rotating.
- **Consequence:** Zero risk of unplanned field lockouts while still enabling strict pinning per release flavor when operations manages pin rotation.
