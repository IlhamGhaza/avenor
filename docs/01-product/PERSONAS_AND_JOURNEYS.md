# AVENOR — Personas & User Journeys

Personas are working models, not research results. Validate them in the pilot (`design:user-research` can plan that) and update this file.

---

## 1. Personas

### 1.1 Rina — Inspector (AVENOR Field)
- **Context:** QA/QC staff of the developer or a third-party inspection firm. Inspects 6–15 units a day across floors with weak signal in stairwells and basements. One hand holds the phone, the other a torch, spirit level or moisture meter.
- **Goals:** Finish each unit fast without missing required items; photograph defects clearly; never lose work.
- **Frustrations today:** Paper forms re-typed in the evening; photos mixed up between units; arguing with contractors about "it was already fixed".
- **Design implications:** One-handed answer controls in the bottom half; big pass/fail targets; camera reachable in one tap from any item; autosave every change; obvious "saved on this phone / synced" state; works in direct sunlight (high contrast, light theme default outdoors).

### 1.2 Bayu — Contractor technician / site supervisor (AVENOR Field)
- **Context:** Works for a contractor company assigned to several projects. Receives repair lists, coordinates workers, submits proof. Often uses a mid-range Android with limited storage.
- **Goals:** Know exactly what to fix, where, by when; get it verified the first time.
- **Frustrations:** Vague defect descriptions; rejections without reasons; deadlines he did not know about.
- **Design implications:** Task list sorted by deadline with clear location (two-line title block: "Unit 1203" over "Tower A, Floor 12, Bathroom 1"); before photo visible while taking the after photo (same framing); rejection reason shown at the top of the task.

### 1.3 Pak Hendra — Unit Owner / buyer (AVENOR Field)
- **Context:** Bought an apartment; occasional user; not technical; may be anxious about defects before signing.
- **Goals:** Understand the state of the unit; see that defects are really fixed; sign with confidence; keep documents.
- **Frustrations:** Being asked to sign without seeing the defect list; jargon.
- **Design implications:** Plain language; one clear next step on home ("Review your unit report"); before/after photos side by side; nothing technical (no sync jargon — owner flows are online-first).

### 1.4 Sari — Project Manager (AVENOR Admin)
- **Context:** Runs handover for one or more towers. Works from a site office on a tablet and walks the site with a phone.
- **Goals:** Know what is late and who is responsible; keep handover dates; prove quality to management.
- **Frustrations:** Chasing status in chat groups; reports that are stale the moment they are printed.
- **Design implications:** Overview tiles that open filtered lists; bulk assignment; tablet list-detail layout; SLA and overdue prominent; approvals in one place.

### 1.5 Dimas — Organization Admin (AVENOR Admin, A-02)
- **Context:** Sets up AVENOR for the company: members, contractor companies, org templates, defaults.
- **Goals:** Consistent setup across projects; control who has access.
- **Design implications:** Simple member management; clear role descriptions; safe defaults; destructive actions confirmed.

---

## 2. Journeys

Format per stage: **Doing → Screen → Feeling / risk → Design response**.

### J1 — Inspector: inspect a unit offline

| Stage | Doing | Screen | Risk | Design response |
|---|---|---|---|---|
| Prepare | Opens app at site office on Wi-Fi | F-INS-01 Today | Data not downloaded | "Ready offline" check per inspection; "Prepare for offline" (P2) |
| Arrive | Scans unit QR or picks from list | F-UNT-02 / F-QR-01 | Wrong unit | Unit header shows tower · floor · unit in large type; confirmation if QR ≠ scheduled unit |
| Inspect | Walks rooms, answers items | F-INS-03 Checklist | Missing items, slow taps | Category progress ruler; required badge; next-unanswered jump |
| Report | Fails item → reports defect with photos | F-DEF-02 Report defect | Blurry photo, wrong room | Prefill room/category from item; retake; room picker |
| Submit | Reviews summary, submits | F-INS-05 Review & submit | Thinks it's synced while offline | "Submitted on this phone, waiting to sync" until server confirms |
| Sync | Back on signal | Global sync bar | Failure unnoticed | Failed items badge on More tab + notification |

### J2 — Contractor: repair and get verified

| Stage | Doing | Screen | Design response |
|---|---|---|---|
| Notified | Gets assignment push | Notification → F-REP-02 | Deep link to the task |
| Plan | Reviews today's tasks | F-REP-01 | Sorted by deadline; overdue first; grouped by unit |
| Repair | Starts, adds progress | F-REP-02 | "Start repair" single tap; progress note optional |
| Prove | Takes after photos matching before | F-EVD-01 with ghost overlay of before photo (P2) | Same framing → faster verification |
| Submit | Submits for verification | F-REP-03 | Shows what the inspector will see |
| Rejected | Reads reason, fixes, resubmits | F-REP-02 | Reason pinned at top; resubmission count visible |

### J3 — Inspector: verify repairs

Verification queue (F-VER-01) → defect compare view (F-VER-02, before/after side by side on tablet, swipe on phone) → Verify or Reject with reason → next item auto-opens.

### J4 — Project Manager: set up and steer a project

Create project (A-PRJ-02) → add buildings/floors/units with bulk pattern (A-PRJ-04) → choose/publish template (A-TPL-02) → set SLA (A-SLA-01) → add members and contractor companies (A-MEM-01) → schedule inspections in bulk (A-INS-02) → review submitted inspections (A-INS-03) → assign defects in bulk (A-DEF-02) → monitor overview and overdue (A-HOME-01) → prepare and approve handovers (A-HND-01).

### J5 — Unit Owner: accept the unit

Invitation link → set password (F-AUTH-04) → My unit (F-OWN-01) → inspection summary (F-OWN-02) → defects with before/after (F-OWN-03) → handover review (F-HND-02) → accept or reject with reason → sign (F-HND-03, online) → handover document (F-DOC-02) with QR.

### J6 — Anyone: verify a handover document

Scan QR on paper PDF → app (or system browser if app not installed — the server's verification page is a **public verification endpoint**, not an admin dashboard; confirm with owner, Q-21) → shows document number, unit, version, issue date, and whether it is the latest version.
