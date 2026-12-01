# AVENOR Mobile — Support & Operations Runbooks (M5-06)

Operational guide for Support, QA, and Release Engineering covering support reference codes, offline sync troubleshooting, DevTools profiling, and production release operations.

---

## 1. Support Reference Codes (`AppFailure` → Resolution)

Every API request sends a client-generated `X-Request-Id` (UUIDv4) and receives `error.request_id` on failure. Ask users for the **Support Code** and **Request ID** shown in error dialogs or Sync Center, then correlate directly in `avenor-be` structured logs (`request_id`).

| Support Code | HTTP / Source | Meaning | User Action | Support / Ops Action |
|---|---|---|---|---|
| `INVALID_CREDENTIALS` | 401 | Wrong email or password | Re-enter credentials or use Forgot Password | Check account status in Org Admin |
| `UNAUTHENTICATED` | 401 | Access + refresh token expired or session revoked | Sign in again (local offline queue is preserved for the same `userId`) | Check `GET /v1/me/sessions` or refresh token reuse revocation in backend logs |
| `FORBIDDEN` / `WRONG_APP` | 403 | User lacks permission or signed into wrong app flavor | Switch to AVENOR Field / Admin or contact PM | Verify role & project membership in `AUTHORIZATION_MATRIX.md` |
| `NOT_FOUND` | 404 | Resource deleted or outside tenant scope | Pull to refresh; if from QR, verify token | Confirm `X-Organization-Id` matches resource tenant |
| `VERSION_CONFLICT` | 409 | Another user updated the same defect/record while offline | Open **Sync Center → Conflicts** → choose *Keep mine* (rebased patch), *Use server*, or field-by-field merge | Inspect `serverSnapshotJson` vs local payload if escalated |
| `STATUS_CONFLICT` | 409 | `expected_status` mismatch (e.g., PM reassigned or cancelled while offline) | Open **Sync Center → Conflicts** → *Review again* or *Discard my action* | Never auto-merge transitions (`OFFLINE_SYNC_DESIGN.md` §2) |
| `IDEMPOTENCY_IN_PROGRESS` | 409 | Previous retry with same `Idempotency-Key` is still executing on server | Wait — app auto-retries using `Retry-After` | Normal under flaky cellular; verify completion in 30s |
| `IDEMPOTENCY_KEY_REUSED` | 422 | Same idempotency key sent with a different payload | Export draft copy & report bug | Engineering investigation on outbox coalescing |
| `HAS_DEPENDENTS` / `DUPLICATE` | 409 | Entity cannot be deleted due to children or duplicate code | Resolve dependent records or pick unique unit code | — |
| `VALIDATION_ERROR` | 413 / 415 / 422 | Invalid field, unsupported file MIME, or file exceeds server limit | Fix highlighted fields; re-capture photo in-app | Verify backend max upload size and MIME sniffing (`SEC-10`) |
| `CLIENT_UPDATE_REQUIRED` | 426 | App `X-Client-Version` below backend minimum | Update app from Play Store / App Store (**do not uninstall** — offline queue is preserved) | Confirm minimum version policy in backend config |
| `RATE_LIMITED` | 429 | Too many requests | Wait for automatic `Retry-After` backoff | Check for retry storms in backend metrics |
| `NETWORK` / `OFFLINE` | Client / Timeout | No internet, DNS failure, or TLS error | Continue working offline in Field; sync resumes automatically | If TLS error on all networks, check `TLS_CERT_PINS` rotation (`§4`) |
| `STORAGE_LOW` / `CAPTURE_BLOCKED` | Client (`StorageWatchdog`) | Free device storage < 1 GB (warn) or < 300 MB (capture blocked) | Free up phone space or run *Clean up synced originals* in Sync Center | Never bypass block — prevents silent photo loss (`NFR-05`) |
| `SERVER_ERROR` | 5xx | Backend transient error | App retries automatically with exponential backoff | Page backend on-call with `X-Request-Id` |

---

## 2. Offline Sync Troubleshooting (`OFFLINE_SYNC_DESIGN.md`)

### 2.1 "Still trying" banner after 8+ attempts
- **Cause:** Transient network/5xx/429 errors never discard user data; after 8 attempts `SyncCenterPage` surfaces *"Still trying — last error: ..."*.
- **Fix:**
  1. Verify device connectivity (try opening another online screen or `GET /healthz`).
  2. Tap **Sync now** in Sync Center to reset `next_attempt_at` immediately.
  3. If `last_error_code` is `401` or `426`, resolve sign-in or update the app first — the cycle intentionally pauses on auth/update failures.

### 2.2 Sync cycle appears stuck / won't start
- **Cause:** Single-flight DB lease (`sync_leases` table, lock `sync_cycle`) is held by an active foreground or background cycle (TTL = 2 minutes).
- **Fix:** Wait up to 2 minutes for an interrupted worker's lease to expire automatically, then tap **Sync now**. Foreground and background workers never run simultaneously (`M2-01`).

### 2.3 Evidence photo stuck in `uploading` or `failed`
- **Cause:** Cellular drop mid-upload or file size/MIME rejection.
- **Behavior:** Uploads restart cleanly from byte 0 using the same `Idempotency-Key` and evidence UUIDv7 (zero duplicates on server).
- **Fix:** Switch to Wi-Fi and tap **Retry** in Sync Center. Confirm original file exists in app documents dir (never cache dir). If `VALIDATION_ERROR`, re-capture photo (server accepts JPEG/PNG only; app converts HEIC via `ImageCompressor`).

### 2.4 Conflict on Inspection or Defect (`VERSION_CONFLICT` / `STATUS_CONFLICT`)
- **Field edit (`VERSION_CONFLICT`):** Open Conflict Resolution (`F-SYN-02`), compare *On this phone* vs *On server*, pick per-field or *Keep mine* (rebases `base_version`) or *Use server*.
- **Inspection cancelled/reassigned:** Local draft is kept intact as orphaned — tap **Export copy** before confirming **Discard** (`BR-SYN-04`).

### 2.5 User wants to sign out with pending offline ops
- **Rule:** Never uninstall the app or clear app data before syncing!
- Sign-out dialog lists exact pending/failed counts with 3 options:
  1. **Sync now** (recommended)
  2. **Keep on this phone for next sign-in** (encrypted DB remains scoped to `userId:orgId`; other users cannot read it)
  3. **Delete from this phone** (requires explicit confirmation; permanently discards unsynced local drafts)

---

## 3. Performance Profiling Procedure (M5-02 / NFR-04)

Run profiling on a **physical mid-range Android device** in `--profile` mode (never debug mode):

```powershell
# Profile Field app against real staging/local backend
flutter run --profile --flavor fieldStaging -t lib/main_field.dart --dart-define=API_BASE_URL=http://<host>:8080

# Measure cold start trace
flutter run --profile --trace-startup --flavor fieldStaging -t lib/main_field.dart --dart-define=API_BASE_URL=http://<host>:8080
```

### Verification Targets (`NFR-04`)
- **Cold start:** `timeToFirstFrameRasterizedMicros` < 2.5 s (2,500,000 µs) in `build/start_up_info.json`.
- **Checklist tap latency:** `KAnswerControl` tap → frame painted < 100 ms (verified in `test/performance/performance_regression_test.dart`).
- **Long lists (1,000 defects):** 60 fps (< 16.6 ms/frame), lazy `ListView.builder` with `ValueKey`, `RepaintBoundary` around `KProgressRuler` and spinning `SyncBadge`.
- **Camera & Compression:** `ImageCompressor` runs in a background `Isolate.run` (≤ 2560 px, JPEG q=85) so UI thread never drops frames during capture.

---

## 4. Release, Symbolication & Pin Rotation Operations (M5-04 / ADR-020)

### 4.1 Triggering a Production Release
Each app versions independently (`CI_CD_MOBILE.md` §2):
```bash
git tag field-v1.0.0+1 && git push origin field-v1.0.0+1
git tag admin-v1.0.0+1 && git push origin admin-v1.0.0+1
```
`.github/workflows/release.yml` runs quality gates, builds obfuscated AAB + IPA with `--split-debug-info`, archives symbols, and uploads to Google Play Internal Track (`draft`) & Apple TestFlight. Promote manually after smoke testing.

### 4.2 De-obfuscating Production Stack Traces (`SEC-15`)
Download the `symbols-<app>-<platform>-<version>` artifact from the GitHub Release workflow run:
```bash
flutter symbolize -i crash_stacktrace.txt -d build/symbols/field/android/app.android-arm64.symbols
```

### 4.3 Rotating TLS Certificate Pins (`ADR-020`)
1. Generate SHA-256 DER pin of both the **current** and **next/backup** certificate:
   ```bash
   openssl x509 -in cert.pem -outform DER | openssl dgst -sha256 -binary | openssl enc -base64
   ```
2. Set GitHub Actions secret `PROD_TLS_CERT_PINS` to `sha256/<current>,sha256/<backup>` (always include at least one backup pin).
3. Ship app update with both pins *before* rotating server certificates; remove old pin only after minimum version enforcement (`426`).

### 4.4 Running Live Contract Tests Against `avenor-be`
```powershell
flutter test test/contract/ --dart-define=API_BASE_URL=http://localhost:8080
```
