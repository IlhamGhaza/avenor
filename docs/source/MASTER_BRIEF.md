# KENSORA
## Master Product & Brand Definition

> **Precision in Every Detail.**

**Product:** Building Handover & Quality Assurance Platform  
**Category:** PropTech / Construction Technology / Quality Assurance  
**Platform:** Flutter Mobile Application + Backend API  
**Product Positioning:** Enterprise-grade building inspection, defect management, repair tracking, and digital handover platform.

---

# 1. Product Overview

## 1.1 Product Vision

KENSORA is a mobile-first enterprise platform designed to digitize building inspection, construction quality assurance, defect management, repair workflows, and property handover operations.

The platform provides a centralized system for inspectors, contractors, project managers, and unit owners to collaborate throughout the building inspection and handover lifecycle.

KENSORA aims to replace fragmented manual inspection processes, paper-based checklists, scattered photo evidence, and unstructured repair tracking with a structured, traceable, and auditable digital workflow.

## 1.2 Core Problems

KENSORA addresses the following operational problems:

1. Manual inspection processes are difficult to standardize.
2. Inspection records and photo evidence are scattered across different platforms.
3. Defect ownership and repair responsibilities are unclear.
4. Repair progress is difficult to monitor.
5. Verification of completed repairs is inconsistent.
6. Building handover documentation is time-consuming.
7. Inspection activities may be interrupted by poor internet connectivity.
8. Historical inspection records are difficult to retrieve.
9. There is limited accountability for changes made during the inspection lifecycle.
10. Project stakeholders lack a consolidated operational overview.

## 1.3 Product Objectives

- Digitize building inspection workflows.
- Standardize inspection checklists.
- Centralize defect reporting and repair management.
- Maintain traceable inspection and repair evidence.
- Support offline inspection operations.
- Automate handover documentation.
- Improve stakeholder collaboration.
- Provide operational analytics.
- Maintain accountability through audit trails.
- Support multiple projects and organizations.

---

# 2. Product Scope

KENSORA consists of two primary components.

| Component | Responsibility |
|---|---|
| Flutter Mobile Application | All user-facing operational activities |
| Backend Infrastructure | Business logic, APIs, database, authentication, storage, notifications, and background processing |

## 2.1 Platform Restrictions

**There is NO web admin dashboard.**

All operational activities must be performed through the Flutter mobile application.

The backend is server-only infrastructure. It must not require an administrative web interface to operate.

Backend administration, if necessary, may be handled through secure server-side tooling, database administration, or infrastructure management tools. These are not part of the end-user product.

## 2.2 Mobile Application Strategy

Use one Flutter codebase with role-based navigation and authorization.

Recommended flavors:

- `development`
- `staging`
- `production`

Flavors may configure:

- API endpoints.
- Application identifiers.
- Environment variables.
- App names and icons when necessary.
- Logging and debugging configurations.
- Build configurations.

Do not use flavors as a replacement for role-based access control.

Roles and permissions must be controlled by the backend.

If separate user-facing application branding is eventually required, evaluate additional flavors without duplicating the core application unnecessarily.

---

# 3. Target Users & Roles

KENSORA supports four primary user roles.

## 3.1 Inspector

Responsible for inspecting building units and validating defects.

Permissions and capabilities:

- View assigned projects.
- View buildings, floors, and units.
- Start and manage inspections.
- Complete dynamic checklists.
- Capture inspection photos.
- Annotate defect evidence.
- Report new defects.
- Assign severity and categories when authorized.
- Add GPS and timestamp evidence.
- Submit inspection results.
- Verify completed repairs.
- Reject unsatisfactory repair submissions.
- Reopen defects.
- Generate inspection reports.
- Participate in handover approval.

## 3.2 Contractor / Technician

Responsible for handling assigned repair tasks.

Permissions and capabilities:

- View assigned defects.
- View defect descriptions and evidence.
- Update repair progress.
- Add repair comments.
- Upload before/after evidence.
- Submit repair completion.
- View deadlines and SLA information.
- Receive assignment notifications.
- Review rejected repair submissions.
- Resubmit repair evidence.

## 3.3 Project Manager

Responsible for project-level operational management.

Permissions and capabilities:

- View project dashboards.
- Manage project information.
- Manage buildings, floors, and units.
- Manage inspection assignments.
- Manage contractor assignments.
- Configure inspection templates.
- Monitor inspection progress.
- Monitor defect resolution.
- Monitor SLA and overdue tasks.
- Review inspection reports.
- Approve eligible handover processes.
- Access project analytics.
- Review audit trails.
- Manage authorized project-level configurations.

## 3.4 Unit Owner / Buyer

Responsible for reviewing the inspected unit and participating in the handover process.

Permissions and capabilities:

- View assigned unit information.
- View inspection summaries.
- View approved inspection reports.
- Review outstanding defects.
- Review repair status.
- View relevant evidence.
- Submit feedback or comments when permitted.
- Approve or reject unit acceptance.
- Sign handover documents.
- Access final handover documentation.

## 3.5 Authorization Principles

Implement backend-enforced RBAC.

Requirements:

- Role-based permissions.
- Resource-level access control.
- Project-level access restrictions.
- Unit ownership restrictions.
- Protected API endpoints.
- Permission validation for every sensitive operation.

The frontend must never be treated as the source of authorization truth.

---

# 4. Functional Requirements

All features below belong to the KENSORA master product scope.

The implementation agent must evaluate dependencies and implementation priorities rather than silently removing features.

## 4.1 Authentication & Account Management

- Email/password authentication.
- Login and logout.
- Access token and refresh token.
- Secure token storage.
- Session management.
- Account profile.
- Password change.
- Password recovery.
- Account status management.
- Role and permission retrieval.
- Multi-device session management.
- Optional biometric authentication for local app access.

## 4.2 Project & Property Management

- Multi-project support.
- Project information.
- Project membership.
- Building management.
- Floor management.
- Unit management.
- Unit classification.
- Unit status.
- Unit assignment.
- Unit inspection history.
- Unit owner association.
- QR-based unit identification.
- Project-specific inspection configurations.

Hierarchy:

Organization → Project → Building → Floor → Unit.

## 4.3 Inspection Management

- Create inspection.
- Schedule inspection.
- Assign inspector.
- Start inspection.
- Resume draft inspection.
- Complete inspection.
- Submit inspection.
- Inspection history.
- Inspection progress tracking.
- Inspection status tracking.
- Inspection notes.
- Inspection attachments.
- Inspection summary.
- Inspection templates.
- Dynamic checklist.
- Checklist categories.
- Checklist versioning.
- Checklist item configuration.
- Required and optional checklist items.
- Conditional checklist questions.
- Inspection result validation.
- Reinspection support.

Suggested inspection categories:

- Structural components.
- Walls and ceilings.
- Flooring and tiles.
- Doors and windows.
- Electrical systems.
- Plumbing systems.
- HVAC systems.
- Kitchen installations.
- Bathroom installations.
- Painting and finishing.
- Safety and fire protection.
- General workmanship.

## 4.4 Defect Management

- Create defect reports.
- Defect title and description.
- Defect categorization.
- Severity classification.
- Defect location.
- Room-based defect organization.
- Photo evidence.
- Multiple photo attachments.
- Photo annotation.
- Defect assignment.
- Contractor assignment.
- Repair deadline.
- Defect status.
- Defect history.
- Defect comments.
- Defect reopening.
- Defect rejection reason.
- Defect verification.
- Before/after photo comparison.
- Defect filtering and search.
- Defect prioritization.
- Defect escalation.

Severity levels:

- Critical.
- Major.
- Minor.
- Cosmetic.

## 4.5 Repair Management Workflow

Required lifecycle:

Reported → Assigned → In Progress → Ready for Verification → Verified / Rejected → Closed.

Additional workflow requirements:

- Assignment history.
- Repair progress updates.
- Repair evidence submission.
- Repair comments.
- Repair deadlines.
- SLA tracking.
- Overdue detection.
- Automatic notifications.
- Rejection reason.
- Resubmission.
- Reopening.
- Repair history.
- Escalation workflow.

Implement explicit state transition rules.

The backend must validate every transition. Invalid state changes must be rejected.

A defect must not be closed simply because a contractor submits a repair photo. Verification is required according to the configured workflow.

## 4.6 Evidence Management

- Capture photos using the device camera.
- Select images from gallery when permitted.
- Before-repair evidence.
- After-repair evidence.
- GPS tagging.
- Capture timestamp.
- Evidence metadata.
- Image compression.
- Image upload progress.
- Upload retry.
- Evidence categorization.
- Evidence association with inspections and defects.
- Evidence preview.
- Evidence history.
- Photo annotation.
- Before/after comparison.

Preserve original evidence where required.

Do not treat client-provided timestamps or GPS coordinates as independently verified proof.

## 4.7 Floor Plan & Location Intelligence

- Floor plan viewer.
- Building floor visualization.
- Unit floor plan.
- Room-based defect mapping.
- Pin defect locations on floor plans.
- Navigate between rooms.
- GPS location capture.
- Location metadata.
- Evidence-to-location association.

Floor plan interaction should support visual identification of defect locations.

Do not assume GPS can accurately identify indoor room positions.

## 4.8 Offline-First Architecture

Offline-first operation is a core product requirement.

Required capabilities:

- Local database using SQLite.
- Local inspection drafts.
- Local checklist persistence.
- Local defect records.
- Local image storage.
- Pending upload queue.
- Background synchronization.
- Manual synchronization.
- Automatic synchronization when connectivity returns.
- Retry mechanism.
- Exponential backoff.
- Synchronization status.
- Failed synchronization recovery.
- Conflict detection.
- Conflict resolution.
- Idempotent synchronization requests.
- Duplicate prevention.

Synchronization states:

- Local Only.
- Pending Sync.
- Syncing.
- Synced.
- Failed.
- Conflict Detected.

The application must not falsely report successful synchronization before server confirmation.

Define data ownership and conflict-resolution policies before implementation.

## 4.9 Digital Handover Management

- Handover preparation.
- Handover eligibility validation.
- Handover checklist.
- Inspection summary.
- Outstanding defect summary.
- Unit acceptance.
- Unit rejection.
- Digital signature capture.
- Inspector approval.
- Unit owner approval.
- Handover document generation.
- PDF export.
- Unique document numbering.
- Document versioning.
- QR-based document verification.
- Document history.
- Document download and sharing.

Handover must respect configurable business rules.

For example, unresolved critical defects may block final acceptance depending on project policy.

Electronic signatures must be represented accurately. A captured signature image is not automatically a certified electronic signature.

## 4.10 Notification & Communication

- Push notifications.
- In-app notification center.
- Defect assignment notification.
- Repair deadline reminder.
- Overdue notification.
- Verification result notification.
- Handover notification.
- Inspection schedule reminder.
- Notification read/unread state.
- Notification history.
- Defect-specific comments.
- User mentions.
- Activity timeline.

Use contextual communication associated with a project, inspection, or defect rather than relying exclusively on a global chat.

## 4.11 Mobile Analytics & Dashboard

Provide role-specific mobile dashboards.

Suggested metrics:

- Total projects.
- Total buildings.
- Total units.
- Inspected units.
- Inspection completion rate.
- Total reported defects.
- Open defects.
- Closed defects.
- Defects by severity.
- Overdue defects.
- Average repair duration.
- Contractor performance.
- Repair verification rate.
- Outstanding handover items.

Dashboard filters:

- Project.
- Building.
- Floor.
- Unit.
- Contractor.
- Defect severity.
- Inspection status.
- Date range.

Analytics must be calculated from actual backend data.

## 4.12 Audit Trail & Activity History

Maintain traceable records of important business activities.

Examples:

- Inspection created.
- Inspection submitted.
- Defect reported.
- Defect assigned.
- Repair started.
- Repair evidence submitted.
- Verification rejected.
- Defect reopened.
- Defect closed.
- Handover approved.
- Document generated.

Audit records should capture:

- Actor.
- Action.
- Resource type.
- Resource identifier.
- Previous state when applicable.
- New state when applicable.
- Timestamp.
- Relevant metadata.

Audit records must be protected against unauthorized modification.

## 4.13 SLA & Performance Monitoring

- Configurable repair SLA.
- Repair deadline.
- SLA countdown.
- Overdue identification.
- Escalation rules.
- Average repair time.
- Contractor performance metrics.
- Defect resolution rate.
- Repair rejection rate.
- SLA compliance reporting.

Do not hardcode SLA values globally. Support project-specific configurations.

## 4.14 Document Management

- Inspection reports.
- Defect reports.
- Repair reports.
- Handover reports.
- PDF generation.
- PDF preview.
- Document download.
- Document sharing.
- Document versioning.
- Document metadata.
- QR verification.
- Document access control.

Generated documents must be based on authoritative backend data.

## 4.15 Multi-Tenant Architecture

Design the backend to support multiple organizations.

Requirements:

- Organization isolation.
- Project ownership.
- Organization membership.
- Tenant-aware authorization.
- Tenant-aware data queries.
- Organization-specific configurations.
- Organization-specific templates.
- Organization-specific SLA settings.

Do not assume that multi-tenancy requires a database per organization. Evaluate an appropriate isolation strategy based on the actual product scope.

---

# 5. Backend & Infrastructure Requirements

The backend is server-only and exposes services consumed by Flutter clients.

## 5.1 Backend Responsibilities

- Authentication.
- Authorization.
- Business logic.
- Inspection management.
- Defect management.
- Repair workflow.
- Handover management.
- Evidence management.
- Document generation.
- Notification dispatch.
- Analytics aggregation.
- Audit logging.
- Synchronization APIs.
- Background job processing.

## 5.2 Recommended Technology Direction

Technology choices are recommendations and must be evaluated before finalizing architecture.

| Layer | Recommendation |
|---|---|
| Mobile | Flutter / Dart |
| State Management | BLoC |
| Architecture | Feature-first + Clean Architecture principles |
| Local Database | SQLite |
| Secure Storage | Flutter Secure Storage |
| Backend | Laravel or Go |
| Database | PostgreSQL |
| Cache | Redis |
| Queue | Redis-backed job queue or equivalent |
| File Storage | S3-compatible object storage |
| API | REST API |
| API Documentation | OpenAPI / Swagger |
| Push Notifications | Firebase Cloud Messaging |
| PDF Generation | Server-side PDF generation |
| CI/CD | Automated build and deployment pipeline |
| Monitoring | Structured logging and error monitoring |

Do not introduce unnecessary infrastructure or microservices.

Start with a modular monolith unless measurable requirements justify a different architecture.

## 5.3 API Requirements

- RESTful endpoint conventions.
- Consistent response structure.
- Request validation.
- Pagination.
- Filtering.
- Sorting.
- Search.
- Error handling.
- Authentication middleware.
- Authorization middleware.
- Rate limiting.
- Idempotency support.
- API versioning.
- OpenAPI documentation.

## 5.4 Database Requirements

Use a relational database with clear relationships and constraints.

Potential domain entities:

- Organization.
- User.
- Role.
- Permission.
- OrganizationMember.
- Project.
- Building.
- Floor.
- Unit.
- UnitOwner.
- Inspection.
- InspectionSchedule.
- InspectionTemplate.
- ChecklistCategory.
- ChecklistItem.
- ChecklistResponse.
- Defect.
- DefectCategory.
- DefectEvidence.
- RepairAssignment.
- RepairSubmission.
- RepairHistory.
- Comment.
- Notification.
- Handover.
- HandoverApproval.
- DigitalSignature.
- Document.
- DocumentVersion.
- AuditLog.
- SLAConfiguration.
- FloorPlan.
- FloorPlanMarker.
- SyncOperation.

The final ERD must be determined after domain analysis. Avoid creating tables mechanically from this preliminary list.

## 5.5 Background Processing

Use asynchronous jobs where appropriate.

Examples:

- PDF report generation.
- Image processing.
- Notification delivery.
- Large file processing.
- Analytics aggregation.
- Scheduled SLA monitoring.
- Scheduled reminders.
- Document verification preparation.

Jobs must support failure handling, retries, and appropriate observability.

---

# 6. Security Requirements

Security is a core requirement.

- Secure authentication.
- Token lifecycle management.
- Password hashing.
- Backend RBAC.
- Resource-level authorization.
- Tenant isolation.
- Input validation.
- File upload validation.
- File size limits.
- MIME type verification.
- Secure file access.
- Rate limiting.
- Sensitive data protection.
- Secure local storage.
- API request validation.
- Audit logging.
- Secure secret management.
- Protection against unauthorized document access.

Do not store sensitive credentials in source code or commit environment secrets.

Do not rely on hidden UI elements as an authorization mechanism.

---

# 7. Flutter Mobile Engineering Standards

## 7.1 Architecture

Use feature-first architecture with clear separation of concerns.

Suggested structure:

```text
lib/
├── app/
│   ├── app.dart
│   ├── bootstrap/
│   ├── router/
│   └── theme/
│
├── core/
│   ├── config/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── synchronization/
│   ├── security/
│   ├── utils/
│   └── widgets/
│
├── features/
│   ├── authentication/
│   ├── dashboard/
│   ├── projects/
│   ├── buildings/
│   ├── units/
│   ├── inspections/
│   ├── checklists/
│   ├── defects/
│   ├── repairs/
│   ├── evidence/
│   ├── floor_plans/
│   ├── handover/
│   ├── notifications/
│   ├── analytics/
│   ├── documents/
│   ├── audit_trail/
│   └── profile/
│
└── main.dart
```

This is a starting point, not a requirement to create empty folders for every feature.

## 7.2 Engineering Principles

- BLoC for state management.
- Separation of presentation, domain, and data layers.
- Repository pattern.
- Dependency injection.
- Immutable state.
- Explicit loading, success, empty, and error states.
- Reusable components.
- Centralized error handling.
- Consistent API client.
- Typed models.
- Null safety.
- Unit testing.
- Widget testing.
- Integration testing.

## 7.3 Mobile-Specific Requirements

- Responsive layouts.
- Camera integration.
- Image compression.
- Local database persistence.
- Background synchronization.
- Upload queue management.
- Connectivity awareness.
- QR scanner.
- GPS permission management.
- PDF preview.
- Deep linking where appropriate.
- Push notification handling.
- Secure token storage.
- App lifecycle handling.

---

# 8. Brand Identity & Visual Direction

## 8.1 Brand Definition

**Brand Name:** KENSORA

**Tagline:** Precision in Every Detail.

**Product Descriptor:** Building Handover & Quality Assurance Platform.

**Brand Personality:**

- Professional.
- Precise.
- Reliable.
- Modern.
- Minimal.
- Trustworthy.
- Structured.

**Design Direction:** Minimal Enterprise — Architectural Precision.

The interface must feel like a mature enterprise SaaS product rather than a generic construction checklist application.

## 8.2 Primary Color Palette

Use the three-color rule with a 60-30-10 composition guideline.

| Color | Hex | Ratio | Purpose |
|---|---|---:|---|
| Deep Architectural Navy | #172B45 | 60% | Primary brand and visual authority |
| Warm Ivory | #F5F3EE | 30% | Main background and visual breathing space |
| Muted Brass | #B99A65 | 10% | Accent and visual emphasis |

The 60-30-10 rule is a visual composition guideline, not a rigid requirement for every screen.

## 8.3 Neutral Palette

| Token | Hex |
|---|---|
| Neutral 900 | #172B45 |
| Neutral 800 | #27384D |
| Neutral 600 | #667487 |
| Neutral 400 | #AAB3BE |
| Neutral 300 | #D9DEE4 |
| Neutral 100 | #F5F3EE |
| White | #FFFFFF |

## 8.4 Semantic Colors

| Status | Hex | Usage |
|---|---|---|
| Success | #16A34A | Verified, completed, closed |
| Warning | #D97706 | Pending, approaching deadline |
| Danger | #DC2626 | Critical defect, overdue |
| Information | #2563EB | Assigned, informational |

Defect severity:

| Severity | Hex |
|---|---|
| Critical | #DC2626 |
| Major | #EA580C |
| Minor | #D97706 |
| Cosmetic | #64748B |

Semantic colors must not replace the primary brand palette.

## 8.5 Typography

Primary typeface: **Inter**.

| Style | Size | Weight |
|---|---:|---:|
| Display | 32 px | 700 |
| Heading 1 | 24 px | 700 |
| Heading 2 | 20 px | 600 |
| Heading 3 | 18 px | 600 |
| Body | 14–16 px | 400 |
| Caption | 12 px | 400 |

Additional rules:

- Consistent line height.
- Readable text hierarchy.
- Tabular numbers for metrics.
- Avoid excessive font weights.
- Maintain sufficient contrast.

## 8.6 UI Design Standards

| Element | Standard |
|---|---|
| Design style | Minimal Enterprise |
| Grid | 8-point spacing system |
| Micro spacing | 4 px |
| Compact spacing | 8 px |
| Standard spacing | 16 px |
| Section spacing | 24 px |
| Major spacing | 32 px |
| Border radius | 8–12 px |
| Card radius | 12–16 px |
| Button height | 48–52 dp |
| Input height | 48–56 dp |
| Shadow | Subtle |
| Icons | Lucide / Material Symbols |
| Layout | Responsive |
| Navigation | Role-based |

## 8.7 Accessibility

Target WCAG 2.2 AA.

Requirements:

- Normal text contrast ratio of at least 4.5:1.
- Large text contrast ratio of at least 3:1.
- Adequate touch target sizes, preferably at least 48 × 48 dp.
- Screen reader support.
- Dynamic text support.
- Clear focus and interaction states.
- Do not rely on color alone to communicate status.

Validate actual foreground/background combinations before approving the design system.

## 8.8 Dark Mode

Provide both Light Mode and Dark Mode.

| Token | Light | Dark |
|---|---|---|
| Background | #F5F3EE | #101923 |
| Surface | #FFFFFF | #1C2938 |
| Primary | #172B45 | #D6E2F0 |
| Text | #172B45 | #F1F5F9 |
| Secondary Text | #667487 | #A8B4C2 |
| Border | #D9DEE4 | #344355 |
| Accent | #B99A65 | #D0AE75 |

Dark mode must be designed intentionally, not generated by simply inverting colors.

---

# 9. UI/UX Experience Principles

The application should prioritize operational efficiency.

Design principles:

1. Minimize the number of steps required to complete inspections.
2. Make important defect information immediately visible.
3. Prioritize clear status indicators.
4. Provide immediate feedback for user actions.
5. Design for one-handed mobile operation where practical.
6. Optimize camera and evidence capture workflows.
7. Clearly distinguish unsynchronized data from server-confirmed data.
8. Keep role-specific interfaces focused.
9. Use consistent navigation patterns.
10. Avoid unnecessary visual decoration.

Every major screen must include appropriate:

- Loading state.
- Empty state.
- Error state.
- Success state.
- Disabled state.
- Offline state.
- Permission-denied state.

Avoid generic dashboards with decorative charts that do not help operational decision-making.

---

# 10. Development Roadmap

All master scope features should be accounted for, but implementation must be phased.

## Phase 1 — Foundation & Core Product

- Project setup.
- Design system.
- Authentication.
- RBAC.
- Organization and project management.
- Building and unit management.
- Inspection templates.
- Dynamic checklists.
- Inspection workflow.
- Defect reporting.
- Repair assignments.
- Repair workflow.
- Evidence capture.
- Basic dashboards.
- Inspection history.

## Phase 2 — Advanced Mobile Engineering

- Offline-first architecture.
- SQLite persistence.
- Synchronization engine.
- Retry mechanism.
- Conflict detection.
- Image compression.
- Background upload.
- GPS tagging.
- Photo annotation.
- QR unit identification.
- Push notifications.
- Floor plan viewer.

## Phase 3 — Digital Handover

- Handover eligibility.
- Outstanding defect validation.
- Unit acceptance and rejection.
- Digital signature.
- Inspector approval.
- Unit owner approval.
- PDF generation.
- Document versioning.
- QR document verification.
- Document management.

## Phase 4 — Enterprise Operations

- Multi-tenant support.
- Advanced RBAC.
- Audit trail.
- SLA monitoring.
- Escalation rules.
- Contractor performance analytics.
- Advanced reporting.
- Advanced notifications.
- Operational analytics.
- Security hardening.

## Phase 5 — Quality & Production Readiness

- Unit tests.
- Widget tests.
- Integration tests.
- API tests.
- Synchronization tests.
- Security testing.
- Performance testing.
- CI/CD.
- Crash reporting.
- Logging and monitoring.
- Production deployment documentation.

Phases may be adjusted after technical dependency analysis. Do not compromise core data integrity or security to accelerate feature delivery.

---

# 11. Testing Strategy

## Mobile Testing

- BLoC unit tests.
- Repository tests.
- Widget tests.
- Form validation tests.
- Navigation tests.
- Offline persistence tests.
- Synchronization tests.
- Retry tests.
- Conflict resolution tests.
- Image upload tests.
- Permission tests.
- Role-based navigation tests.

## Backend Testing

- Authentication tests.
- Authorization tests.
- Tenant isolation tests.
- API validation tests.
- Database transaction tests.
- Workflow state transition tests.
- File upload tests.
- Audit trail tests.
- Idempotency tests.
- Background job tests.
- Document generation tests.

## Critical Scenarios

1. Inspector creates an inspection while offline.
2. Inspector submits inspection after reconnecting.
3. Upload fails halfway through.
4. Synchronization retries without duplicating records.
5. Two users update the same resource.
6. Contractor attempts an unauthorized status transition.
7. Inspector rejects repair evidence.
8. Critical defects block handover when project policy requires it.
9. User from one organization attempts to access another organization's records.
10. Generated handover documents are retrieved by authorized users only.

---

# 12. Non-Functional Requirements

- Maintainable codebase.
- Scalable data model.
- Secure data access.
- Reliable synchronization.
- Consistent API behavior.
- Efficient image handling.
- Responsive mobile UI.
- Appropriate error recovery.
- Observable background jobs.
- Data integrity.
- Traceable business operations.
- Testable architecture.

Define measurable performance targets during technical specification rather than inventing arbitrary benchmarks.

---

# 13. Product Constraints & Non-Goals

The following constraints must be respected.

1. No web admin dashboard.
2. No separate web frontend for project management.
3. No dependence on web-based operational workflows.
4. Flutter Mobile is the primary user interface.
5. Backend is server-only.
6. Flavors do not replace RBAC.
7. Do not overengineer with microservices without justification.
8. Do not implement features without clear business value.
9. Do not use mock data as a substitute for implemented production workflows.
10. Do not claim certified electronic signatures without the appropriate integration and legal requirements.
11. Do not treat client-generated timestamps and GPS metadata as independently verified evidence.
12. Do not silently remove agreed master-scope features.

---

# 14. Expected Project Deliverables

The AI development agent must generate the following artifacts in a structured documentation directory.

## Product Documentation

- `PRODUCT_OVERVIEW.md`
- `PRD.md`
- `USER_PERSONAS.md`
- `USER_JOURNEY.md`
- `USER_STORIES.md`
- `USE_CASES.md`
- `BUSINESS_RULES.md`
- `SCOPE_AND_NON_GOALS.md`

## Technical Documentation

- `SYSTEM_ARCHITECTURE.md`
- `TECHNICAL_SPECIFICATION.md`
- `ERD.md`
- `DATABASE_SCHEMA.md`
- `API_SPECIFICATION.md`
- `API_ERROR_CONVENTIONS.md`
- `AUTHORIZATION_MATRIX.md`
- `WORKFLOW_STATE_MACHINES.md`
- `OFFLINE_SYNC_DESIGN.md`
- `SECURITY_REQUIREMENTS.md`
- `INFRASTRUCTURE_DESIGN.md`

## Mobile Documentation

- `FLUTTER_ARCHITECTURE.md`
- `APP_STRUCTURE.md`
- `STATE_MANAGEMENT.md`
- `DESIGN_SYSTEM.md`
- `NAVIGATION_SPECIFICATION.md`
- `COMPONENT_GUIDELINES.md`
- `FLAVOR_CONFIGURATION.md`

## Quality & Delivery Documentation

- `TESTING_STRATEGY.md`
- `TEST_CASES.md`
- `CI_CD_STRATEGY.md`
- `DEPLOYMENT_GUIDE.md`
- `DEVELOPMENT_ROADMAP.md`
- `ACCEPTANCE_CRITERIA.md`

The agent should not blindly generate all documents independently. They must share consistent terminology, domain models, business rules, and architecture decisions.

---

# 15. Instructions for the AI Development Agent

You are acting as a senior product architect, business analyst, software architect, UI/UX designer, and technical lead.

Your responsibility is to transform this master product definition into a coherent and implementation-ready product specification.

## Mandatory Instructions

### A. Understand Before Designing

First analyze the complete master brief.

Do not immediately generate source code.

Identify:

- Business requirements.
- User roles.
- Core workflows.
- Functional dependencies.
- Data relationships.
- Business constraints.
- Technical risks.
- Unresolved decisions.

### B. Product Analysis

Develop a detailed PRD containing:

- Product vision.
- Problem statements.
- Objectives.
- Personas.
- User journeys.
- Functional requirements.
- Non-functional requirements.
- User stories.
- Acceptance criteria.
- Business rules.
- MVP boundaries.
- Future enhancements.

### C. System Architecture

Define:

- System context.
- Application architecture.
- Backend architecture.
- Domain boundaries.
- Database architecture.
- API architecture.
- Authentication and authorization.
- Offline synchronization.
- File storage.
- Notification infrastructure.
- Background processing.
- Observability.

Use architecture diagrams where appropriate.

### D. Business Logic

Carefully define:

- Inspection lifecycle.
- Defect lifecycle.
- Repair lifecycle.
- Handover lifecycle.
- Approval rules.
- SLA rules.
- Reopening rules.
- Rejection rules.
- Offline conflict resolution.
- Audit requirements.

Do not invent business rules as established facts. Mark assumptions and request clarification when a decision materially affects architecture.

### E. Database Design

Create an ERD based on actual domain relationships.

Include:

- Entity descriptions.
- Primary keys.
- Foreign keys.
- Cardinality.
- Indexing strategy.
- Unique constraints.
- Tenant isolation.
- Soft deletion policy where appropriate.
- Audit considerations.

Avoid unnecessary tables and duplicated data.

### F. API Specification

Define endpoints with:

- HTTP methods.
- URL patterns.
- Authentication requirements.
- Authorization requirements.
- Request schemas.
- Response schemas.
- Validation rules.
- Error responses.
- Pagination.
- Filtering.
- Idempotency requirements.

Keep the API consistent with the agreed domain model.

### G. UI/UX Design

Follow KENSORA's brand guidelines strictly.

Design for actual mobile operational workflows.

Create:

- Information architecture.
- Navigation structure.
- Screen inventory.
- User flows.
- Low-fidelity wireframes.
- High-fidelity screen specifications.
- Reusable component definitions.
- Light mode.
- Dark mode.
- Responsive behavior.
- Accessibility requirements.

Do not introduce a web admin interface.

### H. Implementation Planning

Break implementation into small, independently testable tasks.

Each task must include:

- Description.
- Dependencies.
- Expected outcome.
- Acceptance criteria.
- Testing requirements.

Prioritize working end-to-end workflows over isolated UI components.

### I. Quality Standards

- Follow SOLID principles where applicable.
- Avoid unnecessary abstractions.
- Avoid overengineering.
- Prefer maintained dependencies.
- Use consistent naming conventions.
- Maintain type safety.
- Write meaningful tests.
- Keep documentation synchronized with implementation.
- Never claim a feature is complete without implementation and verification.

---

# 16. Final Product Definition

KENSORA is an enterprise-oriented mobile platform for managing the complete building inspection and handover lifecycle.

Its core differentiators are:

1. Configurable inspection and dynamic checklists.
2. Structured defect and repair management.
3. Evidence-based verification.
4. Offline-first mobile operations.
5. Digital handover documentation.
6. Auditability and operational accountability.
7. Multi-project and multi-tenant capabilities.
8. Mobile analytics and SLA monitoring.

**Primary Platform:** Flutter Mobile  
**Backend:** Server-only API and infrastructure  
**Brand:** KENSORA  
**Tagline:** Precision in Every Detail.  
**Visual Identity:** Minimal Enterprise — Architectural Precision.  
**Primary Colors:** Deep Architectural Navy, Warm Ivory, Muted Brass.

The final product should demonstrate strong mobile engineering, practical enterprise business logic, reliable backend integration, and professional UI/UX execution.

---

**End of Master Product Definition**