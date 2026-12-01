<div align="center">
  <img src="assets/logo/app_icon.png" alt="AVENOR Logo" width="84" />
  <h1>AVENOR Mobile</h1>
  <p><strong>Precision in Every Detail.</strong><br/>Offline-first Building Handover &amp; Quality Assurance platform built with Flutter.</p>
  <p>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Architecture-Clean%20%2B%20Feature--First-2F2824" alt="Architecture" />
    <img src="https://img.shields.io/badge/Local--First-Drift%20%2B%20SQLCipher-A65F3F" alt="Local-First" />
    <img src="https://img.shields.io/badge/Tests-70%20Passing-147A3A" alt="Tests" />
  </p>
</div>

---

## Overview

**AVENOR** replaces paper checklists, scattered chat photos, and spreadsheet defect trackers with a single traceable mobile workflow for property developers, site inspectors, contractors, and unit owners.

```mermaid
flowchart LR
    A[Schedule Inspection] --> B[Inspect Unit Offline]
    B --> C[Report Defects + Evidence]
    C --> D[Assign Contractor + SLA]
    D --> E[Submit Repair + After Photo]
    E --> F[Verify / Reject Repair]
    F --> G[Handover Approvals + Signature]
    G --> H[QR-Verifiable PDF Document]
```

There is **no web admin dashboard** — both site operations and project administration ship as two native mobile apps from one Flutter codebase using build flavors.

### Two Apps, One Codebase

| App Flavor | Product Name | Target Roles | Connectivity Model |
|---|---|---|---|
| `field` | **AVENOR Field** | Inspector, Contractor, Unit Owner | Offline-first (SQLCipher + Outbox) for site roles; online-first with cache for Unit Owners |
| `admin` | **AVENOR Admin** | Project Manager, Organization Admin | Online-first with adaptive tablet/phone layouts |

Each app flavor compiles across `dev`, `staging`, and `prod` (6 variants total). Field-only code is excluded from Admin binaries and vice versa, enforced automatically by `tool/check_imports.dart`.

---

## Key Capabilities

### Field Operations (`AVENOR Field`)
- **Offline-first Inspections:** Versioned templates with conditional checklist items, autosave/coalescing, reinspection tracking (`parent_inspection_id`), and queued submission.
- **Evidence Pipeline:** Isolate-based image compression (≤ 2560 px, JPEG q=85, EXIF stripping), SHA-256 verification, normalized vector photo annotations (originals never mutated), GPS tagging with explicit "device-reported" labels, and before-photo ghost overlay in the camera.
- **Defect & Repair Lifecycle:** Enforced state machine (`reported → assigned → in_progress → ready_for_verification → verified/rejected → closed/reopened/voided`), before/after comparison view, floor-plan pin placement, QR unit scanning, and offline-queued `@mentions` comments.
- **Honest Sync Center:** FIFO outbox with dependency ordering, idempotency keys (`Idempotency-Key`), single-flight foreground/background lease lock, `Retry-After` backoff, field-by-field conflict resolution (`F-SYN-02`), offline bootstrap pre-download, and low-storage watchdog.
- **Digital Handover:** Online-only signature capture (`KSignaturePad`, PNG ≤ 200 KB), Inspector → PM → Owner approval sequence, versioned PDF viewer, and public zero-PII QR document verification (`/verify/:qrToken`).

### Enterprise Administration (`AVENOR Admin`)
- **Property & Template Setup:** Multi-project property tree (`Building → Floor → Unit → Room`), pattern-based bulk unit creation with `dry_run` preview, floor plan uploads, unit QR generation, and versioned template editor.
- **Analytics & Filtering:** Live project overview with building and date-range filters, contractor performance & SLA compliance analytics (`A-ANL-01`, responsive cards / sortable table), and multi-dimensional defect filters + bulk contractor assignment.
- **SLA & Escalations:** Calendar-hour SLA policies per severity with configurable multi-level escalation rules (`L1`–`L3`, overdue hours, notified roles) and escalation badges across defect views.
- **Governance & Audit:** Cursor-paginated project audit log viewer (`A-AUD-01`, `ListDetailLayout` on tablet) showing `from_state → to_state` transitions, field diffs, and request metadata; organization settings (`A-SET-02`); active session management (`GET/DELETE /v1/me/sessions`).

---

## Architecture & Engineering Highlights

- **Feature-First Clean Architecture:** Each feature is split into `domain/` (pure Dart entities, repositories, state machines), `data/` (Dio REST + Drift local persistence), and `presentation/` (`field/`, `admin/`, `shared/`).
- **Automated Architecture Guard (`tool/check_imports.dart`):** CI-ready static checker verifying layer purity (pure Dart domain, no cross-feature data imports, flavor entry-point isolation, zero `dev/` fake code in prod entry points, and zero hardcoded `Color(0x...)` / `Colors.*` outside `design_system/tokens/`).
- **State Management & Routing:** GetX (`GetxController`, `Obx`, named `GetPage` routes, `GetMiddleware`) with strict guardrails — controllers never call `Dio`, `Drift`, or `Get.snackbar` directly; screens consume sealed `ViewState<T>` (`Loading`, `Empty`, `Offline`, `Forbidden`, `Failure`, `Success`) and `UiEffectBus`.
- **Encrypted Local Storage:** Per-user, per-organization SQLCipher database (`drift` + `sqlcipher_flutter_libs`) with 256-bit keys stored in `flutter_secure_storage` (Android Keystore / iOS Keychain) for strict multi-tenant isolation.
- **Security Hardening (`SECURITY_MOBILE.md`):**
  - Short-lived JWT + single-flight rotating refresh token interceptor (`ApiClient`).
  - Opt-in build-time SHA-256 DER TLS certificate pinning (`--dart-define=TLS_CERT_PINS=...`, `ADR-020`).
  - Non-blocking root/jailbreak detection with telemetry signal (`DeviceIntegrityService`).
  - Native screen protection (`SecureScreenGuard`) applying Android `FLAG_SECURE` (`MainActivity.kt`) and iOS app-switcher blur (`AppDelegate.swift`) on signature and document-verification screens.
  - Optional biometric unlock (`local_auth`) and automatic PII/token redaction in structured logs.
- **Design System ("Architectural Warmth"):** Custom Material 3 theme extension (`KColors`, `KTypography`, `KSpacing`), bundled Inter variable font for offline launch, WCAG 2.2 AA contrast-tested tokens, adaptive window size classes (`Compact`, `Medium`, `Expanded`, `Large`), and `en`/`id` localization.

---

## Tech Stack

| Layer | Technologies |
|---|---|
| Framework & Language | Flutter 3, Dart 3 |
| State, DI & Routing | `get` (GetX) with sealed `ViewState<T>` & `UiEffectBus` |
| Networking | `dio` (request ID, auth, tenant context, `Idempotency-Key`, `ServerClock`, single-flight refresh) |
| Local Database | `drift`, `sqlite3`, `sqlcipher_flutter_libs`, `flutter_secure_storage` |
| Security & Auth | `local_auth`, `crypto`, native `MethodChannel` (`FLAG_SECURE` / iOS blur) |
| Media & Utilities | `image`, `qr_flutter`, `connectivity_plus`, `uuid` (UUIDv7), `intl`, `lucide_icons_flutter` |
| Testing | `flutter_test`, `mocktail`, `fake_async`, golden tests, WCAG contrast tests |

---

## Project Structure

```text
lib/
├── app/                # Flavor entry routes, middlewares, adaptive shells (field/ & admin/)
├── bootstrap/          # App initialization, DI registration, security & sync wiring
├── core/               # Config, Drift DB, Dio ApiClient, SyncEngine, Security, l10n
├── design_system/      # Tokens (KColors/KTypography/KSpacing), Theme, K* components, Adaptive layouts
├── features/           # Feature-first modules (authentication, projects, inspections, defects,
│                       #   repairs, evidence, floor_plans, handover, documents, audit,
│                       #   members, notifications, templates, sync_center)
└── dev/                # Dev-only component gallery & contract fakes (excluded from prod entry points)
tool/
└── check_imports.dart  # Static architecture boundary & design-token enforcement
docs/                   # ADRs, PRD, domain model, state machines, API contract, design system, roadmap
```

---

## Getting Started

### Prerequisites
- Flutter SDK (3.x) & Dart SDK (`^3.14.0`)
- Backend API (`avenor-be`, Go + Echo) running locally or on staging

### Setup
```bash
flutter pub get
flutter gen-l10n
```

### Run Against Real Backend
Override the API base URL with `--dart-define=API_BASE_URL=<url>`:

```bash
# AVENOR Field (Inspector / Contractor / Unit Owner)
flutter run --flavor fieldDev -t lib/main_field.dart \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080

# AVENOR Admin (Project Manager / Organization Admin)
flutter run --flavor adminDev -t lib/main_admin.dart \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

Optional build-time TLS certificate pinning:
```bash
--dart-define=TLS_CERT_PINS=sha256/<primaryPin>,sha256/<backupPin>
```

### Verification & Quality Gates
```bash
# Enforce clean-architecture import boundaries & zero hardcoded colors
dart run tool/check_imports.dart

# Static analysis
flutter analyze --no-fatal-infos --no-fatal-warnings

# Full unit, widget, golden, contrast, and E2E contract test suite
flutter test
```

---

## Documentation

Full architecture and product documentation lives under [`docs/`](docs/README.md):

- [Architecture Decision Records (ADR-001…ADR-020)](docs/00-decisions/DECISIONS.md)
- [Product Overview & Glossary](docs/01-product/PRODUCT_OVERVIEW.md)
- [Workflow State Machines](docs/02-domain/WORKFLOW_STATE_MACHINES.md) & [Authorization Matrix](docs/02-domain/AUTHORIZATION_MATRIX.md)
- [API Contract (Mobile)](docs/02-domain/API_CONTRACT_MOBILE.md)
- [Flutter Architecture](docs/03-mobile/FLUTTER_ARCHITECTURE.md), [Offline Sync Design](docs/03-mobile/OFFLINE_SYNC_DESIGN.md), [Security Requirements](docs/03-mobile/SECURITY_MOBILE.md)
- [Design System](docs/04-design/DESIGN_SYSTEM.md) & [Development Roadmap](docs/05-delivery/DEVELOPMENT_ROADMAP.md)
