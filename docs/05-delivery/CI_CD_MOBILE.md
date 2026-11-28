# AVENOR Mobile — CI/CD

Platform-neutral plan (GitHub Actions or Codemagic). Secrets only in the CI secret store.

## 1. Pipelines

| Trigger | Jobs |
|---|---|
| Every push / PR | `flutter pub get` → `dart format --set-exit-if-changed` → `flutter analyze` → `tool/check_imports.dart` → hardcoded-color & l10n lint → gitleaks → unit + widget + golden tests → coverage report |
| PR to `main` | above + integration tests on Android emulator (fake entry points) + build `fieldDev`, `adminDev` APKs |
| Merge to `main` | build `fieldStaging`, `adminStaging` (Android + iOS) → distribute to internal testers (Firebase App Distribution / TestFlight internal) → nightly contract tests against staging |
| Tag `field-v*` / `admin-v*` | build prod variant → obfuscate + upload symbols → Play internal track / TestFlight → manual promotion |

## 2. Versioning

- Each app versions independently: `field-v1.4.0+42`, `admin-v1.2.0+17` (semver + build number from CI run).
- `X-Client-Version` sent on every request; server can answer 426 for unsupported versions.

## 3. Quality gates

- No failing tests, analyzer clean, goldens unchanged (or updated with reviewer approval and screenshots in PR).
- APK size delta report; alert on > 10% growth.
- UI PRs include the ui-ux-pro-max Pre-Delivery Checklist (UI_SKILLS_PLAYBOOK §5).

## 4. Secrets & config injected by CI

Android keystore + passwords, iOS signing (match / App Store Connect API key), `google-services.json` / `GoogleService-Info.plist` per staging/prod variant, crash-reporter DSN, store credentials. Never in the repo.
