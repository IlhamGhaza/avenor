# AVENOR — Business Rules

**Source column:** `Brief` = stated in the master brief (binding). `A-xx` = working assumption (see `OPEN_QUESTIONS.md`), build it configurable or easy to change.
**Enforced by:** `Server` = backend is the authority (mobile mirrors it for UX). `Client` = also checked on device for fast feedback. Server enforcement is always required; client checks never replace it.

## 1. Tenancy & access

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-TEN-01 | Every record belongs to exactly one organization; no query or response may cross organizations. | Brief §4.15 | Server |
| BR-TEN-02 | A user sees a project only if they are a member of it (or Org Admin of its organization). | Brief §3.5, A-02 | Server |
| BR-TEN-03 | A Unit Owner sees only units they are associated with. | Brief §3.5 | Server |
| BR-TEN-04 | A Contractor sees only defects assigned to their company (and technicians only those assigned to them, if technician-level assignment is used). | A-11 | Server |
| BR-TEN-05 | The client sends the active organization on every request; the server validates membership — the header is context, not authority. | ADR-008 | Server |

## 2. Inspections

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-INS-01 | An inspection pins one published template version; later template edits never change it. | Brief §4.3 | Server + Client |
| BR-INS-02 | Only the assigned inspector can start, edit and submit an inspection. | Brief §3.1 | Server + Client |
| BR-INS-03 | Submission requires all visible required items answered and all photo-required items to have ≥ 1 photo. | Brief §4.3 | Server + Client |
| BR-INS-04 | Hidden conditional items are not required and their answers are not submitted. | Derived | Server + Client |
| BR-INS-05 | A submitted inspection is read-only for the inspector unless returned by the PM. | A-04 | Server + Client |
| BR-INS-06 | Owners see inspection summaries only after approval. | A-04 | Server |
| BR-INS-07 | A reinspection references its parent and lists the parent's open defects for re-check. | Brief §4.3 | Server |
| BR-INS-08 | An inspection cannot be cancelled once submitted; it can be superseded by a reinspection. | Derived | Server |

## 3. Defects & repairs

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-DEF-01 | A defect requires: title, category, severity, room, ≥ 1 photo. The photo is uploaded after the defect record (outbox order), so the app checks it when reporting and the server enforces it at `assign` (≥ 1 active `before` evidence). | Brief §4.4 | Client (report) + Server (assign) |
| BR-DEF-02 | A defect is always linked to an inspection. | A-17 | Server |
| BR-DEF-03 | Severity ∈ {Critical, Major, Minor, Cosmetic}. Inspector sets it; PM can change it; Contractor cannot; every change is audited. | Brief §4.4, A-10 | Server |
| BR-DEF-04 | Status changes only through the transitions in `WORKFLOW_STATE_MACHINES.md`; any other change is rejected (HTTP 409/422). | Brief §4.5 | Server (+ Client hides) |
| BR-DEF-05 | Every transition request carries the expected current status; a mismatch is a conflict (409). | ADR-007 | Server |
| BR-DEF-06 | Submitting a repair requires ≥ 1 after-photo. | Brief §4.5 | Server + Client |
| BR-DEF-07 | A defect is never closed by a contractor submission; verification by an Inspector is required. | Brief §4.5 | Server |
| BR-DEF-08 | Rejecting a repair requires a reason (≥ 10 characters). | Brief §4.5 | Server + Client |
| BR-DEF-09 | A rejected repair returns to `in_progress` for the same assignee. | A-06 | Server |
| BR-DEF-10 | Verified defects close automatically unless `project.requirePmClose`. | A-05 | Server |
| BR-DEF-11 | Reopening a closed defect requires a reason; actor: Inspector or PM. | A-07 | Server |
| BR-DEF-12 | Voiding is allowed only from `reported` or `assigned`, with a reason. | Derived | Server |
| BR-DEF-13 | Overdue = `now(server) > deadline` and status ∉ {verified, closed, voided}. Computed, not stored as a status. | Brief §4.13 | Server (client displays) |
| BR-DEF-14 | Evidence is append-only. Removing evidence marks it `voided` with reason; the file remains for audit. | Brief §4.6, §4.12 | Server |

## 4. SLA

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-SLA-01 | SLA hours are configured per project per severity; org defaults are copied into new projects. No global hardcoded values. | Brief §4.13 | Server |
| BR-SLA-02 | Deadline = assignment time + SLA hours for severity, unless the PM sets an explicit deadline. | A-19 | Server |
| BR-SLA-03 | Changing severity after assignment does not move the deadline automatically; the PM is prompted to adjust. | Derived (assumption) | Server + Client prompt |
| BR-SLA-04 | Client countdowns use server time offset (`serverNow − deviceNow` measured from response `Date` header). | Derived | Client |

## 5. Evidence

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-EVD-01 | Client-provided capture time and GPS are stored as "device-reported"; the server stores its own receive time. Neither is labelled "verified". | Brief §4.6, §13 | Server + Client copy |
| BR-EVD-02 | Gallery import is allowed only if `project.allowGalleryEvidence`. Imported items are flagged `source = gallery`. | Brief §4.6 | Server + Client |
| BR-EVD-03 | Originals are never modified; annotations are stored separately. | Brief §4.6, ADR-015 | Client + Server |
| BR-EVD-04 | Server accepts `image/jpeg` and `image/png` only (checked by magic bytes); HEIC is converted to JPEG on the device. Max 15 MB per file (server config). | Brief §6 | Server + Client |
| BR-EVD-05 | Each file carries a SHA-256 hash computed on device and re-computed on server; mismatch rejects the upload. | Derived | Server |

## 6. Handover

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-HND-01 | A unit is eligible for handover when: latest relevant inspection is approved, no defect in a blocking severity is open, handover checklist complete. | Brief §4.9, A-16 | Server |
| BR-HND-02 | Blocking severities are configurable per project (default: Critical). | Brief §4.9 | Server |
| BR-HND-03 | Approval order: Inspector → PM → Owner. | A-08 | Server |
| BR-HND-04 | Approvals and signatures require online confirmation. | A-09 | Client + Server |
| BR-HND-05 | Owner rejection requires a reason and returns the handover to `preparing`. | Derived | Server |
| BR-HND-06 | A signature binds signer identity, server timestamp and the hash of the document version shown. A new document version requires re-signing. | A-20 | Server |
| BR-HND-07 | Documents have unique numbers and immutable versions; QR verification returns the version's status (current/superseded). | Brief §4.9 | Server |

## 7. Sync

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-SYN-01 | The UI never shows "synced" before a 2xx server confirmation for that operation. | Brief §4.8 | Client |
| BR-SYN-02 | Each sync operation has a unique Idempotency-Key; the server returns the original result for a replayed key. | Brief §4.8 | Server + Client |
| BR-SYN-03 | Status transitions are never auto-merged; server state wins and the user is informed. | ADR-007 | Client + Server |
| BR-SYN-04 | Local data with pending operations is never deleted without explicit user confirmation. | ADR-016 | Client |

## 8. Audit

| ID | Rule | Source | Enforced by |
|---|---|---|---|
| BR-AUD-01 | Audit records capture actor, action, resource type and ID, previous/new state, server timestamp, metadata (incl. client app + version + operation ID). | Brief §4.12 | Server |
| BR-AUD-02 | Audit records are append-only; no API updates or deletes them. | Brief §4.12 | Server |
