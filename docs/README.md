# AVENOR Mobile — Documentation Index

Mobile-first documentation for AVENOR Field and AVENOR Admin (Flutter + GetX, two app flavors × three environments). Backend documents (Go + Echo, PostgreSQL, Redis; ERD, schema, Postman collection, infrastructure, deployment) live in the sibling `avenor-be` repo; its `docs/shared/` holds copies of this repo's `02-domain/` rules and `00-decisions/OPEN_QUESTIONS.md`, which must stay identical.

## Reading order

1. `00-decisions/DECISIONS.md` — what changed from the brief and why
2. `00-decisions/OPEN_QUESTIONS.md` — assumptions and questions for the owner
3. `01-product/PRODUCT_OVERVIEW.md` → `PRD.md`
4. `02-domain/WORKFLOW_STATE_MACHINES.md` → `AUTHORIZATION_MATRIX.md`
5. `03-mobile/FLUTTER_ARCHITECTURE.md` → `STATE_MANAGEMENT_GETX.md` → `OFFLINE_SYNC_DESIGN.md`
6. `04-design/DESIGN_SYSTEM.md` → `UI_SKILLS_PLAYBOOK.md`
7. `05-delivery/DEVELOPMENT_ROADMAP.md`

## Files

| Folder | File | Covers (brief §14 deliverable) |
|---|---|---|
| 00-decisions | DECISIONS.md | ADRs (GetX, flavors, local-first, IDs, sync, tokens…) |
| | OPEN_QUESTIONS.md | Assumptions A-01…A-20, questions Q-01…Q-21 |
| 01-product | PRODUCT_OVERVIEW.md | PRODUCT_OVERVIEW + glossary |
| | PRD.md | PRD + SCOPE_AND_NON_GOALS + NFRs + MVP boundary |
| | PERSONAS_AND_JOURNEYS.md | USER_PERSONAS + USER_JOURNEY |
| | USER_STORIES.md | USER_STORIES + USE_CASES + ACCEPTANCE_CRITERIA |
| | BUSINESS_RULES.md | BUSINESS_RULES |
| 02-domain | DOMAIN_MODEL.md | Domain model (mobile view of ERD) |
| | WORKFLOW_STATE_MACHINES.md | WORKFLOW_STATE_MACHINES |
| | AUTHORIZATION_MATRIX.md | AUTHORIZATION_MATRIX |
| | API_CONTRACT_MOBILE.md | How mobile consumes the backend API (Postman collection is the source) |
| 03-mobile | FLUTTER_ARCHITECTURE.md | FLUTTER_ARCHITECTURE + APP_STRUCTURE + SYSTEM_ARCHITECTURE (mobile) |
| | STATE_MANAGEMENT_GETX.md | STATE_MANAGEMENT |
| | FLAVOR_CONFIGURATION.md | FLAVOR_CONFIGURATION |
| | NAVIGATION_SPECIFICATION.md | NAVIGATION_SPECIFICATION |
| | OFFLINE_SYNC_DESIGN.md | OFFLINE_SYNC_DESIGN |
| | SECURITY_MOBILE.md | SECURITY_REQUIREMENTS (mobile) |
| 04-design | DESIGN_SYSTEM.md | DESIGN_SYSTEM (contrast-validated) |
| | RESPONSIVE_LAYOUT.md | Responsive behaviour |
| | COMPONENT_GUIDELINES.md | COMPONENT_GUIDELINES |
| | SCREEN_INVENTORY.md | Information architecture + screen inventory |
| | UI_SKILLS_PLAYBOOK.md | How the three mandatory UI skills are applied |
| 05-delivery | DEVELOPMENT_ROADMAP.md | DEVELOPMENT_ROADMAP + implementation tasks |
| | TESTING_STRATEGY.md | TESTING_STRATEGY + TEST_CASES (scenario mapping) |
| | CI_CD_MOBILE.md | CI_CD_STRATEGY (mobile) |
| source | MASTER_BRIEF.md | Original master product definition |

Also at repo root: `CLAUDE.md` (agent instructions) and `design-system/avenor/MASTER.md` (ui-ux-pro-max retrieval file).
