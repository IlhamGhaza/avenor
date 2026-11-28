# AVENOR Mobile — Product Requirements Document

| | |
|---|---|
| Scope of this PRD | Flutter mobile apps (`field`, `admin`). Backend appears only as the contract mobile depends on. |
| Source | Master Product Definition (`docs/source/MASTER_BRIEF.md`) + owner directives (GetX, admin in mobile via flavor, responsive, mandatory UI skills) |
| Status | Draft v1 — assumptions tracked in `OPEN_QUESTIONS.md` |

## 1. Vision

Give every person in a building handover one precise, trustworthy record of the unit's quality — captured on site even without signal, verified with evidence, and closed with a document anyone can verify.

## 2. Problems (brief §1.2) → what mobile does about each

| # | Problem | Mobile response |
|---|---|---|
| P1 | Manual inspections hard to standardize | Versioned templates; required items; validation before submit |
| P2 | Evidence scattered across apps | Evidence captured in-app, bound to inspection/defect/room |
| P3 | Unclear defect ownership | Every defect has one assignee company + deadline, visible to all parties |
| P4 | Repair progress hard to monitor | Contractor progress updates, SLA countdown, overdue lists in Admin |
| P5 | Inconsistent verification | Verification requires after-evidence review; reject needs a reason |
| P6 | Handover paperwork slow | Eligibility check, approvals and server-generated PDF in-app |
| P7 | Poor connectivity on site | Offline-first Field app with honest sync states |
| P8 | History hard to retrieve | Unit timeline: inspections, defects, repairs, documents |
| P9 | Weak accountability | Audit trail per resource, visible to PM |
| P10 | No consolidated overview | Role-specific dashboards built on real backend aggregates |

## 3. Objectives & success signals

| Objective | Signal (to be baselined in pilot — no invented targets) |
|---|---|
| Faster, standardized inspections | Median inspection duration per unit; % inspections submitted with all required items |
| Clear repair accountability | % defects with assignee within N hours of report; overdue rate |
| Evidence-based closure | % closed defects with before + after evidence = 100% (enforced) |
| Reliable offline work | Sync failure rate; zero duplicate records in sync tests |
| Faster handover | Days from final inspection to signed handover |

## 4. Users

Detailed in `PERSONAS_AND_JOURNEYS.md`. Summary:

| Role | App | Core loop |
|---|---|---|
| Inspector | Field | Today's units → inspect → report defects → verify repairs |
| Contractor / Technician | Field | My repair tasks → update progress → submit evidence → fix rejections |
| Unit Owner | Field | My unit → review report and defects → accept/reject → sign → download documents |
| Project Manager | Admin | Set up project → assign → monitor SLA → review → approve handover |
| Organization Admin (A-02) | Admin | Members and roles → org templates → org SLA defaults |

## 5. Functional requirements

Priority: **P1** = Phase 1 MVP, **P2** = Phase 2, **P3** = Phase 3, **P4** = Phase 4. App: **F** = Field, **A** = Admin.

### 5.1 Authentication & account (FR-AUTH)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-AUTH-01 | Email/password sign-in; access + refresh tokens stored in secure storage | F, A | P1 |
| FR-AUTH-02 | Silent token refresh (single-flight); forced sign-out on refresh failure with clear message | F, A | P1 |
| FR-AUTH-03 | Role/permission and organization-membership retrieval after sign-in (`GET /v1/me`) | F, A | P1 |
| FR-AUTH-04 | Flavor compatibility check: if the account has no role served by this app, show "Use AVENOR Field/Admin" screen and sign out | F, A | P1 |
| FR-AUTH-05 | Organization switcher when the user belongs to more than one organization | F, A | P1 |
| FR-AUTH-06 | Profile view/edit, password change, password recovery (email link) | F, A | P1 |
| FR-AUTH-07 | Active sessions list and sign-out of other devices | F, A | P4 |
| FR-AUTH-08 | Optional biometric unlock of the local app (not a replacement for server auth) | F, A | P2 |
| FR-AUTH-09 | Invitation acceptance flow (owners, contractors, members) via deep link | F, A | P1 |

### 5.2 Project & property (FR-PROP)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-PROP-01 | List projects the user belongs to, with progress summary | F, A | P1 |
| FR-PROP-02 | CRUD project information (name, code, address, handover policy, SLA link) | A | P1 |
| FR-PROP-03 | CRUD buildings, floors, units; bulk-create units by floor pattern (e.g. `A-{floor}{01..12}`) | A | P1 |
| FR-PROP-04 | Unit classification (type, size), status, owner association (invite) | A | P1 |
| FR-PROP-05 | Rooms per unit type (template rooms copied to units) | A | P1 |
| FR-PROP-06 | Unit detail with timeline (inspections, defects, repairs, handover, documents) | F, A | P1 |
| FR-PROP-07 | QR code per unit: generate/share in Admin; scan to open unit in Field | F, A | P2 |
| FR-PROP-08 | Project membership management (add PMs, inspectors, contractor companies) | A | P1 |

### 5.3 Inspection templates & checklists (FR-TPL)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-TPL-01 | Create/edit templates with categories and items (types: pass/fail/N/A, number+unit, text, choice, photo-required) | A | P1 |
| FR-TPL-02 | Required vs optional items; conditional items (show when another item = value) | A | P1 |
| FR-TPL-03 | Versioning: publishing creates an immutable version; inspections pin a version | A | P1 |
| FR-TPL-04 | Org-level templates (Org Admin) and project-level copies (PM) | A | P1/P4 |
| FR-TPL-05 | Default categories from brief §4.3 (Structural … General workmanship) as a starter template | A | P1 |
| FR-TPL-06 | Template preview exactly as the inspector will see it | A | P1 |

### 5.4 Inspection execution (FR-INS)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-INS-01 | PM schedules an inspection: unit, template version, inspector, date, type (initial/reinspection/pre-handover) | A | P1 |
| FR-INS-02 | Inspector sees "Today" and upcoming assigned inspections, works offline | F | P1 |
| FR-INS-03 | Start inspection (records start time), resume draft at any time, progress per category | F | P1 |
| FR-INS-04 | Answer items fast: one-tap pass/fail/N/A, failing an item offers "Report defect" prefilled with room/category | F | P1 |
| FR-INS-05 | Inspection notes and attachments | F | P1 |
| FR-INS-06 | Validation before submit: required items answered, photo-required items have photos, conditional rules respected | F | P1 |
| FR-INS-07 | Submit (queued offline; shown as "Submitted, waiting to sync" until server confirms) | F | P1 |
| FR-INS-08 | PM review: approve or return with reason (A-04) | A | P1 |
| FR-INS-09 | Reinspection linked to parent, pre-filled with open defects to re-check | F, A | P2 |
| FR-INS-10 | Inspection history per unit and per inspector | F, A | P1 |

### 5.5 Defects (FR-DEF)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-DEF-01 | Report defect: title, description, category, severity, room, optional floor-plan pin, ≥1 photo | F | P1 |
| FR-DEF-02 | Multiple photos, annotation overlay, before-evidence tag | F | P1/P2 |
| FR-DEF-03 | Defect list with filters (severity, status, room, assignee, overdue) and search | F, A | P1 |
| FR-DEF-04 | Defect detail: status timeline, evidence gallery, comments, assignment, SLA countdown | F, A | P1 |
| FR-DEF-05 | Assign / reassign to contractor company (+ technician), set deadline (default from SLA) | A | P1 |
| FR-DEF-06 | Defect comments with @mentions (project members only) | F, A | P2 |
| FR-DEF-07 | Priority and escalation level visible; escalation raised by rules or PM | A | P4 |
| FR-DEF-08 | Void a defect reported in error (reason required; audited) | F, A | P1 |
| FR-DEF-09 | Reopen closed defect with reason (A-07) | F, A | P1 |

### 5.6 Repair workflow (FR-REP)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-REP-01 | Contractor "My repair tasks" sorted by deadline, filterable by project/unit/status | F | P1 |
| FR-REP-02 | Start repair (→ in progress), progress notes with optional photos | F | P1 |
| FR-REP-03 | Submit repair: after-photos required (≥1), note; → ready for verification | F | P1 |
| FR-REP-04 | Inspector verification queue; side-by-side before/after comparison | F | P1 |
| FR-REP-05 | Verify or reject (reason required, optional photos) | F | P1 |
| FR-REP-06 | Contractor sees rejection reason and resubmits | F | P1 |
| FR-REP-07 | Assignment and repair history on the defect timeline | F, A | P1 |

### 5.7 Evidence (FR-EVD)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-EVD-01 | In-app camera capture (default) and gallery pick when the project allows it | F | P1 |
| FR-EVD-02 | Capture metadata: device time, server receive time, GPS (if permitted), accuracy, device model, SHA-256 | F | P1/P2 |
| FR-EVD-03 | Compression before upload (A-15); original preserved until confirmed | F | P2 |
| FR-EVD-04 | Per-file upload progress, automatic retry, persistent upload queue | F | P2 |
| FR-EVD-05 | Evidence kinds: inspection, before, progress, after, verification | F | P1 |
| FR-EVD-06 | UI labels client time/GPS as "reported by device", never as verified (brief §4.6) | F, A | P1 |
| FR-EVD-07 | Annotation editor: arrow, circle, rectangle, freehand, text; undo/redo | F | P2 |

### 5.8 Floor plans & location (FR-LOC)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-LOC-01 | Upload floor plan image/PDF page per unit type or floor | A | P2 |
| FR-LOC-02 | Pan/zoom viewer, defect pins colored + shaped by severity | F, A | P2 |
| FR-LOC-03 | Drop a pin when reporting a defect (normalized x,y) | F | P2 |
| FR-LOC-04 | Room list as the primary location method; pins are additive (GPS cannot locate rooms) | F | P1 |

### 5.9 Offline & sync (FR-SYNC) — see `OFFLINE_SYNC_DESIGN.md`

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-SYNC-01 | Local DB for drafts, checklists, defects, evidence files, outbox | F | P1 |
| FR-SYNC-02 | Per-record sync badge + global sync indicator | F | P1 |
| FR-SYNC-03 | Auto sync on reconnect and app resume; manual "Sync now" | F | P1 |
| FR-SYNC-04 | Background sync (WorkManager / BGTaskScheduler, best effort) | F | P2 |
| FR-SYNC-05 | Exponential backoff with jitter; error classification | F | P1/P2 |
| FR-SYNC-06 | Sync Center: pending, failed, conflicts; retry; resolve | F | P2 |
| FR-SYNC-07 | "Prepare for offline": download assigned projects, templates, floor plans | F | P2 |
| FR-SYNC-08 | Never report success before server confirmation | F | P1 |

### 5.10 Handover (FR-HND)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-HND-01 | Handover preparation screen per unit with eligibility result and blocking reasons | A | P3 |
| FR-HND-02 | Handover checklist (keys, meters, manuals…) configurable per project | A, F | P3 |
| FR-HND-03 | Inspector approval, PM approval (A-08) | F, A | P3 |
| FR-HND-04 | Owner review: summary, outstanding defects, accept or reject with reason | F | P3 |
| FR-HND-05 | Signature capture (owner, inspector) — online-only (A-09) | F | P3 |
| FR-HND-06 | Server-generated PDF, preview, download, share; document number and version | F, A | P3 |
| FR-HND-07 | QR verification: scanning opens a verification result from the server | F, A | P3 |

### 5.11 Notifications & communication (FR-NTF)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-NTF-01 | Push (FCM) for assignment, deadline reminder, overdue, verification result, handover, schedule | F, A | P2 |
| FR-NTF-02 | In-app notification center with read/unread, history, deep link to resource | F, A | P2 |
| FR-NTF-03 | Activity timeline per defect/inspection/unit | F, A | P1 |

### 5.12 Dashboards & analytics (FR-ANL)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-ANL-01 | Inspector home: today's inspections, verification queue, unsynced items | F | P1 |
| FR-ANL-02 | Contractor home: due today, overdue, rejected | F | P1 |
| FR-ANL-03 | Owner home: unit status, open defects, next step | F | P1 |
| FR-ANL-04 | PM overview: inspection completion, open defects by severity, overdue, handover readiness — each tile links to a filtered list | A | P1 |
| FR-ANL-05 | Contractor performance, average repair time, rejection rate, SLA compliance | A | P4 |
| FR-ANL-06 | Filters: project, building, floor, unit, contractor, severity, status, date range | A | P1/P4 |
| FR-ANL-07 | All numbers from backend aggregates; show "as of" timestamp; no client-invented metrics | A | P1 |

### 5.13 Audit (FR-AUD)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-AUD-01 | Audit log viewer per project with filters (actor, action, resource, date) | A | P4 |
| FR-AUD-02 | Resource-level history (who changed status/severity/assignee) on detail screens | F, A | P1 |

### 5.14 SLA (FR-SLA)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-SLA-01 | Configure SLA per severity per project (org defaults by Org Admin) | A | P1 |
| FR-SLA-02 | Countdown and overdue flag on defect cards (computed from server deadline + server time offset) | F, A | P1 |
| FR-SLA-03 | Escalation rules (after X hours overdue → notify PM / level up) | A | P4 |

### 5.15 Documents (FR-DOC)

| ID | Requirement | App | Pri |
|---|---|---|---|
| FR-DOC-01 | Request generation of inspection/defect/repair/handover reports (server-side, async job) | A, F | P3 |
| FR-DOC-02 | Document list per unit/project with versions and metadata | F, A | P3 |
| FR-DOC-03 | In-app PDF preview, download, share via OS sheet; access-controlled short-lived URLs | F, A | P3 |

### 5.16 Admin-only modules (AVENOR Admin)

| ID | Requirement | Pri |
|---|---|---|
| FR-ADM-01 | Members: invite, change role, deactivate (Org Admin; PM for project membership) | P1 |
| FR-ADM-02 | Contractor companies: create, add to project, manage technicians | P1 |
| FR-ADM-03 | Organization settings: name, logo, default SLA, default handover policy | P4 |
| FR-ADM-04 | Project settings: gallery-upload allowed, preserve originals, blocking severities, require PM close, inspectors may set owner visibility (A-21) | P1 |

## 6. Non-functional requirements (mobile)

Targets marked *(proposed)* must be confirmed in the pilot — the brief forbids arbitrary benchmarks, so these are starting hypotheses, not promises.

| ID | Requirement |
|---|---|
| NFR-01 Responsiveness | Every screen adapts to Compact/Medium/Expanded/Large (ADR-012); no horizontal scroll; tested at 360×640, 390×844, 768×1024, 1280×800 and landscape |
| NFR-02 Accessibility | WCAG 2.2 AA: text ≥ 4.5:1, UI/large text ≥ 3:1, touch targets ≥ 48×48 dp, TalkBack/VoiceOver labels, text scale to 200% without clipping, status never by color alone |
| NFR-03 Offline integrity | No data loss across app kill, reboot, OS update; zero duplicates under retry (verified by sync tests) |
| NFR-04 Performance *(proposed)* | Cold start < 2.5 s on a mid-range Android; checklist answer → UI feedback < 100 ms; lists of 1,000 defects scroll at 60 fps (lazy lists, pagination) |
| NFR-05 Storage *(proposed)* | Warn when free storage < 1 GB; evidence cache cleanup after server confirmation + 14 days |
| NFR-06 Security | Tokens in secure storage; encrypted local DB; no secrets in repo; TLS only; screenshots allowed (evidence workflows) but sensitive screens can opt in to `FLAG_SECURE` |
| NFR-07 Observability | Crash reporting (Firebase Crashlytics or Sentry) with PII redaction; structured logs with request IDs |
| NFR-08 Maintainability | Feature-first structure; `flutter analyze` clean; ≥ 80% line coverage on controllers, repositories and sync engine *(proposed)* |
| NFR-09 Localization | All strings in ARB files (`id`, `en`); dates/numbers via `intl`; no concatenated sentences |
| NFR-10 Platform | Android 8.0+ (API 26) and iOS 15+ *(proposed, Q-12)*; phones and tablets |

## 7. Scope & non-goals

**In scope (mobile):** everything in §5, both flavors, light and dark themes, phones and tablets.

**Non-goals (from brief §13 + owner):**
1. No web admin dashboard or web frontend of any kind.
2. Flavors never replace backend RBAC.
3. No microservices; backend is a modular monolith (backend's concern).
4. No certified e-signature claims without a certified provider integration (Q-18).
5. Client time and GPS are never presented as verified proof.
6. No mock data in `staging`/`prod` builds (ADR-009).
7. No global chat; communication is contextual (defect/inspection comments).
8. No features without clear business value; no decorative charts.
9. Master-scope features are phased, never silently dropped — anything deferred is listed in `DEVELOPMENT_ROADMAP.md`.

## 8. MVP boundary (Phase 1 "walking skeleton")

A Project Manager sets up a project with units and a template, schedules an inspection; an Inspector completes it **offline**, reports defects with photos, submits; the PM reviews and assigns a contractor; the Contractor repairs and submits after-photos; the Inspector verifies or rejects; the defect closes; the Unit Owner sees the approved summary and defect status. Both apps, both themes, responsive, against the real backend for "Integrated" status.

Out of MVP: background sync, conflict UI (conflicts surface as "Needs attention" with server-wins refresh), annotations, floor plans, QR, push, handover, documents, advanced analytics, audit viewer.

## 9. Future enhancements (post Phase 5, not committed)

Owner flavor (Q-02), certified e-signature provider (Q-18), BIM/IFC floor plans, offline handover, voice notes, AI-assisted defect categorization from photos (requires validation study), warranty-period defect requests from owners (Q-06).
