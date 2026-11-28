# AVENOR Mobile — Assumptions & Open Questions

The master brief says: *"Do not invent business rules as established facts. Mark assumptions and request clarification when a decision materially affects architecture."*

Every assumption below is the **working default** the mobile team builds against. Each one has an ID that is referenced from the other documents (e.g. `BR-DEF-07 (A-06)`). When the owner answers a question, update the row, then update every document that references the ID.

## 1. Assumptions (working defaults)

| ID | Assumption | Affects | Linked question |
|---|---|---|---|
| A-01 | App flavors: `field` serves Inspector, Contractor, Unit Owner; `admin` serves Project Manager and Organization Admin. | Flavors, navigation | Q-02 |
| A-02 | An **Organization Admin** role exists (not in the brief) for members, roles, org-level templates and SLA defaults. A Project Manager administers only their projects. | RBAC, admin app | Q-03 |
| A-03 | Offline-creatable records use client-generated UUIDv7 IDs that the backend accepts as primary keys. | Sync, DB, API | Q-01 |
| A-04 | A submitted inspection is reviewed by a Project Manager (`approved` or `returned`) before reports become visible to the Unit Owner. | Inspection state machine | Q-04 |
| A-05 | A verified defect is closed automatically unless the project setting `requirePmClose = true`. | Defect state machine | Q-05 |
| A-06 | A rejected repair returns to `in_progress` for the same contractor. The PM can reassign at any time before `closed`. | Defect state machine | — |
| A-07 | Only Inspector or PM can reopen a `closed` defect; reopening requires a reason and goes to `reopened` → `assigned`. | Defect state machine | Q-06 |
| A-08 | Handover approval order: eligibility check → Inspector approval + signature → PM approval → Unit Owner accept/reject + signature → document issued. | Handover state machine | Q-07 |
| A-09 | Handover approval and signature capture require connectivity (ADR-013). | Offline scope | Q-08 |
| A-10 | Severity and category are set by the Inspector; the PM may change them; Contractors cannot. Every change is audited. | Authorization | — |
| A-11 | Contractors are users belonging to a contractor company that is a member of the project. Defects are assigned to a **company**, and optionally to a technician inside it. | Domain, RBAC | Q-10 |
| A-12 | A Unit Owner sees only their unit(s), approved inspection summaries, defects marked owner-visible (default: all defects in their unit, internal comments hidden), and handover documents. | RBAC, owner UI | Q-11 |
| A-13 | Offline-capable roles: Inspector and Contractor. Unit Owner and the whole admin app are online-first with a read cache. | Sync scope | Q-12 |
| A-14 | UI languages: Indonesian (`id`) and English (`en`); English is the source language for keys. | i18n | Q-13 |
| A-15 | Evidence upload sends a compressed copy (longest edge 2560 px, JPEG q≈85). The original is kept on device until the server confirms; it is uploaded too when project policy `preserveOriginalEvidence = true`. | Evidence, storage | Q-15 |
| A-16 | Unresolved **critical** defects block final handover acceptance by default; projects can change the blocking severity set. | Handover rules | — |
| A-17 | Defects are always reported inside an inspection (including reinspections). There is no free-floating defect creation. | Domain | Q-16 |
| A-18 | Unit Owner accounts are invited by a PM (no self-signup). | Auth flow | — |
| A-19 | SLA deadlines are calculated server-side from the project's `SLAConfiguration` per severity, in calendar hours (not business hours). | SLA UI | Q-17 |
| A-20 | Signature capture is a **drawn signature image + signer identity + server timestamp + document hash**. It is labelled "Signature" in the UI, never "certified electronic signature". | Handover, legal copy | Q-18 |
| A-21 | Defects are owner-visible by default (`owner_visible = true`, A-12). The PM can hide/show a defect from AVENOR Admin (`defect.owner_visibility`). The PM (or Org Admin) can let inspectors do it too with the project setting `allowInspectorOwnerVisibility` (default off); inspectors then act only on defects they reported. Every change is audited. | RBAC, owner UI | Q-22 |

## 2. Open questions for the product owner

| ID | Question | Why it matters | Default if unanswered |
|---|---|---|---|
| Q-01 | Will the backend accept client-generated UUIDv7 primary keys? | Without it, sync needs ID remapping across dependent records. | **Answered (owner, 2026-11-26): yes** — backend `DATABASE_SCHEMA.md` §1; mobile ADR-006 Accepted |
| Q-02 | Should Unit Owners get a third app (`owner` flavor) for store presence and branding? | Separate listing, smaller app for buyers. | Stay inside `field` |
| Q-03 | Is there an Organization Admin role, or does the PM manage org membership? | Admin app scope, authorization matrix. | A-02 |
| Q-04 | Does a PM review submitted inspections before the owner sees them? | Inspection lifecycle and owner visibility. | A-04 |
| Q-05 | Who closes a verified defect: automatic, PM, or Inspector? | Defect lifecycle. | A-05 |
| Q-06 | Can a Unit Owner request a reopen (after handover, e.g. warranty)? | Post-handover workflow. | Owner can comment only |
| Q-07 | What is the exact handover approval order, and can the PM approve with outstanding non-critical defects? | Handover state machine. | A-08, A-16 |
| Q-08 | Is offline signature capture ever required (e.g. sites with no signal)? | Would need signed offline payloads and conflict rules. | Online-only |
| Q-09 | Are devices shared between users (company tablets)? | Local DB scoping, logout behaviour, MDM. | Per-user encrypted DB |
| Q-10 | Are defects assigned to contractor companies, individual technicians, or both? | Assignment UI, contractor visibility. | A-11 |
| Q-11 | Which defects and comments may the Unit Owner see? | Privacy and owner UI. | A-12 |
| Q-12 | How long must inspectors work offline (hours, days)? How many photos per inspection? | Storage budget, token lifetime, pre-download size. | 3 days, ≤ 500 photos |
| Q-13 | Which UI languages at launch? | i18n setup, copy review. | `id` + `en` |
| Q-14 | Can the AVENOR design system use the added role variants in `DESIGN_SYSTEM.md` §2/§4 (`controlBorder #8F8274` for input outlines instead of Stone Taupe, `accentText #9B5638`, darker success/warning text, pressed states)? | Accessibility compliance (WCAG 2.2 AA); brand revision §6 asks to check every pairing. | ADR-010 |
| Q-15 | Must original, uncompressed photos be retained on the server? | Storage cost, upload time. | A-15 |
| Q-16 | Can defects be reported outside an inspection (e.g. by a PM during a walk-through)? | Domain model. | A-17 |
| Q-17 | SLA in calendar hours or business hours (with holidays)? | SLA countdown accuracy. | A-19 |
| Q-18 | Is a certified electronic signature (e.g. via a certified Indonesian e-signature provider) required for handover documents? | Integration, legal wording. | A-20 |
| Q-19 | Backend stack: Laravel or Go? | Not blocking mobile; affects API conventions details. | **Answered (owner, 2026-11-26): Go + Echo** — backend ADR-B01, mobile ADR-018 |
| Q-20 | Application IDs / bundle IDs and store accounts? | Flavor configuration. | `id.avenor.field`, `id.avenor.admin` (placeholders) |
| Q-21 | Where does a handover-document QR resolve for people without the app — a minimal public verification response from the API, or app-only verification? | "No web" constraint vs. verifiability by banks/notaries. | **Answered (owner, 2026-11-26):** the QR encodes `https://app.avenor.id/l/verify/{qrToken}`; with the app installed it opens in-app, otherwise the proxy redirects to the API's public `GET /v1/documents/verify/{qrToken}` (JSON, or a minimal read-only HTML page for `Accept: text/html`). No login, no admin functions |
| Q-22 | Who may hide a defect from the Unit Owner (`owner_visible = false`), and when? | Owner privacy vs. transparency; audit. | **Answered (owner, 2026-11-26):** PM by default; inspectors only when the project setting `allowInspectorOwnerVisibility` is on (A-21) |
