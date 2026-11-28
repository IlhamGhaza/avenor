# AVENOR — Domain Model (mobile view)

This is the model the mobile apps work with. It is derived from domain analysis, not copied from the brief's preliminary entity list (brief §5.4 asks exactly that). The backend ERD (`ERD.md`, backend phase) must stay consistent with it; differences are resolved in `DECISIONS.md`.

## 1. Bounded contexts → feature modules

| Context | Entities | Mobile feature folder |
|---|---|---|
| Identity & tenancy | User, Organization, Membership, ProjectMember, ContractorCompany | `authentication`, `organization`, `members` |
| Property | Project, Building, Floor, Unit, UnitType, Room, UnitOwner, FloorPlan | `projects`, `property` |
| Templates | InspectionTemplate, TemplateVersion, ChecklistCategory, ChecklistItem, ItemCondition | `templates` |
| Inspection | Inspection, ChecklistResponse | `inspections` |
| Defect & repair | Defect, RepairAssignment, RepairSubmission, Verification, DefectEvent | `defects`, `repairs` |
| Evidence | Evidence, EvidenceAnnotation, FloorPlanMarker | `evidence`, `floor_plans` |
| Handover | Handover, HandoverChecklistItem, HandoverApproval, Signature | `handover` |
| Documents | Document, DocumentVersion | `documents` |
| Engagement | Comment, Notification | `comments`, `notifications` |
| Policy | SlaPolicy, ProjectSettings | `settings` (admin) |
| Audit | AuditEntry (read-only on mobile) | `audit` |
| Sync (device only) | SyncOperation, SyncCursor, FileBlob | `core/sync` |

## 2. Relationship diagram

```mermaid
erDiagram
    ORGANIZATION ||--o{ PROJECT : owns
    ORGANIZATION ||--o{ MEMBERSHIP : has
    USER ||--o{ MEMBERSHIP : holds
    PROJECT ||--o{ PROJECT_MEMBER : has
    USER ||--o{ PROJECT_MEMBER : "is"
    CONTRACTOR_COMPANY ||--o{ PROJECT_MEMBER : "staffs"
    PROJECT ||--o{ BUILDING : contains
    BUILDING ||--o{ FLOOR : contains
    FLOOR ||--o{ UNIT : contains
    UNIT_TYPE ||--o{ UNIT : classifies
    UNIT_TYPE ||--o{ ROOM_TEMPLATE : defines
    UNIT ||--o{ ROOM : has
    UNIT ||--o{ UNIT_OWNER : "owned by"
    UNIT_TYPE |o--o{ FLOOR_PLAN : "plan of"
    FLOOR |o--o{ FLOOR_PLAN : "plan of"
    INSPECTION_TEMPLATE ||--o{ TEMPLATE_VERSION : versions
    TEMPLATE_VERSION ||--o{ CHECKLIST_CATEGORY : groups
    CHECKLIST_CATEGORY ||--o{ CHECKLIST_ITEM : lists
    UNIT ||--o{ INSPECTION : "inspected in"
    TEMPLATE_VERSION ||--o{ INSPECTION : "pinned by"
    INSPECTION ||--o| INSPECTION : "reinspects"
    INSPECTION ||--o{ CHECKLIST_RESPONSE : records
    CHECKLIST_ITEM ||--o{ CHECKLIST_RESPONSE : answers
    INSPECTION ||--o{ DEFECT : finds
    ROOM ||--o{ DEFECT : locates
    DEFECT ||--o{ REPAIR_ASSIGNMENT : "assigned via"
    CONTRACTOR_COMPANY ||--o{ REPAIR_ASSIGNMENT : receives
    DEFECT ||--o{ REPAIR_SUBMISSION : "repaired via"
    REPAIR_SUBMISSION ||--o| VERIFICATION : "decided by"
    DEFECT ||--o{ DEFECT_EVENT : "history"
    DEFECT ||--o| FLOOR_PLAN_MARKER : "pinned at"
    EVIDENCE }o--|| INSPECTION : "attached to (one of)"
    EVIDENCE ||--o{ EVIDENCE_ANNOTATION : overlays
    UNIT ||--o{ HANDOVER : "handed over in"
    HANDOVER ||--o{ HANDOVER_APPROVAL : collects
    HANDOVER_APPROVAL ||--o| SIGNATURE : "signed with"
    HANDOVER ||--o{ DOCUMENT : produces
    DOCUMENT ||--o{ DOCUMENT_VERSION : versions
```

*Evidence is polymorphic: exactly one of `inspectionId`, `checklistResponseId`, `defectId`, `repairSubmissionId`, `verificationId` (server enforces with a check constraint).*

## 3. Core entities (client model fields)

All entities: `id` (UUID; UUIDv7 when created offline, A-03), `organizationId`, `createdAt`, `updatedAt` (server), `version` (int, optimistic concurrency).
Offline-capable entities additionally carry local sync metadata (`OFFLINE_SYNC_DESIGN.md` §3).

| Entity | Key fields | Notes |
|---|---|---|
| Project | code, name, address, status, settings (ProjectSettings) | settings: allowGalleryEvidence, preserveOriginalEvidence, requirePmClose, blockingSeverities[], allowInspectorOwnerVisibility (A-21) |
| Unit | code (unique per project), buildingId, floorId, unitTypeId, status, ownerIds[] | status: `not_inspected`, `inspecting`, `defects_open`, `ready_for_handover`, `handed_over` — **derived by server** |
| Room | unitId, name, sortOrder | copied from unit type rooms; editable per unit by PM |
| TemplateVersion | templateId, versionNo, publishedAt, categories[] | immutable once published |
| ChecklistItem | categoryId, label, helpText, type, required, photoRequired, options[], unit (for numbers), condition? | `type`: `pass_fail_na`, `number`, `text`, `single_choice`, `multi_choice`; `condition`: `{itemId, operator, value}` |
| Inspection | unitId, templateVersionId, inspectorId, type, status, scheduledFor, startedAt, submittedAt, parentInspectionId? | see state machine |
| ChecklistResponse | inspectionId, itemId, value (JSON), note?, answeredAt | unique (inspectionId, itemId) |
| Defect | code (server-assigned display code, e.g. `A-1203-014`), inspectionId, unitId, roomId, checklistItemId?, title, description, category, severity, status, ownerVisible (A-21), assigneeCompanyId?, assigneeUserId?, deadline?, escalationLevel, attempt | `code` is null until synced → show "New defect" locally |
| RepairSubmission | defectId, submittedById, note, attemptNo | after-evidence attached |
| Verification | submissionId, decision (`verified`/`rejected`), reason?, decidedById | |
| Evidence | kind (`inspection`, `before`, `progress`, `after`, `verification`, `attachment`), owner ref, mimeType, sizeBytes, sha256, width, height, deviceCapturedAt, serverReceivedAt, gps {lat,lng,accuracyM}?, source (`camera`/`gallery`), status (`active`/`voided`) | metadata is "device-reported" |
| EvidenceAnnotation | evidenceId, shapes[] (normalized coords 0..1), createdBy | ADR-015 |
| FloorPlan | projectId, unitTypeId or floorId (exactly one), image file | JPEG/PNG; PDF pages converted before upload |
| FloorPlanMarker | floorPlanId, defectId, x, y (0..1) | |
| Handover | unitId, status, eligibility {passed, reasons[]}, checklist[] | |
| HandoverApproval | handoverId, role, decision, signatureId?, decidedAt | |
| Signature | signerUserId, imageRef, documentVersionId, documentSha256, serverSignedAt | A-20 |
| DocumentVersion | documentId, number, versionNo, status (`pending`/`ready`/`failed`/`superseded`), sha256, generatedAt | "current" = latest `ready` version (`is_current` in verify responses); download via short-lived URL |
| SlaPolicy | projectId, severity, hours | |

## 4. Enumerations (single source in `lib/core/domain/enums/`)

`DefectSeverity { critical, major, minor, cosmetic }` · `DefectStatus { reported, assigned, inProgress, readyForVerification, verified, rejected, closed, reopened, voided }` · `InspectionStatus { scheduled, inProgress, submitted, approved, returned, cancelled }` · `HandoverStatus { preparing, eligible, inspectorApproved, pmApproved, ownerReview, accepted, ownerRejected, completed }` · `SyncStatus { localOnly, pending, syncing, synced, failed, conflict }`.

Wire format is `snake_case` strings; unknown values from the server map to an `unknown` case and render a neutral "Unknown status" chip rather than crashing (forward compatibility).
