# AVENOR Mobile — Responsive & Adaptive Layout

Responsive is mandatory (owner directive). Both apps run on phones and tablets, portrait and landscape, with large text and split-screen. Rule from ui-ux-pro-max (Flutter stack): respond to **constraints** (`LayoutBuilder`), never to device names or fixed widths.

## 1. Window size classes (ADR-012)

| Class | Width (logical px) | Typical | Gutter | Max content width |
|---|---|---|---|---|
| Compact | < 600 | phones portrait, split-screen | 16 | full |
| Medium | 600–839 | large phones landscape, small tablets portrait, foldables | 24 | 720 for forms/reading |
| Expanded | 840–1199 | tablets landscape, large tablets portrait | 24 | list 360–400 + detail flexible |
| Large | ≥ 1200 | 12–13" tablets landscape, desktop-class (future) | 32 | list 400 + detail max 880 + optional side pane 320 |

Height also matters: if height < 480 (phone landscape), bottom bars collapse to a rail and sticky footers become inline.

```dart
enum WindowSize { compact, medium, expanded, large }

WindowSize windowSizeOf(BoxConstraints c) => switch (c.maxWidth) {
      < 600 => WindowSize.compact,
      < 840 => WindowSize.medium,
      < 1200 => WindowSize.expanded,
      _ => WindowSize.large,
    };
```

`AdaptiveScaffold` (design_system/layout) wraps every shell; `ResponsiveValue<T>(compact:, medium:, expanded:, large:)` picks values (columns, gutters, paddings) without `if` chains in screens.

## 2. Canonical layouts

| Pattern | Compact | Medium | Expanded / Large | Used by |
|---|---|---|---|---|
| **List → detail** | list, push detail route | list, push detail | side-by-side; selection stays in list | Units, Tasks, Verify queue, Defects, Projects, Work, Handover |
| **Checklist** | single column, sticky answer row bottom-reachable, category ruler on top | same + category jump list in a sheet | category list pane (left, 320) + items (right) | F-INS-03 |
| **Compare** (before/after) | toggle/swipe between images, same zoom | side by side if landscape | side by side + metadata column | F-VER-02, F-OWN-03 |
| **Form** | single column | single column centered, max 720 | two columns for long admin forms (field groups), max 880 | Report defect, project setup, template item editor |
| **Overview tiles** | 1 column list of tiles | 2 columns | 3 columns (expanded) / 4 (large) | A-HOME-01, F-INS-01 header |
| **Viewer** (photo, floor plan, PDF) | full screen, controls overlay | same | viewer + info side panel | F-EVD-02, F-LOC-01, F-DOC-02 |

## 3. Rules

1. No fixed widths/heights for content containing text. Use `Expanded`, `Flexible`, `ConstrainedBox(maxWidth)`, `Wrap`.
2. Text scales to 200% (`MediaQuery.textScalerOf`); rows grow vertically; chips wrap; titles max 2 lines then ellipsis.
3. Touch targets ≥ 48×48 dp regardless of visual size; spacing between adjacent targets ≥ 8 dp.
4. Thumb zone: on Compact, primary actions live in the bottom 40% (sticky action bar or FAB); destructive actions are never the closest-to-thumb button.
5. Safe areas respected for notches, gesture bars and keyboard (`SafeArea`, `viewInsets`); lists get bottom padding so the last row isn't hidden behind sticky bars.
6. Equal left and right content edges everywhere (gutter from §1) — taste-skill rule adapted to app screens.
7. Long text measure ≤ 72 characters on tablets (wrap in max-width).
8. Images: aspect ratio preserved, `cacheWidth`/`cacheHeight` sized to the slot to save memory; thumbnails in grids 3 cols (compact), 4 (medium), 6 (expanded+).
9. Orientation changes and resizing (split-screen, foldables) preserve state: selected item, scroll position, form input, camera session restarts cleanly.
10. Dialogs on Compact become full-screen sheets when they contain forms; on Expanded+ they are centered dialogs max 560 wide.

## 4. Test matrix (golden + manual)

| Device profile | Size (dp) | Orientation | Text scale | Theme |
|---|---|---|---|---|
| Small phone | 360 × 640 | portrait | 1.0, 2.0 | light, dark |
| Standard phone | 390 × 844 | portrait + landscape | 1.0, 1.3 | light, dark |
| Large phone | 430 × 932 | portrait | 1.0 | light |
| Small tablet | 744 × 1133 | portrait + landscape | 1.0 | light, dark |
| Tablet | 1024 × 1366 / 1280 × 800 | landscape | 1.0, 1.5 | light, dark |

Golden tests for every shell and the 10 most-used screens across these profiles (`TESTING_STRATEGY.md` §3).
