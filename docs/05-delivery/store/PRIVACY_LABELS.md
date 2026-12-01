# AVENOR Mobile — Store Privacy Labels & Data Safety (M5-05)

Applies to both **AVENOR Field** (`id.avenor.field`) and **AVENOR Admin** (`id.avenor.admin`). Derived directly from `docs/03-mobile/SECURITY_MOBILE.md` (`SEC-01`–`SEC-20`).

---

## 1. Summary Commitments

- **Data Used to Track You:** **None.** No third-party ad SDKs, no cross-app tracking, no IDFA/AAID collection.
- **Data Sold or Shared with Data Brokers:** **Never.**
- **Encryption in Transit:** 100% TLS (`usesCleartextTraffic=false`, iOS ATS enabled, optional SHA-256 DER pinning via `ADR-020`).
- **Encryption at Rest (Device):** SQLCipher 256-bit encrypted local DB per user + organization (`SEC-03`, `SEC-08`); access/refresh tokens and DB keys stored exclusively in Android Keystore / iOS Keychain (`SEC-01`).
- **Account & Data Deletion:** Managed by the customer's Organization Admin and via `POST /v1/auth/logout` / `DELETE /v1/me/sessions/{id}`; local DB and evidence files are cleared upon confirmed local deletion or app uninstall.

---

## 2. Apple App Store — App Privacy Details

| Data Category | Data Type | Collected | Linked to User | Used for Tracking | Purpose |
|---|---|---|---|---|---|
| **Contact Info** | Name, Email Address, Phone Number (optional) | Yes | Yes | No | App Functionality (authentication, member directory, handover documents) |
| **User Content** | Photos (inspection/defect/repair evidence), Drawn Signatures, Defect Comments | Yes (Field; Admin uploads floor plans) | Yes | No | App Functionality (quality assurance record & handover PDF) |
| **Location** | Precise / Approximate Location | Optional (Field only, opt-in per capture) | Yes | No | App Functionality (device-reported GPS metadata attached to site photos; app works fully without location) |
| **Identifiers** | User ID, Device ID (app-generated UUID for session & FCM push registration) | Yes | Yes | No | App Functionality (active sessions list, remote sign-out, push notifications) |
| **Diagnostics** | Crash Data, Performance Data, Non-blocking Device Integrity Signal (`SEC-16`) | Yes | No (PII, tokens, emails, and signatures redacted per `SEC-12`) | No | App Functionality & Analytics (stability & security telemetry) |

---

## 3. Google Play — Data Safety Form Mapping

| Question | Answer | Notes |
|---|---|---|
| Does your app collect or share any of the required user data types? | **Yes (Collects only; does not share with third parties)** | All data goes strictly to the customer's AVENOR backend API. |
| Is all of the user data collected by your app encrypted in transit? | **Yes** | HTTPS/TLS enforced; cleartext disabled. |
| Do you provide a way for users to request that their data is deleted? | **Yes** | Users can revoke sessions in-app (`Profile → Active sessions`), clear local data on sign-out, and request account deactivation/deletion via their Organization Admin or support URL (`https://avenor.id/privacy/delete`). |
| **Personal info** (Name, Email, User ID, Phone) | Collected · Required (Phone optional) | Account management, RBAC, audit attribution. |
| **Photos and videos** (Photos) | Collected · Optional/Workflow-driven | Evidence capture (Field) & floor plans (Admin). Stored in sandboxed app documents dir (`android:allowBackup="false"`). |
| **Location** (Precise location) | Collected · Optional (Field only) | Requested at capture time with pre-prompt (`SEC-18`); labelled "device-reported". |
| **App info and performance** (Crash logs, Diagnostics) | Collected · Automated | Redacted of tokens, passwords, emails, and signature payloads (`SEC-12`). |
| **Device or other IDs** | Collected · App-scoped UUID & FCM token | Session management (`FR-AUTH-07`) and push notifications (`FR-NTF-01`). |

---

## 4. Runtime Permission Strings (iOS `Info.plist` & Android Pre-Prompts)

| Permission | App | User-Facing Purpose String |
|---|---|---|
| Camera (`NSCameraUsageDescription`) | Field | *"AVENOR Field uses the camera to capture inspection, defect, and repair evidence photos and scan unit QR codes."* |
| Photo Library (`NSPhotoLibraryUsageDescription`) | Field, Admin | *"Used to select evidence photos (when permitted by project policy) or upload floor plan images."* |
| Location When In Use (`NSLocationWhenInUseUsageDescription`) | Field | *"Optional: attaches device-reported GPS coordinates to site evidence photos. You can inspect and report defects without enabling location."* |
| Face ID (`NSFaceIDUsageDescription`) | Field, Admin | *"Optional: unlocks AVENOR locally after inactivity without replacing your organization sign-in."* |
| Notifications | Field, Admin | *"Alerts you about assigned repairs, SLA deadlines, verification results, and handover approvals."* |
