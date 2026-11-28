# AVENOR Mobile — UI Skills Playbook (mandatory)

The owner requires three skills for **all UI work**. This playbook says how each one applies to a Flutter app (two of them were written mainly for web pages), so they are used consistently instead of ritually.

## 0. Install (once per machine, in Claude Code)

```text
/plugin install frontend-design@claude-plugins-official
/plugin marketplace add Leonxlnx/taste-skill
/plugin install taste-skill@taste-skill
/plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
/plugin install ui-ux-pro-max@ui-ux-pro-max-skill
```

Verify with `/plugin` that all three are enabled before starting a UI task.

## 1. When each skill runs

| Moment | frontend-design | ui-ux-pro-max | taste-skill |
|---|---|---|---|
| New screen / component | ✅ design plan + review against generic defaults | ✅ `--domain ux` for the interaction concern + `--stack flutter` | ✅ copy + anti-template rules |
| Changing tokens/theme | ✅ | ✅ re-check contrast (`--domain color`) | — |
| Reviewing a PR with UI | ✅ self-critique section | ✅ **pro-rules Pre-Delivery Checklist** | ✅ "does this look templated?" pass |
| Marketing/landing page (out of current scope) | ✅ | ✅ | ✅ full skill incl. its browser gate |

## 2. frontend-design → how we apply it

1. **Plan first, then code.** For each new screen write a short plan in the screen spec (SCREEN_INVENTORY §5): what the screen is for, the one element that should be memorable (usually nothing new — reuse `KProgressRuler`/`KTitleBlock`), layout sketch for Compact + Expanded.
2. **Review against defaults.** Before coding, check the plan against DESIGN_SYSTEM §1.1 table (card kit, ALL-CAPS eyebrows, dot-joined meta, monospace labels, decorative stat tiles). If the plan matches one, change it and note why.
3. **Restraint.** One bold thing per app (the ruler). Remove one accessory before shipping.
4. **Words are design.** Verb + object buttons, same action name through the flow, errors with a fix, empty states that invite action (DESIGN_SYSTEM §10).
5. **Self-critique with screenshots.** Run the screen (or golden test) at Compact and Expanded, light and dark, and look at the images before calling it done.

## 3. ui-ux-pro-max → how we apply it

Run from the plugin path (`${CLAUDE_PLUGIN_ROOT}/.claude/skills/ui-ux-pro-max/scripts/search.py`).

| Need | Command |
|---|---|
| Re-check the product direction | `search.py "premium architectural warm minimal enterprise mobile inspection" --design-system -p "AVENOR" --variance 3 --motion 3 --density 7` |
| Flutter implementation rules | `search.py "<concern>" --stack flutter` (e.g. `"responsive layout adaptive"`, `"accessibility semantics text scale"`, `"list performance"`) |
| A specific UX concern | `search.py "inline validation error near field" --domain ux` · `"bottom navigation limit back behavior" --domain ux` · `"focus not obscured" --domain ux` |
| Charts (Admin analytics) | `search.py "operational dashboard trend comparison" --domain chart` |

Rules:
- **Brand overrides results.** The tool's palette suggestions (e.g. stone black + gold `#A16207` in the AVENOR run) are ignored; only rules, patterns and checks are adopted. The persisted master file `design-system/avenor/MASTER.md` already points to our brand tokens — never regenerate it with `--force` (the skill itself forbids `--force` without owner approval).
- One query = one intent, 2–5 terms. If a query returns nothing relevant, retry once narrower; otherwise say "no verified match" and use DESIGN_SYSTEM defaults.
- **Before delivering any screen:** go through `references/pro-rules.md` → *Pre-Delivery Checklist* (icons, touch feedback, light/dark contrast, safe areas, accessibility). Paste the checked list into the PR.

Adopted from the first run (2026-11): style **Minimalism & Swiss** (clean, functional, grid-based, high contrast); Flutter rules: `LayoutBuilder` for adaptive layouts, `Theme.of(context)` instead of hardcoded colors/`TextStyle`, `MediaQuery.textScalerOf`, `Semantics` on custom controls, `ValueKey` on list items, `RepaintBoundary` around animations, profile with DevTools before optimizing.

## 4. taste-skill → how we apply it

taste-skill is built for marketing websites (its scripts, photo dealer and finish gate check HTML pages in a browser). **Do not run its gate or dealers on the Flutter app.** Apply its transferable house rules:

| taste-skill rule | AVENOR app translation |
|---|---|
| Show the real thing | Previews, goldens and store screenshots use realistic data: unit codes like `A-1203`, real defect phrasing ("Hairline crack on bathroom wall tile, 30 cm"), real-looking photos of construction finishes — never lorem ipsum or abstract illustrations |
| Equal left and right edges | One gutter per window class (RESPONSIVE_LAYOUT §1) |
| Plain copy with a voice of its own | DESIGN_SYSTEM §10; owner screens in plain words |
| Quiet micro-interactions | Press feedback on every tappable; no tilt, carousels or auto-rotating content |
| One dealt moment per page | One signature moment per app flow (inspection submitted stamp) |
| No caption under every visual | Evidence shows a kind tag (Before/After) and metadata in the viewer — not captions on thumbnails |
| Real icons | One icon family (Lucide), no emoji, no hand-drawn icons |

Use the full skill (including its gate) only if a AVENOR marketing/landing page is ever requested — that would be a separate project, not part of the "no web admin" product.

## 5. Definition of Done for UI tasks

- [ ] Screen spec written (plan + states + copy) and reviewed against generic defaults (frontend-design)
- [ ] ui-ux-pro-max queries for the concerns involved; Pre-Delivery Checklist pasted and all items checked
- [ ] taste-skill translation table respected (realistic data, equal edges, quiet motion)
- [ ] Goldens at Compact + Expanded, light + dark, text scale 1.0 + 2.0
- [ ] Contrast test (`tool/contrast_check.dart`) green
- [ ] TalkBack/VoiceOver smoke test on one device
