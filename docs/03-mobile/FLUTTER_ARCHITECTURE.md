# AVENOR Mobile — Flutter Architecture & App Structure

Stack: **Flutter (stable) · Dart 3 (null safety, sealed classes, records) · GetX · Dio · drift/SQLite (SQLCipher) · freezed/json_serializable**.
Principles: feature-first, clean-architecture layering *where it pays off*, local-first data, server-authoritative rules, no overengineering.

## 1. System context

```mermaid
flowchart LR
    subgraph Devices
      F[AVENOR Field<br/>Inspector · Contractor · Owner]
      A[AVENOR Admin<br/>PM · Org Admin]
    end
    F -- "HTTPS REST /v1 + multipart uploads" --> API[(AVENOR API<br/>Go + Echo)]
    A -- HTTPS REST /v1 --> API
    API --> FS[[Storage folder<br/>evidence, plans, PDFs]]
    API --> PG[(PostgreSQL)]
    API --> R[(Redis: queue, rate limits)]
    API --> FCM[Firebase Cloud Messaging]
    FCM -. push .-> F
    FCM -. push .-> A
```

## 2. Layers inside the app

```mermaid
flowchart TB
    subgraph Presentation
      V["View (GetView of Controller)"] --> C[GetxController<br/>Rx ViewState + UiEffect]
      B[Binding] -. registers .-> C
    end
    subgraph Domain
      UC[Use case<br/>only when logic spans repos]
      RI[Repository interface]
      SM[State machines · validators · entities]
    end
    subgraph Data
      RImpl[Repository impl]
      LDS[Local data source<br/>drift DAO]
      RDS[Remote data source<br/>Dio]
      OB[Outbox]
    end
    C --> UC --> RI
    C --> RI
    C --> SM
    RImpl -.implements.-> RI
    RImpl --> LDS
    RImpl --> RDS
    RImpl --> OB
    OB --> SE[Sync engine · core/sync]
    SE --> RDS
```

Rules:

1. **View** renders state and forwards user intent. No business logic, no `Get.find` outside `GetView`/`GetWidget`, no Futures started in `build`.
2. **Controller** owns screen state. Talks to repositories/use cases only. No Dio, drift, plugins, `BuildContext`.
3. **Use cases** exist only when logic spans repositories or is reused (e.g. `SubmitInspection` validates responses + photos + enqueues transition). Single-call pass-through use cases are not created.
4. **Repository** is the only place that knows where data lives. Offline-capable repositories: read = local DB stream; write = local transaction + outbox op in the same transaction.
5. **Data sources** are dumb: map DTO ↔ JSON / rows; no decisions.
6. **Domain** is pure Dart: entities (freezed), enums, state machines, validators. 100% unit-testable without Flutter.

## 3. Folder structure

```text
lib/
├── main_field.dart                 # bootstrap(AppFlavor.field)
├── main_admin.dart                 # bootstrap(AppFlavor.admin)
├── main_field_fake.dart            # dev only: Field against contract fake (ADR-009)
├── main_admin_fake.dart            # dev only
├── dev/                            # FakeRemoteDataSource + fixtures; never reachable from main_field/main_admin
│
├── bootstrap/
│   ├── bootstrap.dart              # zones, error handlers, env, services, runApp
│   ├── app_config.dart             # AppConfig(appFlavor, environment, apiBaseUrl, …)
│   └── core_bindings.dart          # permanent GetxServices
│
├── app/
│   ├── avenor_app.dart            # GetMaterialApp (theme, l10n, routes from flavor)
│   ├── field/
│   │   ├── field_routes.dart       # route names (FieldRoutes.today …)
│   │   ├── field_pages.dart        # List<GetPage> — only Field screens imported
│   │   └── shells/                 # inspector_shell, contractor_shell, owner_shell
│   └── admin/
│       ├── admin_routes.dart
│       ├── admin_pages.dart
│       └── shells/                 # pm_shell (Org Admin = PM shell + extra destinations)
│
├── core/
│   ├── config/                     # flavor enums, env loading (--dart-define-from-file)
│   ├── domain/                     # Result, AppFailure, ViewState, enums, value objects
│   ├── network/                    # ApiClient (Dio), interceptors/, error_mapper.dart
│   ├── database/                   # AppDatabase (drift), tables/, daos/, migrations/
│   ├── sync/                       # SyncEngine, OutboxDao, SyncScheduler, backoff, conflicts
│   ├── files/                      # FileStore: evidence files, hashing, compression
│   ├── security/                   # SessionService, PermissionService, SecureStore
│   ├── services/                   # Connectivity, ServerClock, Location, Push, Logger
│   ├── l10n/                       # ARB files (app_en.arb, app_id.arb)
│   └── utils/
│
├── design_system/
│   ├── tokens/                     # colors, typography, spacing, radii, motion, elevation
│   ├── theme/                      # ThemeData light/dark, ThemeExtensions
│   ├── layout/                     # WindowSize, AdaptiveScaffold, ListDetailLayout, Gutter
│   └── components/                 # KButton, KTextField, StatusChip, SeverityBadge, SyncBadge,
│                                   # ProgressRuler, SectionHeader, KListTile, EmptyState, …
│
└── features/
    ├── authentication/
    ├── organization/
    ├── projects/                   # projects + property tree (buildings/floors/units/rooms)
    ├── templates/                  # admin editor + shared template models
    ├── inspections/
    ├── defects/
    ├── repairs/
    ├── evidence/                   # capture, annotation, gallery, upload
    ├── floor_plans/
    ├── handover/
    ├── documents/
    ├── notifications/
    ├── comments/
    ├── analytics/
    ├── audit/
    ├── members/                    # admin: members, contractor companies
    ├── settings/                   # admin: project/org settings, SLA
    ├── sync_center/                # field: pending/failed/conflicts UI
    └── profile/
```

Each feature folder:

```text
features/defects/
├── data/
│   ├── datasources/   defect_remote_data_source.dart · defect_local_data_source.dart
│   ├── models/        defect_dto.dart (json_serializable) · mappers
│   └── repositories/  defect_repository_impl.dart
├── domain/
│   ├── entities/      defect.dart (freezed)
│   ├── repositories/  defect_repository.dart (abstract)
│   ├── state_machine/ defect_state_machine.dart
│   └── usecases/      submit_repair.dart, verify_repair.dart (only where justified)
└── presentation/
    ├── shared/        widgets used by both apps (DefectCard, DefectTimeline)
    ├── field/         views + controllers + bindings for Field
    └── admin/         views + controllers + bindings for Admin
```

The folder list is a map, not a scaffold: create a feature folder when its first task starts (brief §7.1).

### Import boundaries (enforced in CI by `tool/check_imports.dart`)

| From | May import | Must not import |
|---|---|---|
| `app/field/**`, `main_field.dart` | `features/*/presentation/{field,shared}`, core, design_system | `features/*/presentation/admin/**`, `app/admin/**` |
| `app/admin/**`, `main_admin.dart` | `features/*/presentation/{admin,shared}`, core, design_system | `features/*/presentation/field/**`, `app/field/**` |
| `features/X/domain` | `core/domain` | Flutter, GetX, Dio, drift, other features' data/presentation |
| `features/X/data` | own domain, core | other features' data or presentation |
| `features/X/presentation` | own domain, other features' **domain**, core, design_system | other features' data |
| `design_system/**` | Flutter only | GetX controllers, features, core/network |

The CI script walks the import graph from each `main_*.dart` and fails if a forbidden path is reachable — this is what keeps admin code out of the Field binary.

## 4. Key packages

Versions are pinned at project setup (latest stable that supports the current Flutter stable) and recorded in `pubspec.lock`; do not copy versions from this document.

| Concern | Package | Why |
|---|---|---|
| State, DI, routing | `get` | ADR-001 |
| HTTP | `dio` | interceptors, upload progress, cancellation |
| Local DB | `drift`, `sqlite3_flutter_libs` → `sqlcipher_flutter_libs` | ADR-005, ADR-016 |
| Models | `freezed`, `freezed_annotation`, `json_serializable`, `build_runner` | immutable entities, unions |
| Secure storage | `flutter_secure_storage` | tokens, DB key |
| Connectivity | `connectivity_plus` (+ reachability ping to `/healthz`) | interface up ≠ internet |
| Background work | `workmanager` | Android WorkManager / iOS BGTaskScheduler |
| Camera / picker | `camera`, `image_picker` | in-app capture with ghost overlay; gallery when allowed |
| Image processing | `flutter_image_compress` (+ `image` in isolate for EXIF orientation) | A-15 |
| Hashing | `crypto` (SHA-256, streamed in isolate) | BR-EVD-05 |
| Location | `geolocator`, `permission_handler` | GPS tagging with accuracy |
| QR | `mobile_scanner`; `qr_flutter` (admin share) | FR-PROP-07 |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | FR-NTF-01 |
| PDF view | `pdfrx` (evaluate) | in-app preview |
| Signature | `signature` (evaluate) or custom `CustomPainter` | FR-HND-05 |
| Biometrics | `local_auth` | FR-AUTH-08 |
| Icons | `lucide_icons_flutter` (or Material Symbols) — one family only | brief §8.6 |
| i18n | `flutter_localizations`, `intl`, gen-l10n | NFR-09 |
| IDs | `uuid` (v7) | ADR-006 |
| Crash reporting | `firebase_crashlytics` or `sentry_flutter` (choose one) | NFR-07 |
| Tests | `flutter_test`, `mocktail`, `integration_test`, `fake_async`; drift in-memory DB | `TESTING_STRATEGY.md` |
| Lints | `very_good_analysis` or `flutter_lints` + custom rules | consistency |

Prefer maintained packages (recent releases, null-safe, both platforms). If a package is unmaintained, wrap it behind an interface in `core/services` so it can be swapped.

## 5. Cross-cutting building blocks

```dart
// core/domain/result.dart
sealed class Result<T> { const Result(); }
final class Ok<T> extends Result<T> { const Ok(this.value); final T value; }
final class Err<T> extends Result<T> { const Err(this.failure); final AppFailure failure; }

// core/domain/app_failure.dart
sealed class AppFailure { const AppFailure(); }
final class NetworkFailure extends AppFailure { const NetworkFailure(); }
final class UnauthenticatedFailure extends AppFailure { const UnauthenticatedFailure(); }
final class ForbiddenFailure extends AppFailure { const ForbiddenFailure(); }
final class NotFoundFailure extends AppFailure { const NotFoundFailure(); }
final class ValidationFailure extends AppFailure {
  const ValidationFailure(this.fieldErrors, {this.message});
  final Map<String, String> fieldErrors; final String? message;
}
final class ConflictFailure extends AppFailure {
  const ConflictFailure(this.code, {this.serverSnapshot});
  final String code; final Object? serverSnapshot;
}
final class ServerFailure extends AppFailure { const ServerFailure(this.requestId); final String? requestId; }
final class StorageFailure extends AppFailure { const StorageFailure(this.reason); final String reason; }
final class UpdateRequiredFailure extends AppFailure { const UpdateRequiredFailure(); }
```

Repositories return `Result<T>` (or `Stream<T>` for local reads) and **never throw** across the layer boundary. Unexpected exceptions are caught in the repository, logged with request ID, and mapped to `ServerFailure`/`StorageFailure`.

## 6. Bootstrap sequence

1. `WidgetsFlutterBinding.ensureInitialized()`; read `AppConfig` from `--dart-define-from-file`.
2. Guard: `assert`/throw if `environment != dev` and a fake data source is configured (ADR-009).
3. Init crash reporting + `FlutterError.onError` + `PlatformDispatcher.instance.onError`.
4. `Get.put` permanent services in order: `Logger` → `SecureStore` → `ServerClock` → `Connectivity` → `ApiClient` → `SessionService` → (after sign-in) `AppDatabase` (per user/org) → `PermissionService` → `SyncEngine` → `PushService`.
5. `runApp(AvenorApp(config))` — `GetMaterialApp` with the flavor's pages and initial route `/splash`, which decides sign-in vs shell.

## 7. Error, logging and telemetry

- One `ErrorMapper` converts `DioException`/HTTP errors to `AppFailure`; the UI maps failures to copy in one place (`failure_messages.dart`), never `e.toString()`.
- Logs: structured (`event`, `requestId`, `opId`, `entity`, `durationMs`); no tokens, passwords, signatures, owner phone/email in logs or crash reports.
- Every API call carries `X-Request-Id`; error states show a short reference ("Ref 7F3A") for support.
