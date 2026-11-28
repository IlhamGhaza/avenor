# CLAUDE.md — AVENOR Mobile

AVENOR is a Building Handover & Quality Assurance platform: inspections, defects, repairs, evidence, digital handover. This repo is the **Flutter mobile codebase** that produces two apps from one codebase:

- **AVENOR Field** (`field` flavor) — Inspector, Contractor, Unit Owner. Offline-first.
- **AVENOR Admin** (`admin` flavor) — Project Manager, Organization Admin. Replaces any web admin.

There is **no web dashboard**. The backend is a separate, server-only REST API (Go + Echo, PostgreSQL, Redis) in the sibling `avenor-be` repo — documented, not built yet. Its Postman collection (`avenor-be/postman/`) is the API reference.

## 1. Sources of truth (in this order)

1. `docs/00-decisions/DECISIONS.md` — ADRs; overrides the master brief where they differ (e.g. GetX instead of BLoC).
2. `docs/00-decisions/OPEN_QUESTIONS.md` — assumptions `A-xx` we build against, questions `Q-xx` for the owner.
3. The rest of `docs/` (index: `docs/README.md`).
4. `docs/source/MASTER_BRIEF.md` — the original product definition.

If two documents disagree, stop and point it out; don't pick silently. Never invent business rules: if a rule is missing and it affects architecture or data, add a `Q-xx` and ask. Small UI details: choose the default, note it in the PR.

## 2. How to work

1. Read the task in `docs/05-delivery/DEVELOPMENT_ROADMAP.md` (IDs `M<phase>-<nn>`) and every doc it links.
2. For UI work, run the **UI skills workflow** (§5) before writing widgets.
3. Plan → small commits → tests → self-review against the checklists → PR with the DoD checklist.
4. Prefer finishing one end-to-end flow over many half screens.
5. Never claim a feature is done without running it and its tests. "Contract-complete" ≠ "Integrated" (ADR-009).
6. Talk to the owner in Bahasa Indonesia; write code, comments, commit messages and docs in English. UI strings go to ARB files in `en` and `id`.

## 3. Commands

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # freezed, json, drift
flutter gen-l10n

# run (real API)
flutter run --flavor fieldDev -t lib/main_field.dart --dart-define-from-file=env/dev.json
flutter run --flavor adminDev -t lib/main_admin.dart --dart-define-from-file=env/dev.json
# run (contract fake, dev only)
flutter run --flavor fieldDev -t lib/main_field_fake.dart --dart-define-from-file=env/dev_fake.json
flutter run --flavor adminDev -t lib/main_admin_fake.dart --dart-define-from-file=env/dev_fake.json

# quality
dart format .
flutter analyze
dart run tool/check_imports.dart
flutter test                                  # unit + widget + golden
flutter test --update-goldens                 # only when the visual change is intended
flutter test integration_test -d <device>     # uses *_fake entry points
```

All six variants: `fieldDev|fieldStaging|fieldProd|adminDev|adminStaging|adminProd` — see `docs/03-mobile/FLAVOR_CONFIGURATION.md`.

## 4. Hard rules

### Architecture (`docs/03-mobile/FLUTTER_ARCHITECTURE.md`)
- Feature-first: `lib/features/<feature>/{data,domain,presentation/{shared,field,admin}}`. Create folders only when a task needs them.
- Respect import boundaries (CI enforces): Field entry points never reach `presentation/admin/**`, Admin never reaches `presentation/field/**`, domain is pure Dart, prod entry points never reach `lib/dev/**`.
- Repositories return `Result<T>` / `Stream<T>` and never throw across layers. Failures are `AppFailure` subclasses; UI copy for failures lives in one mapper.

### GetX (`docs/03-mobile/STATE_MANAGEMENT_GETX.md`)
- Screens are `GetView<Controller>`; controllers are registered by the route's `Binding`.
- Screen state is a sealed `ViewState<T>` rendered by `KStateView` — every screen gets loading/empty/error/offline/forbidden/success.
- Controllers never touch Dio, drift, plugins or `BuildContext`; no `Get.snackbar/dialog/toNamed/context` in controllers — emit `UiEffect`s.
- `Obx` wraps the smallest widget that changes. No `Get.put` in `build`.

### Flavors & permissions (`AUTHORIZATION_MATRIX.md`)
- Flavors decide what is compiled and which shell shows. **They never grant permissions.**
- UI checks `PermissionService.can(key, projectId)` — never `role ==`. The backend is the authority; every action handles 403.

### Offline & sync (`docs/03-mobile/OFFLINE_SYNC_DESIGN.md`)
- Offline-capable writes: entity row + `sync_operations` row in **one** drift transaction.
- IDs for offline-created records are client UUIDv7; `Idempotency-Key` = operation id.
- Never show "synced"/"submitted" as final before a 2xx from the server.
- Never delete local data with pending operations without explicit user confirmation.
- Status transitions send `expected_status`; never auto-merge transitions.

### Evidence & handover
- Original photos are never modified; annotations are a vector overlay.
- Device time and GPS are labelled "device-reported", never "verified".
- Signatures are online-only and labelled "Signature", never "certified electronic signature".

### Security (`docs/03-mobile/SECURITY_MOBILE.md`)
- Tokens and DB keys only in `flutter_secure_storage`. Local DB is SQLCipher-encrypted, one per user + organization.
- No secrets in the repo; `env/*.json` is non-secret config. No PII or tokens in logs.
- Fake API only in `dev` via `*_fake.dart` entry points.

### UI (`docs/04-design/`)
- Colors, type, spacing only from theme tokens (`context.kColors`, `Theme.of(context)`); no `Color(0x…)` outside `design_system/tokens/`.
- Brand (AVENOR, `docs/source/BRAND_REVISION_AVENOR.md`): Limestone `#F4F0E8` background, Warm Charcoal `#302B28` text/structure, Burnished Copper `#A65F3F` for the primary CTA and selected states only (scarce), Stone Taupe `#D8CFC2` dividers, Warm Gray `#6E6258` secondary text. Copper text on Limestone uses `accentText` `#9B5638`; input outlines use `controlBorder`, not Stone Taupe. Never reuse the old navy/ivory/brass palette.
- Status/severity = icon + label + color, never color alone. Touch targets ≥ 48 dp.
- Responsive by constraints (`LayoutBuilder` + window size classes), not device checks. Test Compact and Expanded, light and dark, text scale 2.0.
- Sentence case, verb + object buttons, no ALL-CAPS labels, no emoji icons, Lucide icons only.

## 5. Mandatory UI skills workflow (owner requirement)

Installed plugins: `frontend-design`, `taste-skill`, `ui-ux-pro-max`. For **every** UI task (`docs/04-design/UI_SKILLS_PLAYBOOK.md`):

1. **frontend-design** — write the screen's design plan, review it against generic defaults (DESIGN_SYSTEM §1.1), revise, then build; self-critique with screenshots/goldens.
2. **ui-ux-pro-max** — query the concern (`--domain ux`) and Flutter rules (`--stack flutter`); before delivery run `references/pro-rules.md` Pre-Delivery Checklist and paste it into the PR. Brand tokens override its palettes; never `--persist --force` over `design-system/avenor/MASTER.md`.
3. **taste-skill** — apply its transferable rules (realistic data, equal edges, plain copy, quiet micro-interactions, one signature moment). Do not run its web gate on the Flutter app.

## 6. Definition of Done (per task)

- [ ] Acceptance criteria of linked user stories met; global criteria G1–G7 (`USER_STORIES.md` §0)
- [ ] Unit tests (domain, repository, controller) + widget tests + goldens where UI changed
- [ ] `flutter analyze`, format, import check, tests green
- [ ] UI skills checklist done (UI tasks)
- [ ] l10n `en` + `id`
- [ ] Docs updated if behaviour, contract or a decision changed (same PR)
- [ ] Status reported as **Contract-complete** or **Integrated**, honestly

## 7. Docs map

| Need | File |
|---|---|
| What & why | `docs/01-product/PRODUCT_OVERVIEW.md`, `PRD.md` |
| Who | `docs/01-product/PERSONAS_AND_JOURNEYS.md` |
| Stories & acceptance | `docs/01-product/USER_STORIES.md` |
| Rules | `docs/01-product/BUSINESS_RULES.md` |
| Domain, states, permissions, API | `docs/02-domain/*` |
| Architecture, GetX, flavors, navigation, sync, security | `docs/03-mobile/*` |
| Design system, layout, components, screens, skills | `docs/04-design/*` |
| Roadmap, tests, CI/CD | `docs/05-delivery/*` |
