# AVENOR — API Contract (as consumed by mobile)

**Source of truth for endpoints:** the backend's Postman collection `avenor-be/postman/AVENOR-API.postman_collection.json` and its generated table `avenor-be/docs/03-api/ENDPOINT_CATALOG.md` (backend ADR-B05: Postman instead of OpenAPI). This file keeps only what the mobile apps must know to consume it, and is what `FakeRemoteDataSource` implements in `dev` (ADR-009). When the two disagree, raise it — the fix goes into both repos in the same change.

## 1. Conventions

| Topic | Convention |
|---|---|
| Base URL | `API_BASE_URL` from flavor config, e.g. `https://api.staging.avenor.id`; all paths start with `/v1` |
| Format | JSON, `snake_case`, RFC 3339 UTC timestamps, UUID strings |
| Auth | `Authorization: Bearer <access_token>` (JWT, 15 min) + rotating refresh token (`POST /v1/auth/refresh`) |
| Tenant context | `X-Organization-Id: <uuid>` on every authenticated request except `/v1/me` and `/v1/auth/*` |
| Client identity | `X-Client-App: field\|admin`, `X-Client-Version: 1.4.0+42`, `X-Client-Platform: android\|ios` (never used for authorization) |
| Tracing | `X-Request-Id: <uuid>` per request (echoed back) |
| Idempotency | `Idempotency-Key: <sync operation id>` on every POST/PUT/PATCH/DELETE; server stores the result 72 h and replays it with header `Idempotent-Replay: true` |
| Concurrency | Field updates send `expected_version`; transitions send `expected_status` |
| Pagination | Cursor: `?limit=50&cursor=<opaque>` → `meta.next_cursor`, `meta.has_more` |
| Filtering/sorting | `?filter[status]=assigned,in_progress&filter[severity]=critical&sort=-deadline&q=crack` |
| Language | `Accept-Language: id\|en` |
| Server time | `Date` header on every response → `ServerClock` offset (BR-SLA-04) |
| Allowed actions | Resource responses include `allowed_actions` (state machine × permissions) — use it to show buttons; still handle 403/409/422 |

## 2. Envelopes & errors

```json
{ "data": { }, "meta": { "request_id": "…", "next_cursor": null, "has_more": false } }
{ "error": { "code": "VALIDATION_FAILED", "message": "…", "details": [ { "field": "title", "code": "too_short", "message": "…" } ], "request_id": "…" } }
```

Full code list: `avenor-be/docs/03-api/API_ERROR_CONVENTIONS.md`. Mobile mapping (`core/network/error_mapper.dart`):

| HTTP / code | `AppFailure` | Sync engine class |
|---|---|---|
| 401 `TOKEN_EXPIRED` | refresh once (single-flight) | pause queue |
| 401 `UNAUTHENTICATED`, `REFRESH_TOKEN_REUSED` | `UnauthenticatedFailure` → sign in | pause queue |
| 403 `FORBIDDEN`, `TENANT_MISMATCH`, `ACCOUNT_DEACTIVATED` | `ForbiddenFailure` | permanent |
| 404 `NOT_FOUND` | `NotFoundFailure` (tombstone locally) | permanent |
| 409 `VERSION_CONFLICT`, `STATUS_CONFLICT` | `ConflictFailure(serverSnapshot = details.server)` | conflict |
| 409 `DUPLICATE` | permanent (identical replays return 200, not 409) | permanent |
| 409 `IDEMPOTENCY_IN_PROGRESS`, 429, 5xx, timeouts | transient | backoff (honor `Retry-After`) |
| 413, 415, 422 (`VALIDATION_FAILED`, `TRANSITION_NOT_ALLOWED`, `RULE_VIOLATION`, `CHECKSUM_MISMATCH`) | `ValidationFailure` / rule message | permanent |
| 426 `CLIENT_UPDATE_REQUIRED` | `UpdateRequiredFailure` | pause queue |
| 401 `INVALID_CREDENTIALS` | inline sign-in error | — |
| 409 `HAS_DEPENDENTS` | `ValidationFailure` (explain what still depends on it) | permanent |
| 400 `BAD_REQUEST`, `UNKNOWN_FILTER`, `UNKNOWN_SORT`; 422 `IDEMPOTENCY_KEY_REUSED` | `ServerFailure` (client bug — report with request id) | permanent |

## 3. Endpoints by mobile feature

Names are the request names in the Postman collection (folder / request).

| Mobile area (roadmap) | Endpoints |
|---|---|
| Auth (M1-01) | `POST /v1/auth/login`, `/refresh`, `/logout`, `/password/forgot`, `/password/reset`, `/invitations/{token}/accept`; `GET /v1/me`, `PATCH /v1/me`, `POST /v1/me/password` |
| Org & members (M1-04) | `GET/PATCH /v1/organization`, `/v1/organization/members` (also readable with `project.member.manage`, so PMs can pick users), `/v1/organization/invitations`, `/v1/contractor-companies` (+ technician invitations), `/v1/projects/{id}/members` |
| Projects & property (M1-03/06) | `/v1/projects`, `/v1/projects/{id}/sla`, buildings, floors, unit types, `/v1/projects/{id}/units` (+ `/units/bulk?dry_run=`), `/v1/units/{id}` (+ `/timeline`, `/rooms`, `/owners/invitations`) |
| Templates (M1-05) | `/v1/templates`, `/v1/templates/{id}/publish`, `/v1/templates/{id}/copy`, `GET /v1/template-versions/{id}` (immutable, cache forever) |
| Inspections (M1-07..13) | `GET /v1/inspections?filter[assignee]=me`, `POST /v1/inspections` (+ `/bulk`), `PUT /v1/inspections/{id}/responses/{item_id}`, `POST /v1/inspections/{id}/transitions` |
| Defects & repairs (M1-11..16, M1-21) | `POST /v1/defects`, `GET /v1/defects`, `PATCH /v1/defects/{id}`, `POST /v1/defects/{id}/transitions` (incl. `add_progress`, no status change), `POST /v1/defects/bulk-assign`, `GET /v1/defects/{id}/events` |
| Evidence (M1-10, M2-04/06) | `POST /v1/evidence` (multipart), `POST /v1/evidence/{id}/original`, `PUT /v1/evidence/{id}/annotations`, `POST /v1/evidence/{id}/void`, `GET /v1/evidence/{id}` |
| Files | signed URLs `GET /v1/files/{file_id}?v=&exp=&sig=` (no auth header, valid 15 min) |
| Sync (M0-08, M1-19, M2-10) | `GET /v1/sync/changes?scope=project:{id}&cursor=`, `GET /v1/sync/bootstrap?scope=project:{id}` — template versions are not in the feed: fetch `GET /v1/template-versions/{id}` for ids referenced by inspections |
| Analytics (M1-18) | `GET /v1/projects/{id}/analytics/overview` |
| Notifications (M2-08) | `POST /v1/me/devices`, `GET /v1/notifications`, `POST /v1/notifications/{id}/read`, `/read-all` |
| QR & floor plans (M2-07/09) | `GET /v1/units/by-qr/{token}`, `GET /v1/units/{id}/qr`, `POST/GET /v1/projects/{id}/floor-plans`, `PUT /v1/defects/{id}/marker` |
| Comments (M2-11) | `GET/POST /v1/defects/{id}/comments` |
| Handover & documents (M3) | `GET/POST /v1/units/{id}/handover`, `PUT /v1/handovers/{id}/checklist/{key}`, `POST /v1/handovers/{id}/transitions` (signature as base64 PNG), `POST /v1/documents/generate` (202, then poll `GET /v1/documents/{id}`), `GET /v1/documents`, `GET /v1/documents/verify/{qr_token}` (public) |
| Enterprise (M4) | `GET /v1/projects/{id}/audit`, `/analytics/contractors`, `GET/DELETE /v1/me/sessions` |

## 4. Evidence upload (multipart to the API, files stored in the server folder)

Backend ADR-B04: no object storage — the API stores files in its storage folder. One request per file:

```mermaid
sequenceDiagram
    participant App
    participant API
    App->>App: file saved + sha256, op queued (id = Idempotency-Key)
    App->>API: POST /v1/evidence multipart {file, metadata{id, kind, owner id, sha256, device time, gps, source}}
    API->>API: stream to temp, check size, magic bytes (JPEG/PNG), sha256
    API-->>App: 201 evidence {id, urls{thumb, display}, server_received_at}
    App->>App: mark synced, schedule local cleanup
```

- Limit 15 MB per file; JPEG or PNG only (HEIC converted on device).
- A failed or interrupted upload is simply retried from the start with the **same** Idempotency-Key and evidence id; the server never creates two records (same id + same hash → 200 with the existing evidence; different hash → `409 DUPLICATE`).
- Progress comes from Dio `onSendProgress`. Uploads are not resumable mid-file — keep the device-side compression (A-15) so files stay small.
- Display/thumbnail URLs may point to the original for a few seconds until the server finishes generating derivatives; always use the URLs returned by the latest response and refresh them when they expire (`urls_expire_at`).
