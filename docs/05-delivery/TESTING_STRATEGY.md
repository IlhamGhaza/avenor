# AVENOR Mobile — Testing Strategy

Meaningful tests over coverage theatre (brief §15.I). Highest test density goes where bugs cost the most: **sync engine, state machines, permissions, evidence files**.

## 1. Pyramid

| Level | Tooling | What | Runs |
|---|---|---|---|
| Unit (pure Dart) | `test`, `mocktail`, `fake_async` | domain (state machines, validators, conditions), repositories (with in-memory drift + fake remote), sync engine, mappers, interceptors, GetX controllers | every push |
| Widget | `flutter_test` | components (all states), screens with test bindings, role-gated actions | every push |
| Golden | `flutter_test` goldens (+ `alchemist` or similar, evaluate) | components and top screens × Compact/Expanded × light/dark × text 1.0/2.0 | every push (Linux runner, pinned fonts) |
| Integration | `integration_test` on emulator/simulator | end-to-end flows against fake (`*_fake.dart`) | PR to `main` |
| Contract | Dart tests hitting `staging` | each endpoint mobile uses: shapes, error codes, idempotency replay | nightly + before release |
| Manual / exploratory | devices | camera, background sync, push, TalkBack/VoiceOver | per release |

Coverage targets *(proposed)*: domain 95%, sync engine 90%, controllers/repositories 80%, overall reported but not gated.

## 2. Mandatory mobile test list (brief §11)

| Brief item | Where |
|---|---|
| BLoC unit tests → **GetX controller unit tests** (ADR-001) | every controller: initial state, success, empty, failure, offline, forbidden, double-submit guard, effects emitted |
| Repository tests | offline read/write, outbox op created in same transaction, server response applied |
| Widget tests | each screen's state set (`KStateView` cases) |
| Form validation | validators (domain) + field error display + server `details` mapping |
| Navigation | middlewares: unauthenticated, wrong app, missing permission, org context; deep links |
| Offline persistence | kill/restore with drafts; DB migration from every previous schema |
| Synchronization | OFFLINE_SYNC_DESIGN §12 matrix |
| Retry | backoff timing (fake_async), `Retry-After`, max-attempt behaviour |
| Conflict resolution | field conflict merge, transition conflict, inspection cancelled |
| Image upload | file state machine, interrupted upload retried with same key, hash mismatch, restart after crash |
| Permission tests | for every permission key used in UI: hidden for wrong roles; 403 handling rolls back |
| Role-based navigation | correct shell per role combination; owner cannot reach inspector routes |

## 3. Brief §11 critical scenarios → tests

| # | Scenario | Test |
|---|---|---|
| 1 | Inspector creates an inspection while offline | integration: airplane mode (fake connectivity) → start, answer, report defect with photo, kill app, relaunch → all present, ops pending |
| 2 | Inspector submits after reconnecting | integration: reconnect → ops drain in order → fake server holds exactly one submitted inspection |
| 3 | Upload fails halfway | unit: storage PUT fails at 50% → state `uploading` retained → retry succeeds; integration with fault-injecting adapter |
| 4 | Retries without duplicates | unit: server commits but response times out ×3 → replay with same Idempotency-Key → one record |
| 5 | Two users update the same resource | unit/widget: VERSION_CONFLICT → conflict UI → keep mine creates rebased patch |
| 6 | Contractor attempts unauthorized transition | widget: verify/close actions absent for contractor; unit: forced call → 403/422 mapped, UI state unchanged; contract test on staging |
| 7 | Inspector rejects repair evidence | integration: reject with reason → contractor task shows banner, status `rejected` → resubmit → attempt 2 |
| 8 | Critical defects block handover | widget: eligibility reasons rendered, accept disabled; contract test with policy on/off |
| 9 | Cross-organization access | unit: org switch closes DB, no cached entity from org A visible in org B; contract test: request with foreign `X-Organization-Id` → 403 |
| 10 | Handover documents for authorized users only | contract: unauthorized user → 403 on document URL; widget: permission-denied state |

## 4. Test data

- Fixtures in `test/fixtures/` and `lib/dev/fixtures/` share builders (`fixtureDefect(severity: …)`).
- Realistic content (taste-skill rule): Indonesian residential project, towers A/B, units `A-1203`, rooms "Kamar mandi 1", defects like "Retak rambut pada keramik dinding kamar mandi".
- No real personal data; owner names generated.

## 5. Security tests

- Tokens never written outside secure storage (grep test over SharedPreferences keys + unit with fake storage).
- Log redaction unit tests (Authorization header, tokens, emails).
- Prod entry points do not reach `lib/dev/**` (import graph test, CI).
- Logout with pending ops never deletes without confirmation.

## 6. Tooling conventions

- `Get.testMode = true` and `Get.reset()` in tearDown.
- drift: `NativeDatabase.memory()` for unit tests; file DB for migration tests.
- Time: inject `Clock`; use `fake_async` for backoff/SLA countdown.
- Connectivity, camera, location, push behind interfaces in `core/services` → fakes in tests.
- Golden tests run with bundled Inter to be deterministic.
