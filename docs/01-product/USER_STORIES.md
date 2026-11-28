# AVENOR Mobile — User Stories & Acceptance Criteria

Format: `US-<area>-<nn>` · role · story · linked FR · acceptance criteria (Given / When / Then).
Every story also inherits the **global acceptance criteria** in §0.

## 0. Global acceptance criteria (apply to every story)

- G1. The screen has designed loading, empty, error, offline, permission-denied, disabled and success states (`SCREEN_INVENTORY.md`).
- G2. Works at Compact, Medium and Expanded widths, portrait and landscape, at 200% text scale.
- G3. Light and dark themes pass the contrast table in `DESIGN_SYSTEM.md`.
- G4. Every status is shown with icon + text, not color alone.
- G5. Every server-side mutation is idempotent (Idempotency-Key) and its result is confirmed by the server before the UI says "saved to server".
- G6. All strings come from ARB files (`id`, `en`).
- G7. A forbidden action (HTTP 403) shows the permission-denied state and never leaves the UI in a half-updated state.

---

## 1. Authentication

**US-AUTH-01** · Any user · *As a user I want to sign in with email and password so that I can access my projects.* (FR-AUTH-01/03)
- Given valid credentials, when I sign in, then tokens are stored in secure storage and I land on my role's home.
- Given wrong credentials, then I see "Email or password is incorrect" next to the form, and the password field is cleared.
- Given no connection on first sign-in, then I see "Connect to the internet to sign in for the first time".

**US-AUTH-02** · Any user · *As a user signed into the wrong app I want to be told which app to use.* (FR-AUTH-04)
- Given a Contractor signs into AVENOR Admin, when roles are loaded, then the app shows "This account uses AVENOR Field", offers a store link, and signs out locally.

**US-AUTH-03** · Multi-org user · *I want to switch organizations without signing out.* (FR-AUTH-05)
- When I switch organization, then all lists reload for that organization, the local DB for the other organization is closed, and no record from the other organization is visible anywhere (verified by test).

**US-AUTH-04** · Invited owner · *I want to accept an invitation link and set my password.* (FR-AUTH-09)
- Given an expired invitation, then I see "This invitation has expired. Ask your project manager to send a new one."

## 2. Inspection (Inspector, Field)

**US-INS-01** · Inspector · *I want to see today's assigned inspections so I can plan my route.* (FR-INS-02)
- Then inspections are grouped by building/floor, show unit code, template name, status and an offline-ready indicator.
- Given I am offline, then the list shows cached data with "Last updated 08:12".

**US-INS-02** · Inspector · *I want to start and resume an inspection offline.* (FR-INS-03, FR-SYNC-01)
- Given I am offline, when I start an inspection, then the start is saved locally (status badge "Saved on this phone") and an outbox operation `inspection.start` is queued.
- Given I kill the app mid-inspection, when I reopen it, then I return to the same item with all answers intact.

**US-INS-03** · Inspector · *I want to answer checklist items in one tap.* (FR-INS-04)
- Then pass/fail/N/A controls are ≥ 48 dp high, in the bottom half of the screen on phones.
- When I answer an item, then the UI updates in < 100 ms and the answer is persisted locally before the next item is shown.
- When I mark an item "Fail", then a "Report defect" action appears, prefilled with room and category.

**US-INS-04** · Inspector · *I want conditional questions to appear only when relevant.* (FR-TPL-02)
- Given item B depends on item A = "Fail", when A is "Pass", then B is hidden and not required; when A changes to "Fail", B appears and is required.
- Given B had an answer and becomes hidden, then B's answer is kept locally but excluded from submission (and the user is told).

**US-INS-05** · Inspector · *I want validation before submit so I don't submit an incomplete inspection.* (FR-INS-06)
- Given required items are unanswered, when I tap "Submit inspection", then I see a summary listing the missing items, each linking to the item; submission is blocked.

**US-INS-06** · Inspector · *I want to submit even when offline and know when it really reached the server.* (FR-INS-07, FR-SYNC-08)
- When I submit offline, then the inspection shows "Submitted, waiting to sync" and becomes read-only.
- When the server confirms, then it shows "Submitted" and the badge disappears.
- Given the server rejects the submission (e.g. 409 inspection cancelled), then the inspection shows "Needs attention" with the server's reason, and the local data is kept.

## 3. Defects

**US-DEF-01** · Inspector · *I want to report a defect with photos and location.* (FR-DEF-01)
- Then title, category, severity, room and ≥ 1 photo are required; description optional; floor plan pin optional (P2).
- Severity is chosen from Critical/Major/Minor/Cosmetic, each with icon, label and one-line description.
- The defect appears immediately in the unit's defect list with status "Reported" and sync badge.

**US-DEF-02** · PM · *I want to assign defects to a contractor in bulk.* (FR-DEF-05)
- Given I select 12 defects, when I assign company X with deadline "SLA default", then each defect gets a deadline calculated by the server from its severity; partial failures are listed per defect.

**US-DEF-03** · Any project member · *I want to filter and search defects.* (FR-DEF-03)
- Filters: severity, status, room, building/floor/unit, assignee, overdue only; search matches title and code. Filters persist per list until cleared.

**US-DEF-04** · Inspector/PM · *I want to void a defect reported by mistake.* (FR-DEF-08)
- Only from `reported` or `assigned`; reason required; the defect stays visible in history as "Voided".

## 4. Repairs

**US-REP-01** · Contractor · *I want my repair tasks sorted by urgency.* (FR-REP-01)
- Order: overdue (most overdue first) → due today → rejected → others by deadline.
- Each card: location line, severity, deadline countdown in tabular numbers, status.

**US-REP-02** · Contractor · *I want to submit after-photos so the inspector can verify.* (FR-REP-03)
- Given no after-photo, "Submit repair" is disabled with helper text "Add at least one after photo".
- When submitted, status becomes "Ready for verification" only after server confirmation; before that "Submitted, waiting to sync".
- A contractor can never set status to Verified or Closed (UI hides it; server returns 403/422 — covered by test).

**US-REP-03** · Inspector · *I want to compare before and after evidence.* (FR-REP-04)
- Phone: swipe/toggle between before and after at the same zoom; Tablet: side by side.
- "Verify repair" and "Reject repair" are separate buttons; reject requires a reason (≥ 10 characters) and optionally photos.

**US-REP-04** · Contractor · *I want to see why my repair was rejected and resubmit.* (FR-REP-06)
- The rejection reason, inspector name and time are pinned at the top of the task; resubmission count shown ("Attempt 2").

## 5. Owner

**US-OWN-01** · Unit Owner · *I want to see my unit's inspection summary and defect status in plain language.* (FR-ANL-03)
- Only approved inspections are shown (A-04). Defect statuses use owner-friendly labels (e.g. "Being repaired", "Repaired and checked").

**US-OWN-02** · Unit Owner · *I want to accept or reject the handover with a reason.* (FR-HND-04)
- Given outstanding critical defects and blocking policy on, then "Accept unit" is disabled with the reason listed.
- Reject requires a reason and optionally references specific defects.

## 6. Handover & documents

**US-HND-01** · PM · *I want to see if a unit is eligible for handover and why not.* (FR-HND-01)
- Eligibility is computed by the server; the app lists each failed rule with a link to the blocking records.

**US-HND-02** · Owner/Inspector · *I want to sign the handover.* (FR-HND-05)
- Offline → signing is disabled with "Connect to the internet to sign".
- Signature pad: clear, undo; the signer's name and the document version shown above the pad; label says "Signature", not "certified e-signature" (A-20).

**US-DOC-01** · Authorized user · *I want to preview and share the handover PDF.* (FR-DOC-03)
- PDF opens in-app; share uses a short-lived URL or the downloaded file; unauthorized users get 403 and the permission-denied state.

## 7. Sync

**US-SYNC-01** · Inspector/Contractor · *I want to know what has not reached the server yet.* (FR-SYNC-02/06)
- Global indicator shows count of pending + failed; Sync Center lists each item with entity, time, attempts and last error in plain language.

**US-SYNC-02** · Inspector/Contractor · *I want failed uploads to retry automatically and never duplicate.* (FR-SYNC-05)
- Given a photo upload fails halfway, when connectivity returns, then the upload restarts and the server ends with exactly one evidence record (Idempotency-Key = operation ID).

**US-SYNC-03** · Inspector · *I want to resolve conflicts explicitly.* (FR-SYNC-06, P2)
- Given a defect's description changed on server and on device, then the conflict screen shows both values and lets me keep mine or take the server's; status transitions are never merged automatically.

## 8. Admin

**US-ADM-01** · PM · *I want to bulk-create units from a pattern.* (FR-PROP-03)
- Pattern preview shows the full list before creation; duplicates with existing unit codes are flagged and skipped.

**US-ADM-02** · PM · *I want to publish a template version without breaking running inspections.* (FR-TPL-03)
- Running inspections keep their pinned version; new inspections use the latest published version unless another is chosen.

**US-ADM-03** · Org Admin · *I want to invite members with a role.* (FR-ADM-01)
- Role descriptions are shown at selection; invitation status (pending/accepted/expired) visible; re-send available.

**US-ADM-04** · PM · *I want overview numbers that lead somewhere.* (FR-ANL-04/07)
- Every tile opens the matching filtered list; each shows "As of 14:05" from the server; no tile without a destination.
