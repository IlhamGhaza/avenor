# AVENOR Mobile — Design System

**Direction (brand revision, `docs/source/BRAND_REVISION_AVENOR.md`):** Architectural Warmth — Premium, Minimal, Precise.
The brand revision is authoritative for name, palette and visual direction; it replaces brief §8 (old navy/ivory/brass palette — do not reuse). Functional and technical requirements are unchanged.

**Produced with:** `frontend-design` (design plan → review against generic defaults → revise), `ui-ux-pro-max` (`--design-system` query "premium architectural warm minimal enterprise mobile inspection", Flutter stack rules, app pre-delivery checklist) and the transferable rules of `taste-skill`. How to keep using them: `UI_SKILLS_PLAYBOOK.md`.

Where the skills suggested something different (ui-ux-pro-max proposed stone black + gold `#A16207`), **the brand wins**; only their structural rules were adopted (style: Minimalism & Swiss).

---

## 1. Design plan

**Subject:** quality control of buildings before they are handed to buyers. The vernacular is the architect's and the finishing contractor's: limestone and stone samples, material swatch boards, drawing title blocks, dimension lines, measuring tapes, stamps of approval.

**Audience and job:** people standing in an unfinished room with a phone in one hand. The interface's job is to make the next correct action obvious and to make the record trustworthy.

**Color:** Limestone `#F4F0E8` is the ground (≈60%). Warm Charcoal `#302B28` carries structure — text, navigation, headers, dark surfaces (≈30%). Burnished Copper `#A65F3F` marks *the one thing to do or the place you are*: the primary action, the selected destination, the progress marker (≈10%, used sparingly). Stone Taupe `#D8CFC2` draws hairlines and secondary surfaces; Warm Gray `#6E6258` carries metadata; Porcelain `#FFFFFF` is the surface of things you act on. Semantic colors are for status only.

**Type:** Inter only. Personality comes from discipline: tabular figures wherever numbers matter, tight tracking on headings, unit and defect codes set large in Inter SemiBold as the screen's anchor.

**Layout:** sample-board. Limestone background; content grouped in Porcelain **sections** separated by Stone Taupe hairlines, not a grid of identical cards. Left-aligned; one consistent 16/24 dp gutter (equal left/right edges). Corners are restrained (8–16 dp) — not pill-shaped (brand: avoid excessively rounded components).

```
Compact — unit header as a title block
┌──────────────────────────────────────┐
│ ←  Unit 1203                    ⋮    │  H1 charcoal, tnum
│    Tower A, Floor 12                 │  body, warm gray
│ ├─┬─┬─┬─┬─┬─┬─┬─┬─┬─┼─┬─┬─┬─┬─┬─┬─┤  │  progress ruler (taupe ticks)
│ 34 / 52 answered   ▲ copper marker   │
├──────────────────────────────────────┤
│ Kitchen                        6 / 8 │  section header (room)
│ ─────────────────────────────────── │  stone taupe hairline
│ Wall finish is even          ✓ ✕ –   │  one-tap answers (48 dp)
│ Tiles have no cracks         ✓ ✕ –   │
├──────────────────────────────────────┤
│ [      Submit inspection       ]     │  copper CTA, white label
└──────────────────────────────────────┘
```

**Principles**
1. *Spend boldness once:* the **progress ruler** (measuring-tape scale with a copper marker) is AVENOR's signature. It appears for checklist progress, SLA time-to-deadline and handover readiness. Everything else stays quiet.
2. *Copper is scarce:* one copper element per view region — the primary CTA **or** the selected indicator **or** the ruler marker in focus. Secondary buttons are charcoal outline; links are charcoal underline; icons are charcoal/warm gray.
3. *The record is the product:* evidence, codes, timestamps and who-did-what are typographically first-class, never faint fine print.
4. *Status is shape + word + color* — never color alone.
5. *Material, not decoration:* flat surfaces, hairline structure, no gradients, no textures, one elevation level for sheets and the FAB.

### 1.1 Review against generic defaults (frontend-design step)

| Generic default the skill warns about | Risk here | Decision |
|---|---|---|
| Warm cream background + serif display + terracotta/clay accent | **High** — Limestone `#F4F0E8` and Copper `#A65F3F` sit close to this cliché | The palette is the approved brand (brand wins). De-clichéd by: no serif display (Inter only), charcoal as the structural 30% (navigation, headers, dark surfaces), copper restricted to action/selection (never decorative washes or headline accents), squarer corners, no illustration style |
| SaaS card kit: identical rounded cards, same shadow | Likely in dashboards and lists | Sectioned rows with taupe hairlines; cards only for actionable tiles; radius varies by hierarchy (8/10/14/16) |
| Accenting a single word in a headline | Tempting with copper | Banned — copper never colors headline words |
| Tracked ALL-CAPS eyebrow labels | Common in "premium" UIs | Banned; sentence-case H3 section headers |
| Meta strings joined with middle dots ("A · B · C") | Tempting for locations | Two-line title block ("Unit 1203" / "Tower A, Floor 12") |
| Monospace for small data labels | Tempting for codes | Inter with tabular figures |
| Big number + small label + gradient tiles | Dashboards | Tiles: number, one sentence, destination; no gradients, no decorative charts (brief §9, brand §2) |
| Scattered entrance animations | — | Motion only answers user actions; one signature moment (inspection submitted) |

## 2. Color tokens

### 2.1 Brand palette (brand revision §3, unchanged)

| Token | Hex | Role |
|---|---|---|
| `brand.limestone` | `#F4F0E8` | Main background (light), large areas |
| `brand.charcoal` | `#302B28` | Primary brand color: text, navigation, structural elements, dark surfaces |
| `brand.copper` | `#A65F3F` | Primary CTA fill, selected indicators, key highlights |
| `brand.stoneTaupe` | `#D8CFC2` | Dividers, secondary surfaces (decorative contrast) |
| `brand.warmGray` | `#6E6258` | Secondary text, metadata |
| `brand.porcelain` | `#FFFFFF` | Cards, sheets, dialogs, elevated content |

### 2.2 Semantic roles (Flutter `ThemeExtension<KColors>`)

| Role token | Light | Dark | Notes |
|---|---|---|---|
| `background` | `#F4F0E8` | `#211F1D` | brand |
| `surface` | `#FFFFFF` | `#2D2926` | brand |
| `surfaceElevated` | `#FFFFFF` + shadow | `#39332F` | brand dark "Elevated Surface" |
| `surfaceSecondary` | `#D8CFC2` @ 35% over limestone → `#EAE3D8` | `#26231F` *(proposed)* | grouped backgrounds, selected rows |
| `textPrimary` | `#302B28` | `#F4F0E8` | 12.30 / 14.45 : 1 |
| `textSecondary` | `#6E6258` | `#C0B5A9` | 5.20 on limestone / 7.16 on dark surface |
| `structural` | `#302B28` | `#F4F0E8` | nav icons, outline buttons, app bars on dark headers |
| `primaryAction` (CTA fill) | `#A65F3F` | `#D08A66` | brand |
| `onPrimaryAction` | `#FFFFFF` | `#211F1D` | 4.85 / 5.87 : 1 |
| `primaryActionPressed` | `#8E4F33` *(proposed)* | `#DB9C7C` *(proposed)* | white on `#8E4F33` 6.33; `#211F1D` on `#DB9C7C` 7.09 |
| `accentText` | `#9B5638` | `#D08A66` | copper-toned text/links; brand §6 variant |
| `selectedIndicator` | `#A65F3F` | `#D08A66` | ≥ 3:1 vs its background (4.27 on limestone; on charcoal use `#D08A66`, 5.00) |
| `divider` | `#D8CFC2` | `#514840` | decorative only (< 3:1 by design) |
| `controlBorder` | `#8F8274` *(new)* | `#83766A` *(new)* | input/checkbox boundaries need ≥ 3:1 (see §4) |
| `focusRing` | `#A65F3F` 2 dp + 1 dp porcelain gap | `#D08A66` | visible on all surfaces |
| `scrim` | `#302B28` @ 48% | `#000000` @ 60% | modals/sheets |

### 2.3 Status & severity (brand revision §5 bases + measured text variants)

Each status has a **base** (icons, bars, dots on Porcelain), a **text/fill** variant (≥ 4.5:1 on Limestone and Porcelain; white text on it ≥ 4.5:1) and a **tint** (subtle badge background with the text variant on top).

| Status | Base (brand) | Text / Fill (light) | Tint (light) | Dark (text & icon) |
|---|---|---|---|---|
| Success — verified, closed, synced | `#16A34A` | `#147A3A` | `#F0F9F3` | `#4ADE80` |
| Warning — pending, approaching deadline | `#D97706` | `#A3480A` | `#FDF5EC` | `#FBBF24` |
| Danger — critical, overdue, failed | `#DC2626` | `#B91C1C` | `#FBE9E9` | `#F87171` (on elevated: `#FCA5A5`) |
| Information — assigned, informational | `#2563EB` | `#1D4ED8` | `#E8EFFC` | `#60A5FA` |

| Severity | Base (brand) | Text / Fill (light) | Shape (with label, never alone) | Dark |
|---|---|---|---|---|
| Critical | `#DC2626` | `#B91C1C` | filled octagon `octagon-alert` | `#F87171` |
| Major | `#EA580C` | `#C2410C` | filled triangle `triangle-alert` | `#FB923C` |
| Minor | `#D97706` | `#A3480A` | circle `circle-alert` | `#FBBF24` |
| Cosmetic | `#64748B` | `#475569` | outlined diamond `diamond` | `#94A3B8` |

Note: Major (orange) and Copper are neighbours in hue. Copper never appears as a status color, and severity is always shape + label, so they are not confused; avoid placing a copper CTA directly inside a Major badge row.

## 3. Sync status (brief §4.8 states)

| State | Icon (Lucide) | Label (en / id) | Color role |
|---|---|---|---|
| Local Only | `smartphone` | Draft on this phone / Draf di ponsel ini | textSecondary |
| Pending Sync | `cloud-upload` | Waiting to sync / Menunggu sinkron | warning text |
| Syncing | animated `refresh-cw` (static if reduced motion) | Syncing / Menyinkronkan | info text |
| Synced | `cloud-check` | Synced / Tersinkron — detail views only; lists show nothing when synced | success text |
| Failed | `cloud-alert` | Not synced, tap to see why / Gagal sinkron, ketuk untuk detail | danger text |
| Conflict Detected | `git-compare` | Needs your decision / Perlu keputusan Anda | danger text |

## 4. Measured contrast (WCAG 2.2) — brand revision §6 requires checking every pairing

Measured with the WCAG relative-luminance formula. **AA** = ≥ 4.5 (normal text). **3:1** = large text / UI components only.

| Foreground → background | Ratio | Verdict | Use |
|---|---:|---|---|
| Charcoal → Limestone / Porcelain / Stone Taupe | 12.30 / 13.98 / 9.07 | AA | text everywhere |
| Porcelain / Limestone → Charcoal | 13.98 / 12.30 | AA | text on charcoal headers/nav |
| Warm Gray → Limestone / Porcelain | 5.20 / 5.91 | AA | secondary text |
| Warm Gray → Stone Taupe | **3.84** | 3:1 only | no secondary text on taupe surfaces; use charcoal |
| White → Copper (CTA) | 4.85 | AA | primary button label (matches brand §6) |
| Copper → Porcelain | 4.85 | AA | copper text allowed on white surfaces |
| Copper → Limestone | **4.27** | 3:1 only | indicators/focus/icons OK; normal text uses `#9B5638` |
| `#9B5638` → Limestone / Porcelain | 4.89 / 5.55 | AA | `accentText` (brand §6) |
| Copper → Charcoal | **2.88** | fails | never copper on charcoal; use dark accent `#D08A66` (5.00) |
| White → pressed `#8E4F33` | 6.33 | AA | pressed CTA |
| Stone Taupe → Porcelain / Limestone | 1.54 / 1.36 | decorative | dividers only — **not** an input boundary |
| Control border `#8F8274` → Porcelain / Limestone | 3.74 / 3.29 | 3:1 | input outlines, checkboxes |
| Dark text `#F4F0E8` → bg / surface / elevated | 14.45 / 12.68 / 10.94 | AA | |
| Dark secondary `#C0B5A9` → bg / surface / elevated | 8.15 / 7.16 / 6.17 | AA | |
| Dark accent `#D08A66` → bg / surface | 5.87 / 5.15 | AA | accent text in dark |
| Dark accent → elevated `#39332F` | **4.45** | 3:1 only | on elevated surfaces: icons/indicators only |
| `#211F1D` → dark accent (dark CTA) | 5.87 | AA | dark-mode primary button label |
| White → dark accent | **2.80** | fails | never white text on `#D08A66` |
| Dark border `#514840` → surface / bg | 1.61 / 1.84 | decorative | dividers; controls use `#83766A` (3.27 / 3.73) |
| Success / Warning base → Limestone | **2.90 / 2.80** | fails | status icons on limestone use text variants |
| Danger / Info / Major / Cosmetic base → Limestone | 4.25 / 4.55 / 3.13 / 4.19 | 3:1+ | icons; text uses variants below |
| `#147A3A` / `#A3480A` / `#B91C1C` / `#1D4ED8` / `#C2410C` / `#475569` → Limestone | 4.77 / 5.30 / 5.69 / 5.90 / 4.56 / 6.67 | AA | status & severity text |
| Text variants on their tints (success / warning / danger / info) | 5.05 / 5.57 / 5.53 / 5.80 | AA | badges |
| Charcoal / Warm Gray → surfaceSecondary `#EAE3D8` | 10.97 / 4.64 | AA | selected rows, grouped backgrounds |
| Dark text / secondary → `#26231F` | 13.76 / 7.76 | AA | dark surfaceSecondary |
| `#FCA5A5` → dark elevated | 6.55 | AA | danger text on elevated dark surfaces |
| `#211F1D` → dark pressed `#DB9C7C` | 7.09 | AA | dark pressed CTA (lighter on press) |
| Dark status `#4ADE80` / `#FBBF24` / `#F87171` / `#60A5FA` / `#FB923C` / `#94A3B8` → surface | 8.27 / 8.64 / 5.21 / 5.67 / 6.37 / 5.62 | AA | |
| Dark danger `#F87171` → elevated | **4.496** | just below AA | use `#FCA5A5` on elevated surfaces (6.55) |

Brand hexes are unchanged. Additions are role variants: `controlBorder` (light & dark), `primaryActionPressed`, `surfaceSecondary`, darker status text variants (`#147A3A`, `#A3480A`) and the elevated-surface danger tint. **These need brand-owner sign-off (Q-14).** The brand's own note that Stone Taupe is used for input outlines conflicts with WCAG 1.4.11 (1.54:1); the proposal keeps Stone Taupe for dividers and uses `#8F8274` (same hue family, darker) for input boundaries.

`tool/contrast_check.dart` (unit test) asserts every row above and must be updated with any token change.

## 5. Typography (brand revision §7)

Font: **Inter**, bundled (ADR-011). Weights 400, 500, 600, 700 only.

| Token | Size / line height (sp) | Weight | Tracking | Use |
|---|---|---|---|---|
| `display` | 32 / 40 | 700 | −0.5 | Owner home unit code, rare empty-state headline |
| `h1` | 24 / 32 | 700 | −0.3 | Screen titles, unit/defect code in title block |
| `h2` | 20 / 28 | 600 | −0.2 | Section titles in detail screens |
| `h3` | 18 / 26 | 600 | −0.1 | Group headers (rooms, categories) |
| `bodyLarge` | 16 / 24 | 400 | 0 | Default body on phones, checklist item text |
| `body` | 14 / 20 | 400 | 0 | Dense lists, secondary lines |
| `label` | 14 / 20 | 500 | +0.1 | Buttons, chips, tabs (sentence case) |
| `caption` | 12 / 16 | 400 | +0.1 | Timestamps, helper text (never below 12) |
| `metric` | 28 / 32 | 600 | −0.3 | Dashboard numbers — `FontFeature.tabularFigures()` |

Rules: tabular figures on metrics, countdowns, codes, counts, tables · sentence case everywhere · list titles max 2 lines then ellipsis · tablet line length ≤ 72 characters · scales with `MediaQuery.textScalerOf` to 200% without clipping.

## 6. Spacing, radii, elevation, iconography (brand revision §8)

| Spacing token | dp | | Radius token | dp | Use |
|---|---|---|---|---|---|
| `space.4` | 4 | micro | `radius.xs` | 8 | chips, badges, tags |
| `space.8` | 8 | compact | `radius.sm` | 10 | buttons, inputs, segmented controls |
| `space.12` | 12 | row padding | `radius.md` | 14 | tiles, cards, thumbnails |
| `space.16` | 16 | standard / phone gutter | `radius.lg` | 16 | bottom sheets (top corners), dialogs |
| `space.24` | 24 | section / tablet gutter | `radius.full` | — | avatars, FAB, ruler marker only |
| `space.32` | 32 | major | | | |
| `space.48` | 48 | large-screen section | | | |

- **Heights:** buttons 48 (compact) / 52 dp (primary on phones); inputs 56 dp; list rows ≥ 56 dp; answer buttons ≥ 48×48, 56 recommended on the checklist.
- **Buttons:** primary = copper fill + white label (one per region); secondary = porcelain fill + 1 dp charcoal border + charcoal label; tertiary = charcoal text; destructive = danger text variant (outline) or fill `#B91C1C` with white.
- **Navigation:** Compact bottom bar on Porcelain with charcoal icons/labels and a copper selected indicator (pill 8 dp radius, not fully rounded); Medium+ rail on Porcelain, same rule. App bars: Limestone with charcoal titles; detail headers may use a Charcoal band with Limestone text (dark surface) — then selected/accent elements switch to `#D08A66`.
- **Elevation:** level 0 by default; level 1 for bottom sheets, FAB, sticky submit bar (shadow `charcoal @ 8%, blur 16, y 4`); dark mode uses `surfaceElevated #39332F` instead of shadows.
- **Icons:** Lucide only, stroke 1.75 at 24 dp; sizes 16/20/24; outline everywhere except Critical/Major severity shapes. No emoji. Icon-only buttons have tooltips and semantic labels.

## 7. Motion

| Token | Duration | Curve | Use |
|---|---|---|---|
| `motion.fast` | 120 ms | `easeOut` | press feedback, toggles, chip selection |
| `motion.standard` | 200 ms | `easeOutCubic` | expand/collapse, tab switch, sheet in |
| `motion.exit` | 150 ms | `easeIn` | sheet/dialog out |
| `motion.emphasis` | 320 ms | `easeOutCubic` | the signature moment only |

- Pressed feedback within 100 ms on every tappable, never layout-shifting.
- **Signature moment:** when an inspection is submitted, the ruler's copper marker slides to the end and a small "Submitted" stamp settles in (320 ms). Once per submission; skipped under reduced motion.
- No looping or ambient animation except the syncing icon (static under reduced motion).

## 8. Light & dark themes

Dark mode is designed, not inverted (brand §4): warm near-black `#211F1D` (never pure black) < surface `#2D2926` < elevated `#39332F`; text Limestone `#F4F0E8`, secondary `#C0B5A9`; the lighter copper `#D08A66` replaces Burnished Copper for accents and CTA fills (with `#211F1D` label); semantic colors switch to their lighter variants; shadows are replaced by surface steps. Photos are never dimmed or tinted. Theme follows the system; manual override in More → Appearance. Field onboarding suggests Light outdoors.

## 9. App icon & splash (when implemented)

- Icon: AVENOR mark in Limestone on a Warm Charcoal square for **Field**; mark in Burnished Copper on Warm Charcoal for **Admin** (distinguishable on a home screen; dev/stg variants add a band, see `FLAVOR_CONFIGURATION.md`). Verify mark-to-background contrast ≥ 3:1 (Limestone on Charcoal 12.30; Copper on Charcoal 2.88 is too low → Admin mark uses `#D08A66` on Charcoal, 5.00).
- Splash: Limestone background (light) / `#211F1D` (dark), centered mark, no tagline animation.

## 10. Flutter implementation

```dart
@immutable
class KColors extends ThemeExtension<KColors> {
  const KColors({
    required this.background, required this.surface, required this.surfaceElevated,
    required this.surfaceSecondary, required this.textPrimary, required this.textSecondary,
    required this.structural, required this.primaryAction, required this.onPrimaryAction,
    required this.primaryActionPressed, required this.accentText, required this.selectedIndicator,
    required this.divider, required this.controlBorder,
    required this.success, required this.successText, required this.warning, required this.warningText,
    required this.danger, required this.dangerText, required this.info, required this.infoText,
  });
  final Color background, surface, surfaceElevated, surfaceSecondary, textPrimary, textSecondary,
      structural, primaryAction, onPrimaryAction, primaryActionPressed, accentText, selectedIndicator,
      divider, controlBorder, success, successText, warning, warningText, danger, dangerText, info, infoText;

  static const light = KColors(
    background: Color(0xFFF4F0E8), surface: Color(0xFFFFFFFF), surfaceElevated: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFEAE3D8), textPrimary: Color(0xFF302B28), textSecondary: Color(0xFF6E6258),
    structural: Color(0xFF302B28), primaryAction: Color(0xFFA65F3F), onPrimaryAction: Color(0xFFFFFFFF),
    primaryActionPressed: Color(0xFF8E4F33), accentText: Color(0xFF9B5638), selectedIndicator: Color(0xFFA65F3F),
    divider: Color(0xFFD8CFC2), controlBorder: Color(0xFF8F8274),
    success: Color(0xFF16A34A), successText: Color(0xFF147A3A), warning: Color(0xFFD97706), warningText: Color(0xFFA3480A),
    danger: Color(0xFFDC2626), dangerText: Color(0xFFB91C1C), info: Color(0xFF2563EB), infoText: Color(0xFF1D4ED8),
  );

  static const dark = KColors(
    background: Color(0xFF211F1D), surface: Color(0xFF2D2926), surfaceElevated: Color(0xFF39332F),
    surfaceSecondary: Color(0xFF26231F), textPrimary: Color(0xFFF4F0E8), textSecondary: Color(0xFFC0B5A9),
    structural: Color(0xFFF4F0E8), primaryAction: Color(0xFFD08A66), onPrimaryAction: Color(0xFF211F1D),
    primaryActionPressed: Color(0xFFDB9C7C), accentText: Color(0xFFD08A66), selectedIndicator: Color(0xFFD08A66),
    divider: Color(0xFF514840), controlBorder: Color(0xFF83766A),
    success: Color(0xFF4ADE80), successText: Color(0xFF4ADE80), warning: Color(0xFFFBBF24), warningText: Color(0xFFFBBF24),
    danger: Color(0xFFF87171), dangerText: Color(0xFFF87171), info: Color(0xFF60A5FA), infoText: Color(0xFF60A5FA),
  );

  @override
  KColors copyWith() => this;
  @override
  KColors lerp(KColors? other, double t) => t < .5 ? this : (other ?? this);
}

extension KThemeX on BuildContext {
  KColors get kColors => Theme.of(this).extension<KColors>()!;
}
```

`ThemeData` is built in `design_system/theme/avenor_theme.dart` from these tokens (`ColorScheme.fromSeed` is **not** used — it would generate off-brand tones). Widgets read colors only via `context.kColors` / `Theme.of(context)`; CI rejects `Color(0x…)` outside `design_system/tokens/` (brand §9: centralized tokens).

## 11. Copy voice (frontend-design + taste-skill rules)

- Name things the way users do: "Repair tasks", not "Assignments queue"; "Waiting to sync", not "Outbox pending".
- Buttons are verb + object and keep their name through the flow: **Submit inspection** → "Inspection submitted"; **Verify repair** → "Repair verified"; **Reject repair** → "Repair rejected".
- Errors say what happened and what to do, without apologizing: "Couldn't upload 3 photos. They're saved on this phone and will retry when you're online."
- Empty states invite action: "No defects in this unit yet. Report one from any failed checklist item."
- Sentence case; no exclamation marks; plain words on owner screens ("Repaired and checked", not "Verified").
- Premium means calm and exact, not ornate: no superlatives, no marketing tone inside the app.
- Indonesian copy is written natively with a fixed glossary; the Indonesian word for "Defect" is to be confirmed by the owner (Q-13); working term: *Temuan*.
