# AVENOR Mobile — Flavor Configuration

Two dimensions (ADR-002):

| Dimension | Values | Controls |
|---|---|---|
| `app` | `field`, `admin` | Entry point, route table, shells, app name, icon, application ID |
| `env` | `dev`, `staging`, `prod` | API base URL, logging, crash reporting project, Firebase project, ID suffix, ribbon |

→ 6 variants: `fieldDev`, `fieldStaging`, `fieldProd`, `adminDev`, `adminStaging`, `adminProd`.

**Flavors are packaging, not permissions.** Never read the flavor to decide whether a user may do something; use `PermissionService` (see `AUTHORIZATION_MATRIX.md`).

## 1. Identity per variant (placeholders until Q-20 is answered)

| Variant | App name | Android applicationId / iOS bundle ID | Icon |
|---|---|---|---|
| fieldDev | AVENOR Field DEV | `id.avenor.field.dev` | field icon + "DEV" band |
| fieldStaging | AVENOR Field STG | `id.avenor.field.stg` | field icon + "STG" band |
| fieldProd | AVENOR Field | `id.avenor.field` | field icon |
| adminDev | AVENOR Admin DEV | `id.avenor.admin.dev` | admin icon + "DEV" band |
| adminStaging | AVENOR Admin STG | `id.avenor.admin.stg` | admin icon + "STG" band |
| adminProd | AVENOR Admin | `id.avenor.admin` | admin icon |

Icon direction: both use the AVENOR mark on Warm Charcoal `#302B28`; Field uses a Limestone mark, Admin a light-copper `#D08A66` mark (Burnished Copper on Charcoal is only 2.88:1) — distinguishable on a home screen without reading the label (DESIGN_SYSTEM §9).

## 2. Dart side

```text
lib/main_field.dart        → bootstrap(AppFlavor.field)                      # real API, all envs
lib/main_admin.dart        → bootstrap(AppFlavor.admin)
lib/main_field_fake.dart   → bootstrap(AppFlavor.field, overrides: fakeApi)  # dev only, imports lib/dev/
lib/main_admin_fake.dart   → bootstrap(AppFlavor.admin, overrides: fakeApi)
lib/dev/                   → FakeRemoteDataSource + fixtures (never imported by main_field/main_admin)
env/dev.json          → { "ENV": "dev", "API_BASE_URL": "...", "USE_FAKE_API": "false", ... }
env/dev_fake.json     → same + "USE_FAKE_API": "true"
env/staging.json
env/prod.json
```

```dart
enum AppFlavor { field, admin }
enum AppEnvironment { dev, staging, prod }

final class AppConfig {
  const AppConfig({required this.flavor, required this.environment, required this.apiBaseUrl,
                   required this.useFakeApi, required this.enableHttpLogs});
  final AppFlavor flavor;
  final AppEnvironment environment;
  final Uri apiBaseUrl;
  final bool useFakeApi;
  final bool enableHttpLogs;

  static AppConfig fromEnvironment(AppFlavor flavor) {
    const env = String.fromEnvironment('ENV');
    const url = String.fromEnvironment('API_BASE_URL');
    const fake = bool.fromEnvironment('USE_FAKE_API');
    final environment = AppEnvironment.values.byName(env);
    if (fake && environment != AppEnvironment.dev) {
      throw StateError('Fake API is only allowed in dev (ADR-009).');
    }
    return AppConfig(flavor: flavor, environment: environment, apiBaseUrl: Uri.parse(url),
        useFakeApi: fake, enableHttpLogs: environment == AppEnvironment.dev);
  }
}
```

`env/*.json` holds **non-secret** configuration only. Anything secret (signing keys, Firebase service accounts, store credentials) lives in CI secrets. `google-services.json` / `GoogleService-Info.plist` are per variant and are injected by CI, not committed for staging/prod.

## 3. Android (`android/app/build.gradle.kts`)

```kotlin
android {
    flavorDimensions += listOf("app", "env")
    productFlavors {
        create("field")   { dimension = "app"; applicationId = "id.avenor.field" }
        create("admin")   { dimension = "app"; applicationId = "id.avenor.admin" }
        create("dev")     { dimension = "env"; applicationIdSuffix = ".dev"; versionNameSuffix = "-dev" }
        create("staging") { dimension = "env"; applicationIdSuffix = ".stg"; versionNameSuffix = "-stg" }
        create("prod")    { dimension = "env" }
    }
}
```

Resources per variant: `android/app/src/<flavor>/res/` for icons and `values/strings.xml` (`app_name`); Firebase config at `android/app/src/<app><Env>/google-services.json`.

## 4. iOS

- One Xcode scheme per variant: `fieldDev`, `fieldStaging`, `fieldProd`, `adminDev`, `adminStaging`, `adminProd` (scheme name = Flutter `--flavor` value).
- Build configurations `Debug-<variant>`, `Release-<variant>`, `Profile-<variant>` with an `.xcconfig` each setting `PRODUCT_BUNDLE_IDENTIFIER`, `APP_DISPLAY_NAME`, `ASSETCATALOG_COMPILER_APPICON_NAME`.
- Firebase plist copied by a build phase script from `ios/config/<variant>/GoogleService-Info.plist`.
- Background tasks: register `BGTaskSchedulerPermittedIdentifiers` (`id.avenor.field.sync`) in Field variants only.

## 5. Commands

```bash
# run
flutter run --flavor fieldDev  -t lib/main_field.dart --dart-define-from-file=env/dev.json
flutter run --flavor adminDev  -t lib/main_admin.dart --dart-define-from-file=env/dev.json

# run against the contract fake (no backend yet) — dev flavor only
flutter run --flavor fieldDev  -t lib/main_field_fake.dart --dart-define-from-file=env/dev_fake.json

# build
flutter build appbundle --flavor fieldProd -t lib/main_field.dart --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols/field
flutter build ipa       --flavor adminProd -t lib/main_admin.dart --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols/admin
```

Add these to `Makefile` / `melos`-free scripts (`tool/run.sh field dev`) and to VS Code `launch.json` / Android Studio run configurations so nobody types them by hand.

## 6. What differs per app flavor

| Aspect | Field | Admin |
|---|---|---|
| Route table | `FieldPages` | `AdminPages` |
| Shells | Inspector / Contractor / Owner (chosen by permissions) | PM (Org Admin sees extra destinations) |
| Offline engine | Full outbox + background sync | Read cache; mutations online-only with retry on transient errors |
| Camera, GPS, QR scan, signature | Yes | QR **display/share**, floor-plan upload; no capture flows |
| Background task registration | Yes | No |
| Default theme | System (light outdoors recommended in onboarding) | System |

## 7. CI checks tied to flavors

1. Build all 6 variants on every merge to `main` (dev/staging) and on release tags (prod).
2. `tool/check_imports.dart`: no admin presentation reachable from `main_field.dart`, and vice versa.
3. `staging`/`prod` builds must use `main_field.dart`/`main_admin.dart`; CI fails if `lib/dev/**` is reachable from those entry points, if a `*_fake.dart` entry point is used with a non-dev flavor, or if `USE_FAKE_API=true` outside `dev`.
4. App size report per variant (track growth; alert on > 10% jump).
