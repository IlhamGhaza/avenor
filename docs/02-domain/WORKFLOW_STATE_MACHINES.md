# AVENOR — Workflow State Machines

The **server** owns every state machine. Mobile mirrors the tables below to (a) show only allowed actions and (b) validate optimistically. A transition request always sends `expectedStatus`; the server answers `409 STATUS_CONFLICT` if it no longer matches.

In Dart, each machine is a pure, unit-tested class in `lib/features/<feature>/domain/` (e.g. `DefectStateMachine.allowedActions(defect, actor)`), generated from these tables — keep them in sync.

---

## 1. Inspection

```mermaid
stateDiagram-v2
    [*] --> scheduled: PM schedules
    scheduled --> in_progress: Inspector starts
    scheduled --> cancelled: PM cancels
    in_progress --> submitted: Inspector submits (validation passes)
    in_progress --> cancelled: PM cancels (reason)
    submitted --> approved: PM approves
    submitted --> returned: PM returns (reason)
    returned --> in_progress: Inspector resumes
    approved --> [*]
    cancelled --> [*]
```

| From | Action | To | Actor | Guards | Side effects |
|---|---|---|---|---|---|
| — | `schedule` | scheduled | PM | unit exists; template version published; inspector is project member | notify inspector |
| scheduled | `start` | in_progress | assigned Inspector | — (allowed offline) | `startedAt` = device time, server stores receive time |
| scheduled / in_progress | `cancel` | cancelled | PM | reason required | notify inspector; local draft marked orphaned on device |
| in_progress | `submit` | submitted | assigned Inspector | BR-INS-03/04 | lock responses; notify PM |
| submitted | `approve` | approved | PM | — | summary visible to owner (A-04); audit |
| submitted | `return` | returned | PM | reason required | unlock for inspector; notify |
| returned | `resume` | in_progress | assigned Inspector | — | — |

`approved` is terminal. Follow-ups use a **reinspection** (new inspection with `parentInspectionId`).

---

## 2. Defect & repair (one machine)

Brief lifecycle: *Reported → Assigned → In Progress → Ready for Verification → Verified / Rejected → Closed.*
Added (marked): `voided` (reported in error), `reopened` (A-07).

```mermaid
stateDiagram-v2
    [*] --> reported: Inspector reports
    reported --> assigned: PM assigns
    reported --> voided: Inspector/PM voids
    assigned --> in_progress: Contractor starts
    assigned --> assigned: PM reassigns
    assigned --> voided: Inspector/PM voids
    in_progress --> ready_for_verification: Contractor submits repair
    in_progress --> assigned: PM reassigns
    ready_for_verification --> verified: Inspector verifies
    ready_for_verification --> rejected: Inspector rejects (reason)
    rejected --> in_progress: Contractor resumes
    rejected --> assigned: PM reassigns
    verified --> closed: auto, or PM closes (requirePmClose)
    closed --> reopened: Inspector/PM reopens (reason)
    reopened --> assigned: PM assigns
    voided --> [*]
```

| From | Action | To | Actor | Guards | Side effects |
|---|---|---|---|---|---|
| — | `report` | reported | Inspector | BR-DEF-01/02 (offline OK) | audit; notify PM |
| reported, assigned, in_progress, rejected, reopened | `assign` / `reassign` | assigned | PM | assignee company is project member; deadline set | new `RepairAssignment`; notify contractor |
| assigned | `start_repair` | in_progress | Contractor (assignee) | — (offline OK) | `repairStartedAt` |
| in_progress | `add_progress` | in_progress | Contractor | — | progress note/photos |
| in_progress | `submit_repair` | ready_for_verification | Contractor | ≥ 1 after-photo (BR-DEF-06) (offline OK) | new `RepairSubmission`; notify inspector |
| ready_for_verification | `verify` | verified | Inspector | latest submission reviewed | if `!requirePmClose` → auto `close` |
| ready_for_verification | `reject` | rejected | Inspector | reason ≥ 10 chars | notify contractor; `attempt++` |
| rejected | `resume_repair` | in_progress | Contractor | — | — |
| verified | `close` | closed | System or PM | — | audit; may change handover eligibility |
| closed | `reopen` | reopened | Inspector, PM | reason | notify PM; eligibility recalculated |
| reported, assigned | `void` | voided | Inspector (own report), PM | reason | audit |

**Not states:** `isOverdue` (computed, BR-DEF-13), `escalationLevel` (0–3, set by rules/PM), `priority` (PM sort hint).

**Verify/reject offline?** Allowed offline for the Inspector (queued). If the contractor resubmitted in the meantime, the server answers 409 → conflict shown, inspector re-reviews.

---

## 3. Handover

```mermaid
stateDiagram-v2
    [*] --> preparing: PM opens handover
    preparing --> eligible: server eligibility passes
    eligible --> preparing: eligibility lost (defect reopened, etc.)
    eligible --> inspector_approved: Inspector approves
    inspector_approved --> pm_approved: PM approves
    pm_approved --> owner_review: document draft generated
    owner_review --> accepted: Owner accepts + signs
    owner_review --> owner_rejected: Owner rejects (reason)
    owner_rejected --> preparing: PM resumes
    accepted --> completed: final document version issued
    completed --> [*]
```

| From | Action | To | Actor | Guards |
|---|---|---|---|---|
| — | `open` | preparing | PM | unit has an owner |
| preparing | (server evaluates) | eligible | System | BR-HND-01 |
| eligible | `approve_inspector` | inspector_approved | Inspector | online (A-09); signature |
| inspector_approved | `approve_pm` | pm_approved | PM | online |
| pm_approved | (server generates draft) | owner_review | System | async job done |
| owner_review | `accept` | accepted | Owner | online; signature; blocking defects none |
| owner_review | `reject` | owner_rejected | Owner | reason |
| owner_rejected | `resume` | preparing | PM | — |
| accepted | (server issues final version) | completed | System | async job done |

Any transition invalidates approvals if eligibility is lost before `accepted` (server rule; UI shows "Approvals reset because …").

---

## 4. Sync item (per local record / operation)

States from the brief: **Local Only, Pending Sync, Syncing, Synced, Failed, Conflict Detected.**

```mermaid
stateDiagram-v2
    [*] --> local_only: created/edited on device, not queued (draft autosave)
    local_only --> pending: user action queues operation
    [*] --> pending: action queued directly
    pending --> syncing: engine picks op (lease)
    syncing --> synced: 2xx confirmed
    syncing --> pending: transient error (backoff)
    syncing --> failed: permanent error or max attempts
    syncing --> conflict: 409 / version mismatch
    failed --> pending: user retries
    conflict --> pending: user resolves (keep mine → rebased op)
    conflict --> synced: user resolves (take server)
```

| Error class | Examples | Result |
|---|---|---|
| Transient | no network, timeout, 408, 429, 5xx | back to `pending`, backoff |
| Auth | 401 after refresh failed | pause queue, ask to sign in; ops stay `pending` |
| Permanent | 400, 403, 404, 413, 422 | `failed`, show reason, user decides |
| Conflict | 409 `STATUS_CONFLICT` / `VERSION_CONFLICT` | `conflict`, resolution UI |

Draft autosave (checklist answers while an inspection is `in_progress`) stays `local_only` until the inspector leaves the item or every 30 s, then coalesced into one `pending` upsert per response — see `OFFLINE_SYNC_DESIGN.md` §5.
