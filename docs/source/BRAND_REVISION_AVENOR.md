# AVENOR — Brand Revision
**Document Type:** Brand Identity Revision  
**Revision Scope:** Name and Visual Identity Only  
**Status:** Approved Direction

## 1. Purpose

This document contains the approved branding revisions for the existing KENSORA project.

The project name is changed from **KENSORA** to **AVENOR**.

The visual identity is also revised to establish a distinct premium, minimal, and professional appearance.

This revision is intentionally limited to branding.

## 2. Brand Identity

**Product Name:** AVENOR

**Product Category:** Building Handover & Quality Assurance Platform

**Brand Direction:** Architectural Warmth — Premium, Minimal, Precise.

### Brand Personality

AVENOR should communicate:

- **Precision:** Every inspection detail matters.
- **Reliability:** A dependable platform for building handover and quality assurance.
- **Professionalism:** Designed for real-world construction and property workflows.
- **Architectural Elegance:** Inspired by premium architectural materials and contemporary interior design.
- **Clarity:** Information should be easy to understand, scan, and act upon.

### Visual Characteristics

The interface should feel:

- Premium without being extravagant.
- Minimal without looking empty.
- Architectural without looking like a generic construction application.
- Professional without feeling overly corporate.
- Modern, structured, and visually consistent.

Avoid:
- Generic construction application aesthetics.
- Excessive gradients and decorative effects.
- Overuse of accent colors.
- Excessively rounded components.
- Unnecessary visual complexity.
- Blue or green as primary brand colors.

## 3. Official Color Palette

AVENOR adopts a warm architectural palette inspired by limestone, natural stone, warm charcoal, and burnished copper.

### 3.1 Primary Brand Palette

| Color | Hex | Role |
|---|---|---|
| Limestone | `#F4F0E8` | Main background |
| Warm Charcoal | `#302B28` | Primary brand color, text, navigation |
| Burnished Copper | `#A65F3F` | Accent, primary CTA, highlights |
| Stone Taupe | `#D8CFC2` | Borders, dividers, secondary surfaces |
| Warm Gray | `#6E6258` | Secondary text |
| Porcelain | `#FFFFFF` | Cards and elevated surfaces |

### 3.2 Color Distribution — 60/30/10 Rule

Use the 60–30–10 principle as the general visual composition guideline.

| Proportion | Color | Application |
|---|---|---|
| 60% | Limestone | Main backgrounds and large surfaces |
| 30% | Warm Charcoal | Navigation, structural elements, typography, contrast |
| 10% | Burnished Copper | Primary actions, highlights, selected states |

Important:
- The 60–30–10 rule is a visual distribution guideline, not a restriction to only three colors.
- Neutral and semantic colors remain available for functional UI requirements.
- Do not force the proportions onto every individual component or screen.

### 3.3 Color Usage Rules

**Limestone**
- Default light-mode background.
- Main page background.
- Large content areas.

**Warm Charcoal**
- Primary typography.
- Navigation and important structural elements.
- Strong contrast elements.
- Primary dark surfaces.

**Burnished Copper**
- Primary CTA.
- Selected navigation indicators.
- Important interactive highlights.
- Limited decorative accents.

**Stone Taupe**
- Borders and dividers.
- Input outlines.
- Secondary surfaces.

**Warm Gray**
- Supporting text.
- Metadata.
- Secondary labels.

**Porcelain**
- Cards.
- Modal surfaces.
- Elevated content areas.

Do not use Burnished Copper for every interactive component. Preserve its visual importance through selective application.

## 4. Dark Mode Palette

Dark mode must be designed intentionally rather than simply inverting the light-mode colors.

| Color Role | Hex |
|---|---|
| Main Background | `#211F1D` |
| Surface | `#2D2926` |
| Elevated Surface | `#39332F` |
| Primary Text | `#F4F0E8` |
| Secondary Text | `#C0B5A9` |
| Border | `#514840` |
| Accent | `#D08A66` |

Dark-mode requirements:
- Maintain clear surface hierarchy.
- Avoid pure black as the dominant background.
- Preserve readable typography.
- Use the lighter copper accent for dark surfaces.
- Maintain consistent semantic status colors.

## 5. Semantic Colors

Semantic colors are functional colors and are not part of the primary brand identity.

| Status | Color | Hex |
|---|---|---|
| Success | Green | `#16A34A` |
| Warning | Amber | `#D97706` |
| Danger | Red | `#DC2626` |
| Information | Blue | `#2563EB` |

These colors may be used where their functional meaning is necessary.

### Defect Severity Mapping

| Severity | Color | Hex |
|---|---|---|
| Critical | Red | `#DC2626` |
| Major | Orange | `#EA580C` |
| Minor | Amber | `#D97706` |
| Cosmetic | Gray | `#64748B` |

Requirements:
- Never rely on color alone to communicate status.
- Include text labels and appropriate icons.
- Maintain sufficient contrast.
- Keep severity colors consistent across all modules.

## 6. Accessibility and Contrast

AVENOR must follow WCAG 2.2 AA accessibility principles.

Minimum contrast targets:
- Normal text: 4.5:1.
- Large text: 3:1.
- UI components and meaningful graphical elements: 3:1 where applicable.

Important color combinations:
- White text on Burnished Copper `#A65F3F` is approximately 4.85:1.
- For normal-sized Copper text on Limestone, use the darker variant `#9B5638`, approximately 4.89:1.

Additional requirements:
- Avoid low-contrast secondary text.
- Do not communicate critical information through color alone.
- Provide clear focus and selected states.
- Maintain readable typography in both themes.

All final component combinations must be checked rather than assuming every palette pairing is accessible.

## 7. Typography

Use **Inter** as the primary typeface.

| Style | Size | Weight |
|---|---:|---:|
| Display | 32px | 700 |
| H1 | 24px | 700 |
| H2 | 20px | 600 |
| H3 | 18px | 600 |
| Body | 14–16px | 400 |
| Caption | 12px | 400 |

Typography requirements:
- Prioritize readability and information hierarchy.
- Avoid excessive font-weight variation.
- Use consistent typography tokens.
- Support dynamic text scaling where practical.

## 8. UI Design Principles

Maintain these design principles across all mobile screens:

### Layout
- Use an 8pt spacing grid.
- Maintain consistent content alignment.
- Prioritize information hierarchy.
- Avoid unnecessary visual clutter.

### Components
- Standard border radius: 8–12px.
- Card radius: 12–16px.
- Button height: 48–52dp.
- Input height: 48–56dp.
- Use subtle shadows only when elevation is necessary.

### Interaction
- Clearly distinguish default, pressed, focused, disabled, loading, and selected states.
- Provide immediate and meaningful feedback.
- Use consistent interaction patterns.
- Prevent ambiguous destructive actions.

### Responsive Design
- Support different mobile screen sizes.
- Respect system text scaling.
- Avoid fixed-width layouts that break on smaller screens.
- Maintain consistent spacing and hierarchy.

## 9. Branding Implementation Rules

The AI agent must apply the new branding consistently to:

- Application theme.
- Color tokens.
- Typography tokens.
- Buttons and inputs.
- Navigation components.
- Cards and surfaces.
- Dialogs and bottom sheets.
- Inspection screens.
- Defect management screens.
- Repair workflow screens.
- Digital handover screens.
- Dashboard and analytics screens.
- Empty, loading, error, and success states.
- Light and dark modes.
- App icon and splash screen, when those assets are part of the implementation.

Use centralized design tokens. Do not hardcode brand colors independently across multiple features.

## 10. Scope and Change Restrictions

This revision changes only:

1. Project name: KENSORA → AVENOR.
2. Brand direction and visual identity.
3. Primary and supporting color palettes.
4. Related design tokens and branding references.

The following must remain unchanged:

- Product functionality and feature scope.
- User roles and permissions.
- Backend architecture and technology decisions.
- Flutter architecture and technology decisions.
- Database and API requirements.
- Offline-first strategy.
- Security requirements.
- Testing requirements.
- Development roadmap.
- Existing business workflows.

Do not remove, simplify, or redesign existing functional requirements as part of this branding revision.

## 11. Instructions for AI Agents

When this document is provided alongside the original `KENSORA_MASTER_BRIEF.md`:

1. Treat this document as the authoritative source for the revised brand name and visual identity.
2. Replace all project branding references from KENSORA to AVENOR in relevant project documentation.
3. Apply the new color palette and design direction.
4. Preserve all existing functional and technical requirements.
5. Do not introduce new features or change the architecture.
6. Do not reuse the old navy, ivory, and brass brand palette.
7. Use centralized theme and design tokens.
8. Verify accessibility and color contrast before finalizing UI implementations.

**Final Brand Definition**

AVENOR is a premium, minimal, and professional Building Handover & Quality Assurance Platform.

Its visual identity is defined by warm architectural materials, limestone neutrals, warm charcoal, and burnished copper accents.

**Architectural Warmth — Premium, Minimal, Precise.**