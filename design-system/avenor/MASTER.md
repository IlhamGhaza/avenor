# AVENOR — Design System Master (ui-ux-pro-max retrieval file)

> Source of truth: `docs/04-design/DESIGN_SYSTEM.md`; brand authority: `docs/source/BRAND_REVISION_AVENOR.md`. This file exists so the ui-ux-pro-max skill finds the project's master rules. Do **not** regenerate it with `--persist --force` — brand tokens below override any generated palette.

- **Product:** AVENOR — Building Handover & Quality Assurance Platform (B2B, construction / property QA)
- **Platform / stack:** Flutter mobile (phones + tablets), GetX; two app flavors (Field, Admin)
- **Style:** Minimalism & Swiss — "Architectural Warmth: Premium, Minimal, Precise"
- **Dials:** variance 3 · motion 3 · density 7
- **Distribution:** 60% Limestone · 30% Warm Charcoal · 10% Burnished Copper (guideline, not per-screen rule)

## Colors (light / dark)

| Role | Light | Dark |
|---|---|---|
| Background | #F4F0E8 | #211F1D |
| Surface | #FFFFFF | #2D2926 |
| Elevated surface | #FFFFFF + shadow | #39332F |
| Text / structural | #302B28 | #F4F0E8 |
| Text secondary | #6E6258 | #C0B5A9 |
| Primary action (CTA fill) / on | #A65F3F / #FFFFFF | #D08A66 / #211F1D |
| Accent text | #9B5638 | #D08A66 |
| Selected indicator | #A65F3F | #D08A66 |
| Divider (decorative) | #D8CFC2 | #514840 |
| Control border | #8F8274 | #83766A |
| Success base / text | #16A34A / #147A3A | #4ADE80 |
| Warning base / text | #D97706 / #A3480A | #FBBF24 |
| Danger base / text | #DC2626 / #B91C1C | #F87171 (#FCA5A5 on elevated) |
| Info base / text | #2563EB / #1D4ED8 | #60A5FA |
| Severity text: Critical / Major / Minor / Cosmetic | #B91C1C / #C2410C / #A3480A / #475569 | #F87171 / #FB923C / #FBBF24 / #94A3B8 |

## Typography
Inter (bundled). Display 32/700 · H1 24/700 · H2 20/600 · H3 18/600 · Body 16 & 14/400 · Label 14/500 · Caption 12/400 · Metric 28/600 tabular figures.

## Spacing & shape
8-pt grid (4, 8, 12, 16, 24, 32, 48). Radii: chips 8, controls 10, cards 14, sheets 16 — not pill-shaped. Buttons 48–52 dp, inputs 56 dp, touch targets ≥ 48 dp. Flat surfaces; elevation only for sheets/FAB/sticky bars.

## Signature
`KProgressRuler` — measuring-tape progress with Stone Taupe ticks and a copper marker (checklist progress, SLA, handover readiness). Only bold element.

## Anti-patterns
Copper on every interactive element · copper on charcoal (2.88:1) · copper-colored headline words · Stone Taupe as input outline · gradients/textures · excessively rounded components · blue or green as brand colors · identical card grids with the same shadow · ALL-CAPS eyebrow labels · dot-joined meta strings · monospace data labels · decorative charts · emoji icons · color-only status · placeholder-only labels · reusing the old navy/ivory/brass palette.
