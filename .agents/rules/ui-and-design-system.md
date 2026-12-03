# UI and Design System Rules — Planora

How to build and change UI in the Hybrid Modern Editorial style. **Values live in references, not here:**

- Colors, typography, sizes, contrast, PROPOSED tokens: `.agents/references/design-tokens.md`
- Reusable widgets, duplicates, loading/empty/error patterns: `.agents/references/component-catalog.md`
- Tracked deviations: `.agents/references/known-issues.md` §E

The established API stays: `DColors`, `DSizes`, `DTexts`, `DAppTheme`, `DTextTheme`, `DAppbarTheme`, and the `D*` shared widgets. Extend them. Do not rename or replace them.

## 1. Centralized tokens (mandatory for new and changed code)

Never put reusable design values in a screen or widget: colors, spacing/padding, radii, border widths, icon sizes, component dimensions, font sizes and weights, shadows, animation durations.

- Colors come from `DColors` or `Theme.of(context)`. Spacing, radii, and sizes come from `DSizes`. Text comes from `Theme.of(context).textTheme` (defined by `DTextTheme`).
- Forbidden in feature and shared widgets: `Color(0x...)`, `Colors.*` (except `Colors.transparent`), numeric literals in `EdgeInsets`, `BorderRadius`, `BorderSide(width:)`, `SizedBox` sizes, literal `fontSize:`, and any `GoogleFonts.*` call.
- A needed value with no token: ask whether to add it. If approved, add it to the token file with a semantic name **and** to `design-tokens.md` in the same change. Never leave a local constant.
- A genuine one-off with no reuse (for example a chart label offset) may stay local with a `// one-off: <reason>` comment.
- **PROPOSED** names in `design-tokens.md` §11 do not exist. Do not use them until they are added to the code.
- Existing files full of raw values (KI-31, KI-32) are not precedent. In a file you edit, add no new raw values and migrate only what your task touches.

## 2. Contrast and accessibility

Use the derived contrast table in `design-tokens.md` §10 (computed, not rendered).

- Normal text needs 4.5:1; large text, icons, and control boundaries need 3:1.
- Do not use combinations that table marks as failing for essential text. In particular: no white text on a primary fill (use `DColors.dark` or `DColors.black`), no primary-color text on light surfaces, no `forestSage` text/icons on dark surfaces, no tertiary ink for important text.
- Do not let color be the only carrier of meaning. Priority, overdue, and completion also need a label, icon, or shape.
- Hairline borders are decoration. Interactive controls need another visible cue (fill, icon, or label).
- Touch targets are at least 48×48 dp. Icon-only controls get a tooltip or `Semantics` label.

## 3. Color usage

- Restrained palette: one brand cyan, one warm accent, and the semantic status colors (completed = `forestSage`, overdue/high priority/destructive = `terracotta`, pending/medium = `warmAmber`).
- No new accent colors and **no gradients**, including the unused gradient tokens. No glassmorphism or `BackdropFilter` over lists or forms.
- Surfaces: page background, then card, then subtle surface for nested areas. Cards are flat with a 1.0 hairline border. Never place a surface on an identical background without a border or subtle-surface contrast.
- Dark theme is its own palette, not an inversion. Never assume a white background; use `Theme.of(context)` or `DHelperFunctions.isDarkMode(context)`.
- User-chosen category/task colors are data (`categoryColorSwatches`); do not use them for static chrome (`design-tokens.md` §5).

## 4. Typography

Use theme text styles only. Pick by role, not by size:

| Role | Style |
|---|---|
| Screen title | App bar helpers (`DAppBar`, `tabScreenAppBar`); do not override |
| Page headline / big figure | `headlineLarge` / `headlineMedium` |
| Section heading | `titleMedium` (use `DSectionHeading`) |
| Card heading | `titleMedium` / `titleSmall` |
| Task title and emphasized body | `bodyLarge` |
| Body | `bodyMedium` |
| Supporting text | `bodySmall` in secondary ink |
| Label / chip text | `labelLarge` |
| Caption | `labelMedium` |

- `labelSmall` only for non-essential text.
- Do not set `fontSize` or font family in widgets. If a theme style needs tweaking, use `copyWith` for color or weight only. Do not add new font families.

## 5. Spacing and layout

| Context | Token (values in `design-tokens.md` §7) |
|---|---|
| Screen horizontal padding | `DSizes.md` |
| Between sections | `DSizes.spaceBtwSections` (or `md` inside dense lists) |
| Between items and form fields | `DSizes.spaceBtwItems`, `DSizes.spaceBtwInputFields` |
| Inside cards | `DSizes.md` |
| Between list rows | `DSizes.sm` |
| Dialogs and sheets | `DSizes.md` to `DSizes.lg` |

- Wrap screen bodies in `SafeArea` where system bars overlap. Sheets respect keyboard insets (`viewInsets.bottom`).
- Lists use `ListView.builder` or slivers. Avoid `IntrinsicHeight` (KI-37). No fixed heights for text containers.
- Radii stay restrained (4 to 12). No large pill containers for content blocks.

## 6. Components: reuse, extend, create, keep local

Decide in this order:

1. **Reuse** a widget from `component-catalog.md` when one fits. Do not rebuild a card, divider, label, empty state, or confirm dialog that already exists (KI-36).
2. **Extend** it with an optional parameter whose default preserves current behavior.
3. **Create** a shared widget only when two or more features need it. It goes in `lib/shared/widgets/`, supports light and dark, and **must not import any feature** (KI-09).
4. **Keep feature-local** when only one feature uses it. Never import a widget from another feature (KI-10); ask before promoting it to `shared/`.

Variants are named optional parameters, not widget copies. Update `component-catalog.md` when you add, rename, or remove a shared widget.

Dialogs vs sheets: `DConfirmDialog` is a centered dialog for confirmation and destructive actions. Pickers, filters, and forms use modal bottom sheets with a capped height.

## 7. Screens

Main tabs: Home, Tasks, Insights, Settings (`MainPage`; the class/file remain `ProfileScreen`/`profile`). All screens share the same page background, header, card, spacing, and typography. Do not invent per-feature visual styles.

| Area | Guidance |
|---|---|
| Home | Date timeline, focus/productivity snapshot, priority tasks, categories |
| Tasks | Filter/sort/search, `DTaskTile` rows, `DEmptyState` when empty |
| Insights | KPI grid and charts; charts in `RepaintBoundary`; no overlapping labels |
| Settings (`ProfileScreen`) | Grouped `DSettings*` tiles; destructive actions use a destructive `DConfirmDialog` |
| Categories | Tiles in lists, `DEmptyState` when empty, consistent edit/delete affordances |

Always provide loading, empty, and error states using the shared patterns in `component-catalog.md` §3.

## 8. Responsive behavior

Check about 320 to 360 dp small phones, standard phones, large phones, and tablets. Support system font scale up to at least 1.5× without overflow. Prefer `Flexible`, `Expanded`, and `Wrap` over fixed widths. No breakpoint helper exists; do not create one without a task that needs it. Rendered behavior is UNKNOWN today (KI-40): state what you actually checked.

## 9. Do not

- Redesign layouts the task did not ask about.
- Replace the editorial identity: warm paper surfaces, hairline borders, restrained radii.
- Add gradients, glassmorphism, heavy shadows, bubble-wrap pills, or neon glows.
- Hardcode `#00B2E7` or any hex value in a widget, and never write a different primary color anywhere.
- Fix known UI issues (duplicates, raw colors, dead tokens) as a side effect of another change.
