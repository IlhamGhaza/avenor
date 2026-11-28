# AVENOR Mobile — Component Guidelines

All components live in `lib/design_system/components/`, prefixed `K` when they wrap a Material widget. Every component: reads tokens only from the theme, supports light/dark, text scale 200%, has semantics labels, has a widget test and a golden test per state.

## 1. Foundations

| Component | Purpose | Key states | Notes |
|---|---|---|---|
| `KStateView<T>` | Renders `ViewState<T>` | loading (skeleton matching the success layout), empty, error (+ retry, ref code), offline, forbidden, success | Every screen uses it — enforces brief §9 states |
| `KEffectListener` | Renders `UiEffect`s (snackbar, dialog, navigation) | — | One per screen |
| `AdaptiveScaffold` | Shell with bottom bar / rail per window size | — | See RESPONSIVE_LAYOUT |
| `ListDetailLayout` | Two-pane on Expanded+, push on Compact | empty-detail placeholder | Keeps selection across resizes |
| `KOfflineBanner` | "You're offline. Showing data saved on this phone (updated 08:12)." | offline, reconnecting | Under app bar, dismiss not allowed while offline |

## 2. Actions

| Component | Variants | Rules |
|---|---|---|
| `KButton` | primary (copper `primaryAction` fill, white label — at most one per region), secondary (porcelain fill, 1 dp charcoal border, charcoal label), tertiary (charcoal text), destructive (`dangerText` fill / outline) | Heights 48/52; label = verb + object; loading replaces label with progress + keeps width; disabled has reduced emphasis *and* `onPressed: null` with helper text explaining why when non-obvious |
| `KIconButton` | standard, filled-tonal | 48 dp hit area; tooltip + semantic label required |
| `KStickyActionBar` | 1–2 buttons pinned bottom (Compact) / inline (Expanded) | Respects safe area and keyboard |
| `KFab` | scan QR, new defect | Only one FAB per screen; extended with label on Medium+ |

## 3. Inputs

| Component | Rules |
|---|---|
| `KTextField` | Visible label above (never placeholder-only), helper text, error text below field, counter for limited fields, `controlBorder` 1 dp (not Stone Taupe), focus ring copper 2 dp |
| `KSelectField` / `KSearchSelect` | Opens bottom sheet (Compact) / menu (Expanded); searchable when > 8 options |
| `KSegmented` | 2–4 options; used for Inspections · Defects · Reviews in Admin Work |
| `KDateTimeField` | Uses platform pickers; shows timezone-correct local time |
| `KAnswerControl` | Checklist answer: Pass / Fail / N/A as three 48–56 dp toggle buttons with icon + label (`check`, `x`, `minus`); selected state = fill + icon, not color alone; Fail reveals "Report defect" inline |
| `KNumberAnswer` | Numeric keyboard, unit suffix, min/max validation from template |
| `KSignaturePad` | Pad + Clear + Undo; signer name and document version above; disabled with explanation when offline |

## 4. Display

| Component | Anatomy | Rules |
|---|---|---|
| `KTitleBlock` | Code (h1, tnum) · location line ("Tower A, Floor 12") · optional status chip · optional ruler | The unit/defect header pattern (DESIGN_SYSTEM §1) |
| `KProgressRuler` | Tick scale (minor tick per item, major every 5/10), copper marker, Stone Taupe ticks, label "34 / 52 answered" | Signature component; also SLA mode: scale = assignment → deadline, marker = now, overdue segment hatched in danger; semantics: "34 of 52 items answered" |
| `StatusChip` | icon + label, tint background, text variant color | Never color-only; label from l10n per status |
| `SeverityBadge` | shape icon + label (Critical/Major/Minor/Cosmetic) | Filled shape for Critical/Major; same widget used in lists, detail, floor-plan pins |
| `SyncBadge` | icon + short label per sync state | Hidden when `synced` in lists (quiet default); tap opens Sync Center filtered to the record |
| `SlaCountdown` | "Due in 2 d 4 h" / "Overdue by 6 h" in tnum | Uses ServerClock; danger text when overdue, warning when < 24 h |
| `KSection` | White surface group with h3 header and hairline-divided rows | Replaces card grids for lists of fields/rows |
| `KListRow` | leading (icon/thumb), title (2 lines), supporting line, trailing (chip/countdown/chevron) | ≥ 56 dp; whole row tappable; `ValueKey(id)` |
| `KTile` | Overview metric: number (metric style), one sentence, chevron → destination | Only if it navigates somewhere (US-ADM-04); "As of 14:05" in caption |
| `EvidenceThumb` | Image, kind tag (Before/After), sync state overlay, voided overlay | Long-press → actions; tap → viewer |
| `BeforeAfterCompare` | Toggle/swipe (Compact) or side-by-side (Expanded) with synced zoom | Labels "Before" / "After" always visible |
| `Timeline` | Vertical events: actor, action sentence, time (relative + absolute on tap), state change from → to | Used for defect history and unit timeline |
| `EmptyState` | Lucide icon (48), headline, one sentence, primary action | Invites action; no illustrations of people |
| `KSkeleton` | Shimmer-free blocks (static under reduced motion) | Matches final layout to avoid shift |

## 5. Feedback & overlays

| Component | Rules |
|---|---|
| Snackbar | Single line, action optional ("Undo", "View"), 4 s; never for errors that block — those stay inline |
| `KConfirmDialog` | Title = question ("Discard 3 unsynced photos?"), body lists consequences, destructive button names the action ("Discard photos") |
| `KBottomSheet` | radius.lg top corners, drag handle, scrim per theme; full-screen on Compact when it contains a form |
| Upload progress | Per-file linear progress in evidence grid + aggregated count in SyncBadge |

## 6. Camera & evidence capture (Field)

- Opens in < 1 s from any item; shutter button 72 dp in thumb zone; flash, grid, and "ghost" overlay of the before-photo (P2) at 30% opacity for after-photos.
- After capture: review strip with retake/delete; "Use 3 photos" confirms; files saved before the screen closes.
- GPS permission pre-prompt only when the project enables GPS tagging; capture works without it.

## 7. Accessibility checklist per component (from ui-ux-pro-max pro-rules)

- [ ] Semantic label/role; icon-only controls named; decorative icons excluded from semantics
- [ ] Touch target ≥ 48 dp; 8 dp between targets
- [ ] Visible focus (copper ring) for keyboard/switch access
- [ ] Pressed feedback ≤ 100 ms without layout shift
- [ ] Disabled = visually reduced **and** non-interactive, with reason when non-obvious
- [ ] Contrast per DESIGN_SYSTEM §4 in both themes
- [ ] Works at 200% text and with reduced motion
- [ ] Status conveyed by icon + text
