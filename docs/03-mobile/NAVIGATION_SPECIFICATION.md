# AVENOR Mobile — Navigation Specification

Routing: GetX named routes (`GetPage`) per app flavor (ADR-014). Screen IDs refer to `docs/04-design/SCREEN_INVENTORY.md`.

## 1. Launch flow (both apps)

```mermaid
flowchart TD
    S[/splash/] --> T{tokens in secure storage?}
    T -- no --> L[/sign-in/]
    T -- yes --> M{GET /v1/me ok? or cached me when offline}
    M -- 401 --> L
    M -- ok --> C{has a role served by this app?}
    C -- no --> W[/wrong-app/]
    C -- yes --> O{more than one org and none active?}
    O -- yes --> P[/organizations/]
    O -- no --> SH[role shell]
    L --> M
```

Offline at launch with a valid cached session → open the shell with cached `/me`; a banner shows "You're offline. Showing data saved on this phone.".

## 2. Middlewares (UX only — the API enforces access)

| Middleware | Priority | Does |
|---|---|---|
| `AuthMiddleware` | 1 | No session → `/sign-in?redirect=<route>` |
| `AppCompatibilityMiddleware` | 2 | No role for this flavor → `/wrong-app` |
| `PermissionMiddleware(key)` | 3 | Route declares a permission key; missing → `/forbidden` page with "Ask your project manager for access" |
| `OrgContextMiddleware` | 4 | Ensures an active organization is selected |

## 3. Field app (AVENOR Field)

The shell is chosen from permissions, in priority: Inspector → Contractor → Owner. A user with two roles (rare in Field) gets a role switch in the More tab.

### 3.1 Inspector shell

| Destination (bottom bar / rail) | Icon (Lucide) | Root route | Screen |
|---|---|---|---|
| Today | `calendar-check` | `/field/today` | F-INS-01 |
| Units | `building-2` | `/field/units` | F-UNT-01 |
| Verify | `badge-check` | `/field/verify` | F-VER-01 (badge = queue count) |
| Inbox | `bell` | `/field/inbox` | F-NTF-01 |
| More | `menu` | `/field/more` | F-MORE-01 (profile, Sync Center, settings) |

Primary floating action on Today/Units (Compact only): **Scan unit QR** (`scan-line`) → F-QR-01 (P2).

### 3.2 Contractor shell

| Destination | Icon | Root route | Screen |
|---|---|---|---|
| Tasks | `wrench` | `/field/tasks` | F-REP-01 |
| Units | `building-2` | `/field/units` | F-UNT-01 (only units with assigned defects) |
| Inbox | `bell` | `/field/inbox` | F-NTF-01 |
| More | `menu` | `/field/more` | F-MORE-01 |

### 3.3 Owner shell

| Destination | Icon | Root route | Screen |
|---|---|---|---|
| My unit | `home` | `/field/my-unit` | F-OWN-01 |
| Defects | `list-checks` | `/field/my-unit/defects` | F-OWN-03 |
| Documents | `file-text` | `/field/documents` | F-DOC-01 |
| More | `menu` | `/field/more` | F-MORE-01 |

### 3.4 Field route table (detail routes)

| Route | Screen | Params |
|---|---|---|
| `/field/units/:unitId` | F-UNT-02 Unit detail & timeline | |
| `/field/inspections/:id` | F-INS-02 Inspection overview | |
| `/field/inspections/:id/checklist?category=&item=` | F-INS-03 Checklist | deep-jump to item |
| `/field/inspections/:id/review` | F-INS-05 Review & submit | |
| `/field/defects/new?inspectionId=&itemId=&roomId=` | F-DEF-02 Report defect | prefill |
| `/field/defects/:id` | F-DEF-03 Defect detail | |
| `/field/defects/:id/compare` | F-VER-02 Before/after compare & decide | |
| `/field/tasks/:defectId` | F-REP-02 Repair task | |
| `/field/tasks/:defectId/submit` | F-REP-03 Submit repair | |
| `/field/evidence/capture` | F-EVD-01 Camera | returns `List<EvidenceDraft>` via `Get.back(result:)` |
| `/field/evidence/:id` | F-EVD-02 Viewer / annotate | |
| `/field/floor-plans/:planId?defectId=` | F-LOC-01 Floor plan | |
| `/field/handover/:unitId` | F-HND-01/02 | |
| `/field/handover/:unitId/sign` | F-HND-03 Sign (online) | |
| `/field/documents/:id` | F-DOC-02 PDF viewer | |
| `/field/sync` | F-SYN-01 Sync Center | |
| `/field/sync/conflicts/:opId` | F-SYN-02 Resolve conflict | |

## 4. Admin app (AVENOR Admin)

### 4.1 PM shell (Org Admin gets the same shell + "Organization" in More)

| Destination | Icon | Root route | Screen |
|---|---|---|---|
| Overview | `layout-dashboard` | `/admin/overview` | A-HOME-01 |
| Projects | `building-2` | `/admin/projects` | A-PRJ-01 |
| Work | `clipboard-list` | `/admin/work` | A-WRK-01 (segmented: Inspections · Defects · Reviews) |
| Handover | `key-round` | `/admin/handover` | A-HND-01 |
| More | `menu` | `/admin/more` | A-MORE-01 (templates, SLA, members, audit, settings, profile) |

### 4.2 Admin route table

| Route | Screen |
|---|---|
| `/admin/projects/new` · `/admin/projects/:id/edit` | A-PRJ-02 |
| `/admin/projects/:id` | A-PRJ-03 Project home (property tree) |
| `/admin/projects/:id/units/bulk` | A-PRJ-04 Bulk create units |
| `/admin/units/:unitId` | A-UNT-01 Unit detail (admin actions) |
| `/admin/templates` · `/admin/templates/:id` | A-TPL-01 / A-TPL-02 editor |
| `/admin/templates/:id/preview` | A-TPL-03 |
| `/admin/inspections/schedule` | A-INS-02 (bulk) |
| `/admin/inspections/:id` | A-INS-03 Review submitted |
| `/admin/defects` | A-DEF-01 (filters in query) |
| `/admin/defects/assign` | A-DEF-02 Bulk assign |
| `/admin/defects/:id` | A-DEF-03 |
| `/admin/handover/:unitId` | A-HND-02 Prepare & approve |
| `/admin/sla` | A-SLA-01 |
| `/admin/members` · `/admin/contractors` | A-MEM-01 / A-MEM-02 |
| `/admin/audit` | A-AUD-01 |
| `/admin/settings/project/:id` · `/admin/settings/organization` | A-SET-01 / A-SET-02 |
| `/admin/floor-plans/:projectId` | A-LOC-01 |
| `/admin/units/:unitId/qr` | A-QR-01 |

## 5. Adaptive navigation

| Window class | Field | Admin |
|---|---|---|
| Compact (< 600) | `NavigationBar` (bottom), FAB for scan | `NavigationBar` |
| Medium (600–839) | `NavigationRail` (labels on) | `NavigationRail` |
| Expanded (840–1199) | Rail + list-detail for lists (Units, Tasks, Verify) | Rail + list-detail (Projects, Work, Handover) |
| Large (≥ 1200) | Rail extended (labels beside icons) + list-detail | Same; optional third pane for filters |

In list-detail mode, selecting an item updates the detail pane **without pushing a route**, but the URL-equivalent state (`selectedId`) is kept so rotation/resizing to Compact pushes the detail route instead (no lost selection).

## 6. Back behaviour

- Android back / iOS swipe pops the current route; on a shell root it switches to the first tab, then exits.
- Leaving an editor with unsaved input asks "Discard changes?" — except checklist answers, which are autosaved and never prompt.
- Camera and signature screens return results via `Get.back(result: …)`.

## 7. Deep links & push

| Link | Opens |
|---|---|
| `avenor-field://defects/{id}` · `https://app.avenor.id/l/defects/{id}` (App Links / Universal Links, Field) | Defect detail (role-appropriate) |
| `…/tasks/{defectId}` | Repair task |
| `…/inspections/{id}` | Inspection |
| `…/invite/{token}` | Invitation acceptance |
| `…/reset-password/{token}` | Reset password (link from the reset email) |
| `…/verify/{qrToken}` | Document verification. The document QR encodes `https://app.avenor.id/l/verify/{qrToken}`; without the app, the proxy redirects to the API's public verify response (Q-21) |
| `avenor-admin://handover/{unitId}` etc. | Admin equivalents |

Push payloads carry `{type, resource_type, resource_id, organization_id}` (wire format is `snake_case`; backend `TECHNICAL_SPECIFICATION.md` §8). If `organizationId` ≠ active org, the app asks to switch organization before opening. Unknown or forbidden targets open the Inbox with a message instead of a blank screen.
