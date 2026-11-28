# AVENOR Mobile — Offline-First & Synchronization Design

Offline-first is a core requirement (brief §4.8). This design covers the Field app (Inspector, Contractor). Owner flows and the Admin app are online-first with a read cache (A-13) and reuse the same DB + cache layer without the outbox for most writes.

## 1. Goals and invariants

1. **No data loss**: every user action is committed to the local DB before the UI confirms it.
2. **No false success**: "Synced" only after the server confirms with 2xx (BR-SYN-01).
3. **No duplicates**: client UUIDs (ADR-006) + `Idempotency-Key` = operation ID (BR-SYN-02).
4. **Server is the authority** for status transitions, permissions, SLA and eligibility.
5. **Explainable**: the user can always see what is pending, what failed and why (Sync Center).

## 2. Data ownership & offline scope

| Data | Owner / writer | Offline create/edit | Conflict policy |
|---|---|---|---|
| Property tree, templates, SLA, settings | PM/Org Admin (Admin app, online) | Read-only cache in Field | Server wins (pull overwrites) |
| Inspection (draft, responses, submit) | Assigned Inspector only (BR-INS-02) | ✅ | Single writer → conflicts only if PM cancels/reassigns → op fails with reason; local draft kept as "orphaned", exportable |
| Checklist responses | Assigned Inspector | ✅ | Last write by the single writer; server rejects if inspection not `in_progress` |
| Defect create | Inspector | ✅ | No conflict (new UUID) |
| Defect fields (title, description, room, severity, category) | Inspector (own, early states), PM | ✅ (Inspector) | Field-level merge with `base_version`; same field changed on both sides → conflict UI |
| Defect status transitions | Per state machine | ✅ queued | Never merged. `expected_status` mismatch → 409 → conflict; server state shown, user re-decides |
| Evidence | Capturer | ✅ | Append-only, no conflicts; void is a separate op |
| Annotations | Evidence owner | ✅ | Last write wins per evidence (single owner) |
| Comments | Author | ✅ | Append-only |
| Handover approvals / signatures | — | ❌ online-only (ADR-013) | — |

## 3. Local schema (drift)

Every synced table has these columns:

| Column | Type | Meaning |
|---|---|---|
| `id` | TEXT (UUID) PK | same as server ID |
| `organization_id`, `project_id` | TEXT | scoping and cleanup |
| `server_version` | INTEGER NULL | last version confirmed by server (null = never synced) |
| `sync_status` | TEXT | `local_only`, `pending`, `syncing`, `synced`, `failed`, `conflict` |
| `updated_at_local` | INTEGER (epoch ms) | last local change |
| `updated_at_server` | INTEGER NULL | from server |
| `deleted_at` | INTEGER NULL | tombstone from server pull |

Device-only tables:

```text
sync_operations
  id TEXT PK                 -- UUIDv7, also the Idempotency-Key
  entity_type TEXT           -- 'defect', 'inspection', 'checklist_response', 'evidence', ...
  entity_id TEXT
  op_type TEXT               -- 'create', 'patch', 'upsert', 'transition', 'upload', 'void'
  payload TEXT (JSON)
  base_version INTEGER NULL
  depends_on TEXT NULL       -- op id that must succeed first
  status TEXT                -- 'pending','in_flight','succeeded','failed','conflict','cancelled'
  attempts INTEGER DEFAULT 0
  next_attempt_at INTEGER
  lease_until INTEGER NULL   -- crash-safe lock for in_flight
  last_error_code TEXT NULL
  last_error_message TEXT NULL
  created_at INTEGER
  INDEX (status, next_attempt_at), INDEX (entity_type, entity_id)

file_blobs
  id TEXT PK                 -- evidence id
  original_path TEXT         -- app documents dir, never in cache dir
  upload_path TEXT NULL      -- compressed derivative
  sha256 TEXT, size_bytes INTEGER, mime_type TEXT
  state TEXT                 -- 'stored','compressing','ready','uploading','committed','cleanup_due'
  cleanup_after INTEGER NULL

sync_cursors
  scope TEXT PK              -- 'project:<id>'
  cursor TEXT, last_pulled_at INTEGER
```

Migrations: drift `schemaVersion` + step-by-step `MigrationStrategy`; every migration has a test that opens a DB from the previous version's fixture (`TESTING_STRATEGY.md`).

## 4. Write path

```mermaid
sequenceDiagram
    participant UI as Controller
    participant R as Repository
    participant DB as drift (one transaction)
    participant E as SyncEngine
    UI->>R: reportDefect(draft)
    R->>DB: insert defect (sync_status=pending)
    R->>DB: insert sync_operation(create defect)
    R->>DB: insert file_blobs + op(upload) depends_on create
    DB-->>R: commit
    R-->>UI: Ok(defectId)  (UI shows "Saved on this phone")
    R->>E: nudge()
    E->>E: if online → run cycle
```

The entity row and its operations are written **in one transaction** — there is never a pending row without an operation, or an operation without a row.

**Coalescing:** consecutive `patch`/`upsert` ops for the same entity that are still `pending` (not in flight) are merged into one op (payload merged, same `base_version`). Transitions are never coalesced.

## 5. Sync cycle

```text
runCycle():
  if !connectivity.hasInternet → return
  acquire single-flight lock (DB lease row, expires 2 min)  // foreground + background safe
  1. PUSH: loop
       op = next pending op where next_attempt_at <= now and dependencies succeeded
            order by created_at
       mark in_flight (lease)
       send with Idempotency-Key = op.id
       on 2xx  → apply server response to entity (server_version, status, code, timestamps),
                 sync_status = synced if no other pending ops for entity; op = succeeded
       on transient → attempts++, next_attempt_at = backoff(attempts); op = pending
       on 401  → stop cycle, ask session to refresh/sign-in
       on 409  → op = conflict, entity sync_status = conflict, store server snapshot
       on permanent → op = failed, entity sync_status = failed; dependents stay blocked
  2. UPLOAD files for evidence ops (state machine in file_blobs; one multipart request per file)
  3. PULL: for each active scope → GET /v1/sync/changes?cursor
       upsert rows where local row has no pending ops (or newer server_version);
       rows with pending ops: store server snapshot for later rebase
       apply tombstones; save cursor
  release lock; publish SyncSummary (pending, failed, conflicts, lastSuccessAt)
```

**Backoff:** `delay = min(cap, base × 2^(attempts−1)) × jitter(0.8–1.2)`, base 2 s, cap 15 min. `Retry-After` overrides. After 8 transient attempts the op stays `pending` but the user is shown "Still trying — last error: …" (transient errors never turn into data loss).

**Triggers:** connectivity regained · app resumed · after any local write (debounced 2 s) · manual "Sync now" · periodic background task (Android WorkManager ≥ 15 min with network constraint; iOS BGAppRefresh/BGProcessing best-effort) · push "data changed" silent notification (P2).

## 6. Evidence upload

```mermaid
stateDiagram-v2
    [*] --> stored: captured, hashed, saved to app documents dir
    stored --> compressing: background isolate
    compressing --> ready: derivative written (A-15)
    ready --> uploading: POST /v1/evidence (multipart)
    uploading --> ready: interrupted / transient error (retry whole file, same key)
    uploading --> committed: 201 or 200 replay from API
    committed --> cleanup_due: + 14 days (configurable)
    cleanup_due --> [*]: delete local original (thumb kept)
```

- Capture writes to the app **documents** directory (not cache — the OS may purge cache).
- SHA-256 is computed on the original and on the derivative; the server verifies the uploaded one and stores it in its storage folder (backend ADR-B04).
- Uploads are not resumable mid-file; an interrupted upload restarts from byte 0 with the same Idempotency-Key and evidence id (no duplicates).
- Upload progress is shown per file and aggregated per defect; large queues upload one file at a time on cellular, up to 3 in parallel on Wi-Fi.
- If `preserveOriginalEvidence = true`, the original is uploaded afterwards with `POST /v1/evidence/{id}/original`.

## 7. Conflict resolution UI (P2; P1 shows "Needs attention" + "Use server version")

| Conflict | Screen shows | Choices |
|---|---|---|
| Field edit (`VERSION_CONFLICT`) | Field-by-field: "On this phone" vs "On server", changed fields highlighted | Keep mine (rebased patch with new base_version) · Use server · per-field pick |
| Transition (`STATUS_CONFLICT`) | "This defect was changed to *Assigned → Rejected* by Andi at 10:42 before your action synced." | Review again (opens detail with server state) · Discard my action |
| Inspection cancelled/reassigned | "This inspection was cancelled by Sari: *wrong unit*." | Keep a copy (export PDF/JSON to share) · Discard |
| Permission revoked (`FORBIDDEN`) | "You no longer have access to this project." | Discard · Contact PM (copy details) |

Discarding always asks for confirmation and lists exactly what will be lost (BR-SYN-04).

## 8. Pull scope & storage budget

- **Metadata:** Field pulls every project where the user has a Field role through `GET /v1/sync/changes`, scoped by the server: inspectors get the whole project (AUTHORIZATION_MATRIX scope 1), contractors only their company's defects and the units, rooms, evidence and submissions those touch. Template versions referenced by inspections are fetched by id (immutable, cached forever).
- **Files** are downloaded only for the user's own work: assigned inspections (± 7 days) and their units, defects assigned to/reported by the user, open defects of assigned units, floor plans (thumbnail + display size). Other evidence loads on demand when online.
- "Prepare for offline" (P2) runs `GET /v1/sync/bootstrap` for selected projects and shows the download size first.
- Storage watchdog: below 1 GB free → warning banner; below 300 MB → camera capture blocked with explanation (never silently fail to save a photo).

## 9. Session, logout and tenants

- One encrypted DB per `userId:organizationId` (`avenor_<hash>.db`); key in secure storage (ADR-016).
- Organization switch closes the DB and opens the other — no cross-tenant rows in memory.
- Logout with pending/failed ops: dialog lists them → *Sync now* · *Keep on this phone for next sign-in* · *Delete from this phone* (typed confirmation).
- Token expiry while offline is fine: queued ops wait; on reconnect the refresh token is used. If the refresh token also expired, the user signs in again and the queue continues under the same user (verified by `userId` match; another user signing in cannot see or send the previous user's queue).

## 10. Time

- `ServerClock` keeps `offset = serverDate − deviceNow` from every response; SLA countdowns use `deviceNow + offset`.
- Payloads send `client_time` (device) — stored as device-reported; audit uses server time.

## 11. Observability

`SyncSummary` stream feeds: global badge, Sync Center, and anonymized telemetry events (`sync_cycle_completed {pushed, failed, conflicts, durationMs}`), never payload contents.

## 12. Test matrix (must pass before Phase 2 is "done")

Maps brief §11 critical scenarios 1–5:

| # | Scenario | Test level |
|---|---|---|
| 1 | Create inspection + defects + photos offline, kill app, reopen → all present | integration (airplane mode emulation) |
| 2 | Submit after reconnect → server has exactly one inspection submission | integration against fake + contract test |
| 3 | Upload fails at 50% → retried from byte 0 with the same Idempotency-Key, one evidence record | unit (file state machine) + integration (fault-injecting HTTP adapter) |
| 4 | Retry storm (timeouts after server committed) → no duplicates | unit with fake server honoring idempotency |
| 5 | Two users edit same defect field → conflict UI, no silent overwrite | unit + widget |
| — | Background + foreground cycles at once → single-flight holds | unit with two engines on same DB |
| — | DB migration from every previous schema version | unit |
