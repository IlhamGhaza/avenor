# AVENOR Mobile — Information Architecture & Screen Inventory

IDs: `F-` = AVENOR Field, `A-` = AVENOR Admin. Auth screens are shared code; they carry both prefixes (`F-AUTH-01` = `A-AUTH-01`). Phase = roadmap phase. Routes: `NAVIGATION_SPECIFICATION.md`.

**Every screen** implements the brief's state set through `KStateView` + component states:
`L` loading · `E` empty · `X` error · `O` offline · `P` permission denied · `D` disabled actions · `S` success.
The "Special states" column lists only what is specific to that screen.

## 1. Information architecture

```mermaid
flowchart LR
  subgraph Field[AVENOR Field]
    direction TB
    FI[Inspector shell] --> FI1[Today] & FI2[Units] & FI3[Verify] & FI4[Inbox] & FI5[More]
    FC[Contractor shell] --> FC1[Tasks] & FC2[Units] & FC3[Inbox] & FC4[More]
    FO[Owner shell] --> FO1[My unit] & FO2[Defects] & FO3[Documents] & FO4[More]
  end
  subgraph Admin[AVENOR Admin]
    direction TB
    AP[PM / Org Admin shell] --> AP1[Overview] & AP2[Projects] & AP3[Work] & AP4[Handover] & AP5[More]
    AP5 --> AM1[Templates] & AM2[SLA] & AM3[Members & contractors] & AM4[Audit] & AM5[Settings]
  end
```

## 2. Shared (both apps)

| ID | Screen | Phase | Content & primary action | Special states |
|---|---|---|---|---|
| F/A-AUTH-01 | Splash | 1 | Mark on Limestone (dark: `#211F1D`); decides route | update required (426) |
| F/A-AUTH-02 | Sign in | 1 | Email, password (paste + password managers allowed), "Sign in", "Forgot password?" | first sign-in offline; locked account |
| F/A-AUTH-03 | Forgot / reset password | 1 | Email → "Send reset link"; reset form | link expired |
| F/A-AUTH-04 | Accept invitation | 1 | Name, set password, accept → shell | expired / already used |
| F/A-AUTH-05 | Choose organization | 1 | List of orgs with role summary | single org → skipped |
| F/A-AUTH-06 | Wrong app | 1 | "This account uses AVENOR Field" + store link + Sign out | — |
| F/A-PRF-01 | Profile & security | 1 | Name, email, password change, sessions (P4), biometric toggle (P2), language, appearance | — |
| F/A-NTF-01 | Inbox | 2 | Notifications grouped Today/Earlier, unread dot + bold title, "Mark all as read" | push permission off → inline prompt |
| F/A-MORE-01 | More | 1 | Profile, Sync Center (Field), Appearance, Language, Help, About (version, env ribbon), Sign out | pending ops on sign out → dialog |

## 3. AVENOR Field

### Inspector

| ID | Screen | Phase | Content & primary action | Special states |
|---|---|---|---|---|
| F-INS-01 | Today | 1 | Header tiles: Today's inspections, To verify, Not synced. List of inspections (KTitleBlock rows) grouped by building/floor; offline-ready icon. FAB: Scan unit (P2) | none today → "No inspections scheduled today. Upcoming: …" |
| F-UNT-01 | Units | 1 | Search + filter (building, floor, status); list-detail on Expanded | — |
| F-UNT-02 | Unit detail | 1 | Title block, rooms, open defects by severity, timeline, documents | unit not in offline scope → "Open online to view" |
| F-INS-02 | Inspection overview | 1 | Template, schedule, ruler, categories with progress, notes, "Start inspection" / "Continue" | returned → reason banner; cancelled → read-only + keep copy |
| F-INS-03 | Checklist | 1 | Category ruler; items with `KAnswerControl`; per-item photo/note; Fail → Report defect; "Next unanswered" | conditional item appears with subtle highlight once |
| F-INS-04 | Item detail sheet | 1 | Help text, reference photo (from template), photos, note | photo required badge |
| F-INS-05 | Review & submit | 1 | Summary: answered/required, defects found by severity, missing items list (links), "Submit inspection" | submitted offline → "Submitted on this phone, waiting to sync" + signature moment |
| F-DEF-01 | Defects (unit / inspection scope) | 1 | Filter chips (severity, status, room), list rows with SeverityBadge, StatusChip, SlaCountdown | — |
| F-DEF-02 | Report defect | 1 | Photos (≥1), title, category, severity (with descriptions), room, description, floor-plan pin (P2). "Save defect" | prefilled from failed item |
| F-DEF-03 | Defect detail | 1 | Title block (code or "New defect"), evidence gallery, details, assignment, SLA ruler, timeline, comments (P2); role actions | conflict → banner with "Review" |
| F-VER-01 | Verify queue | 1 | Defects in `ready_for_verification` for my projects, oldest first | empty → "Nothing to verify" |
| F-VER-02 | Compare & decide | 1 | BeforeAfterCompare, contractor note, attempt no., "Verify repair" / "Reject repair" (reason sheet); auto-advance to next | offline → allowed, queued |
| F-EVD-01 | Camera | 1 | Capture, review strip, ghost overlay (P2), "Use N photos" | storage low → blocked with explanation; permission denied → settings link |
| F-EVD-02 | Evidence viewer / annotate | 1 / 2 | Zoom, metadata ("Captured 10:42 (device time)", "Received 10:51"), GPS (device-reported), annotate tools (P2), void (reason) | voided overlay |
| F-LOC-01 | Floor plan | 2 | Pan/zoom plan, severity pins, tap pin → defect, place pin mode | plan not downloaded |
| F-QR-01 | Scan unit QR | 2 | Camera scanner, torch, manual code entry | unknown code; unit outside my projects |
| F-SYN-01 | Sync Center | 1 / 2 | Summary ruler (synced/pending/failed), lists: Waiting, Failed (reason + Retry), Needs decision; "Sync now"; storage usage | all synced → quiet confirmation |
| F-SYN-02 | Resolve conflict | 2 | Mine vs server per field / transition explanation; actions per OFFLINE_SYNC §7 | — |
| F-HND-01 | Handover (inspector) | 3 | Eligibility, checklist, outstanding defects, "Approve handover" → sign | offline → "Connect to approve" |

### Contractor

| ID | Screen | Phase | Content & primary action | Special states |
|---|---|---|---|---|
| F-REP-01 | Repair tasks | 1 | Sections: Overdue, Due today, Rejected, Upcoming; rows with location, severity, SlaCountdown; filter by project/unit | none → "No repair tasks assigned to you" |
| F-REP-02 | Repair task | 1 | Rejection banner (if any), before evidence, description, location (room + pin), SLA ruler, progress notes, "Start repair" / "Add progress" / "Submit repair" | reassigned away → read-only notice |
| F-REP-03 | Submit repair | 1 | After photos (≥1), note, preview of what the inspector sees, "Submit repair" | offline → queued |

### Unit Owner

| ID | Screen | Phase | Content & primary action | Special states |
|---|---|---|---|---|
| F-OWN-01 | My unit | 1 | Display-size unit code, stage ("Repairs in progress"), one next-step card, readiness ruler (P3) | multiple units → unit switcher |
| F-OWN-02 | Inspection summary | 1 | Approved inspections, result by category in plain language, link to report (P3) | none approved yet → "Your unit is being inspected" |
| F-OWN-03 | Defects | 1 | Owner-visible defects with owner labels, before/after when repaired, comment (P2) | — |
| F-HND-02 | Handover review | 3 | Summary, outstanding items, checklist, "Accept unit" / "Reject with reason" | blocked → reasons listed |
| F-HND-03 | Sign | 3 | Signer name, document version + number, KSignaturePad, "Sign and accept" | offline → disabled + explanation |
| F-DOC-01 | Documents | 3 | Handover and inspection documents with version and date | generating → progress |
| F-DOC-02 | Document viewer | 3 | PDF preview, Download, Share, QR verification info | superseded version banner |

## 4. AVENOR Admin

| ID | Screen | Phase | Content & primary action | Special states |
|---|---|---|---|---|
| A-HOME-01 | Overview | 1 | Project selector; tiles (each → filtered list): inspections completed / scheduled, open defects by severity, overdue, awaiting review, ready for handover; "As of" time; filters (P4) | no projects → "Create your first project" |
| A-PRJ-01 | Projects | 1 | List with progress rulers; "New project" | — |
| A-PRJ-02 | Project form | 1 | Name, code, address, settings (gallery, originals, PM close, blocking severities) | unsaved changes prompt |
| A-PRJ-03 | Project home / property tree | 1 | Buildings → floors → units tree (expand/collapse), unit status chips, add actions | large tree → lazy loading per floor |
| A-PRJ-04 | Bulk create units | 1 | Pattern builder (prefix, floors, numbers), preview table, duplicates flagged, "Create 96 units" | partial failure list |
| A-UNT-01 | Unit (admin) | 1 | Title block, owner(s) + invite, rooms editor, inspections, defects, handover, QR (P2) | — |
| A-TPL-01 | Templates | 1 | Org and project templates, version badges, "New template" | — |
| A-TPL-02 | Template editor | 1 | Categories (reorder), items (type, required, photo-required, options, condition), draft autosave, "Publish version" | publish confirm shows impact (running inspections keep their version) |
| A-TPL-03 | Template preview | 1 | Renders F-INS-03 exactly | — |
| A-WRK-01 | Work | 1 | Segmented: Inspections (scheduled/in progress/submitted) · Defects · Reviews | — |
| A-INS-02 | Schedule inspections | 1 | Pick units (multi-select by floor), template version, inspector, date; "Schedule N inspections" | conflicts (unit already scheduled) listed |
| A-INS-03 | Review inspection | 1 | Responses by category, defects found, photos; "Approve" / "Return with reason" | — |
| A-DEF-01 | Defects | 1 | Filters (all FR-ANL-06 dims), multi-select, bulk actions | — |
| A-DEF-02 | Bulk assign | 1 | Selected defects summary, contractor company (+ technician), deadline (SLA default or date), "Assign N defects" | per-item failures |
| A-DEF-03 | Defect (admin) | 1 | As F-DEF-03 + classify, reassign, close (if required), escalate (P4), void, reopen | — |
| A-HND-01 | Handover board | 3 | Units grouped by handover status; eligibility counts | — |
| A-HND-02 | Prepare & approve handover | 3 | Eligibility with blocking reasons (links), checklist, approvals timeline, "Approve as project manager" | eligibility lost → approvals reset notice |
| A-SLA-01 | SLA settings | 1 | Hours per severity, preview of resulting deadlines, escalation rules (P4) | — |
| A-MEM-01 | Members | 1 | Members with roles, invite, change role, deactivate (Org Admin) / project members (PM) | pending invitations |
| A-MEM-02 | Contractor companies | 1 | Companies, technicians, project links | — |
| A-AUD-01 | Audit log | 4 | Filterable list; entry detail with from → to | — |
| A-SET-01 | Project settings | 1 | Same as A-PRJ-02 settings section | — |
| A-SET-02 | Organization settings | 4 | Name, logo, defaults | Org Admin only |
| A-LOC-01 | Floor plans | 2 | Upload image/PDF page per unit type/floor, calibrate rooms (optional) | upload progress |
| A-QR-01 | Unit QR | 2 | QR code, unit code, share/print sheet (PDF from server) | — |
| A-ANL-01 | Contractor performance | 4 | Avg repair time, rejection rate, SLA compliance per company (table, sortable) | not enough data → explanation |

## 5. Screen spec template (for high-fidelity specs)

When a task builds a screen, write its spec (in the PR description or `docs/04-design/screens/<ID>.md`) with:

1. Purpose (one sentence) and primary action
2. Entry points and exits (routes)
3. Data (repository streams/calls) and permission keys
4. Layout per window class (ASCII wireframe for Compact and Expanded)
5. Components used (from COMPONENT_GUIDELINES)
6. All states (L/E/X/O/P/D/S + special) with copy
7. Copy (en + id keys)
8. Accessibility notes (focus order, semantics)
9. Analytics events (if any)
10. Acceptance criteria → linked user stories
