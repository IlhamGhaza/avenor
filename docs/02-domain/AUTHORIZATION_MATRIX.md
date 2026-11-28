# AVENOR — Authorization Matrix

**Truth lives on the server.** This matrix is the shared contract: the backend enforces it on every endpoint; the mobile apps use it only to decide what to *show*. The app reads the user's effective permissions from `GET /v1/me` (`permissions: string[]` per project) and never derives them from the flavor.

Legend: ✅ allowed · 🔸 allowed with scope condition (see note) · — not allowed.
Roles: **INS** Inspector · **CON** Contractor · **OWN** Unit Owner · **PM** Project Manager · **OA** Organization Admin (A-02).
App column = where the UI for that action exists (F = Field, A = Admin).

## 1. Flavor ↔ role compatibility

| Role | AVENOR Field | AVENOR Admin |
|---|---|---|
| Inspector | ✅ | — (refused at sign-in) |
| Contractor | ✅ | — |
| Unit Owner | ✅ | — |
| Project Manager | — (A-01; may be revisited, Q-02) | ✅ |
| Organization Admin | — | ✅ |

A user with several roles (e.g. Inspector in project X, PM in project Y) can use both apps; each app shows only the projects where the user holds a role served by that app.

## 2. Permission matrix

Permission keys are the strings the server returns; the app checks keys, never role names.

| Permission key | Action | App | INS | CON | OWN | PM | OA |
|---|---|---|---|---|---|---|---|
| `project.view` | View project | F, A | 🔸¹ | 🔸¹ | 🔸² | 🔸¹ | ✅ |
| `project.manage` | Create/edit project, settings | A | — | — | — | 🔸¹ | ✅ |
| `property.manage` | Buildings, floors, units, rooms | A | — | — | — | 🔸¹ | ✅ |
| `unit.view` | View unit + timeline | F, A | 🔸¹ | 🔸³ | 🔸² | 🔸¹ | ✅ |
| `unit.owner.manage` | Invite/associate owner | A | — | — | — | 🔸¹ | ✅ |
| `member.manage` | Org members & roles | A | — | — | — | — | ✅ |
| `project.member.manage` | Project membership, contractor companies | A | — | — | — | 🔸¹ | ✅ |
| `template.manage` | Create/publish templates | A | — | — | — | 🔸¹ (project) | ✅ (org) |
| `inspection.schedule` | Schedule/cancel inspection | A | — | — | — | 🔸¹ | — |
| `inspection.perform` | Start/answer/submit | F | 🔸⁴ | — | — | — | — |
| `inspection.review` | Approve/return | A | — | — | — | 🔸¹ | — |
| `inspection.view` | View inspection/report | F, A | 🔸¹ | — | 🔸⁵ | 🔸¹ | ✅ |
| `defect.report` | Report defect | F | 🔸⁴ | — | — | — | — |
| `defect.view` | View defects | F, A | 🔸¹ | 🔸³ | 🔸⁶ | 🔸¹ | ✅ |
| `defect.classify` | Change severity/category | F, A | 🔸⁷ | — | — | 🔸¹ | — |
| `defect.owner_visibility` | Show/hide a defect to the Unit Owner (A-21) | F, A | 🔸¹⁰ | — | — | 🔸¹ | — |
| `defect.assign` | Assign/reassign, set deadline | A | — | — | — | 🔸¹ | — |
| `defect.void` | Void defect | F, A | 🔸⁷ | — | — | 🔸¹ | — |
| `defect.reopen` | Reopen closed defect | F, A | 🔸¹ | — | — | 🔸¹ | — |
| `defect.close` | Close verified defect | A | — | — | — | 🔸¹ | — |
| `defect.escalate` | Raise escalation | A | — | — | — | 🔸¹ | — |
| `repair.update` | Start, progress, submit repair | F | — | 🔸³ | — | — | — |
| `repair.verify` | Verify/reject repair | F | 🔸¹ | — | — | — | — |
| `comment.create` | Comment on defect | F, A | 🔸¹ | 🔸³ | 🔸⁸ | 🔸¹ | — |
| `evidence.capture` | Add evidence | F | 🔸⁴ | 🔸³ | — | — | — |
| `evidence.void` | Void own evidence (reason) | F | 🔸⁹ | 🔸⁹ | — | 🔸¹ | — |
| `floorplan.manage` | Upload floor plans | A | — | — | — | 🔸¹ | ✅ |
| `sla.manage` | Project SLA | A | — | — | — | 🔸¹ | ✅ (org default) |
| `handover.prepare` | Open/manage handover, checklist | A | — | — | — | 🔸¹ | — |
| `handover.approve.inspector` | Inspector approval + sign | F | 🔸¹ | — | — | — | — |
| `handover.approve.pm` | PM approval | A | — | — | — | 🔸¹ | — |
| `handover.owner.decide` | Accept/reject + sign | F | — | — | 🔸² | — | — |
| `document.view` | View/download documents | F, A | 🔸¹ | — | 🔸² | 🔸¹ | ✅ |
| `document.generate` | Request report generation | A, F | 🔸¹ | — | — | 🔸¹ | — |
| `analytics.view` | Project dashboards | A | — | — | — | 🔸¹ | ✅ |
| `audit.view` | Audit log | A | — | — | — | 🔸¹ | ✅ |

**Scope notes**
1. Only projects where the user is a member with that role.
2. Only units associated with this owner.
3. Only defects assigned to the user's contractor company (or to the technician, A-11) — and their units' minimal location info.
4. Only inspections assigned to this inspector.
5. Only approved inspections of the owner's units (A-04).
6. Only owner-visible defects of the owner's units (A-12).
7. Inspector: only defects they reported, while status ∈ {reported, assigned}.
8. Owner comments are visible to PM and Inspector; internal comments are never visible to owners (A-12).
9. Only evidence the user captured, with reason; file is retained (BR-DEF-14).
10. Only when the project setting `allowInspectorOwnerVisibility` is on, and only defects the inspector reported (A-21).

## 3. Mobile implementation rules

1. `PermissionService.can(key, projectId)` is the only check used by UI. No `if (role == …)` in widgets or controllers.
2. Hidden ≠ secure. Every action still handles `403 FORBIDDEN` → permission-denied state, roll back optimistic UI, refresh permissions.
3. Permissions are cached with the session and refreshed on app resume, on organization switch and after any 403.
4. Offline: cached permissions decide what to show; the server re-checks when the queued operation syncs (a revoked permission → `failed` with reason).
5. Test: one widget test per role-gated action proving it is hidden for the wrong role, plus one integration test per critical scenario (§11 of the brief: scenarios 6, 9, 10).
