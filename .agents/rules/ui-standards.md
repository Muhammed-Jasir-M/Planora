# UI & Reusable Widget Standards — Hybrid Modern Editorial

This document establishes UI standards, design token usage, and component reusability guidelines for Planora (Dedo), following a **Hybrid Modern Editorial** design system.

---

## 1. Editorial Design Tokens First

### Principles
- **Tactile & Refined Surfaces**: Avoid artificial multi-stop neon gradients and oversized bubbly containers. Use warm archival paper surfaces in Light mode (`#FBFBFA`) and deep slate charcoal in Dark mode (`#131312`).
- **Hairline Precision**: Container borders should use subtle 1.0dp hairlines (`DColors.lightBorder` / `DColors.darkBorder`), with clean 8–10dp border radii.
- **Purposeful Semantics**:
  - `DColors.primary` (`0xFF00B2E7` Cyan) for primary actions, selected timeline dates, and active navigation.
  - `DColors.forestSage` (`0xFF264E36`) for completed tasks, streaks, and success states.
  - `DColors.terracotta` (`0xFFB3542B`) for urgent/high-priority tasks, overdue deadlines, and destructive actions.
  - `DColors.warmAmber` (`0xFFD97706`) for medium priority and pending tasks.

### Colors (`lib/core/constants/colors.dart`)
- **Brand Primary**: `DColors.primary` (`#00B2E7`)
- **Surfaces**:
  - Light: `DColors.bgLight` (`#FBFBFA`), `DColors.cardLight` (`#FFFFFF`), `DColors.lightSurfaceSubtle` (`#F4F3EF`), `DColors.lightBorder` (`#C5C2BC`).
  - Dark: `DColors.bgDark` (`#131312`), `DColors.cardDark` (`#1C1C1A`), `DColors.darkSurfaceSubtle` (`#262624`), `DColors.darkBorder` (`#383834`).
- **Rule**: NEVER use raw hex codes (e.g. `Color(0xFF00B2E7)`) directly in widgets. Always use `DColors.*`.

### Sizes & Spacing (`lib/core/constants/sizes.dart`)
- **Padding & Margins**: `DSizes.xs` (4), `DSizes.sm` (8), `DSizes.md` (16), `DSizes.lg` (24), `DSizes.xl` (32).
- **Gaps**: `DSizes.spaceBtwItems` (16), `DSizes.spaceBtwSections` (30).
- **Border Radii**: `DSizes.borderRadiusMd` (8.0), `DSizes.buttonRadius` (12.0), `DSizes.cardRadius` (10.0).

---

## 2. Canonical Reusable Widgets (`lib/shared/widgets/`)

Before writing any new UI component, check and reuse these canonical shared widgets:

| Widget | Purpose | Key Parameters |
| :--- | :--- | :--- |
| `DButton` | Tactile primary / tonal button | `onTap`, `btnTitle`, `width`, `height`, `showBorder`, `icon` |
| `DTextFormField` | Standardized input field | `controller`, `hintText`, `prefixIcon`, `title`, `validator`, `readOnly`, `onTap` |
| `DAppBar` | Custom styled AppBar | `title`, `showBackArrow`, `leadingIcon`, `actions` |
| `DContainer` | Tactile surface container with hairline borders | `child`, `width`, `height`, `borderRadius`, `backgroundColor`, `border` |
| `DEmptyState` | Standard empty placeholder | `icon`, `title`, `subtitle`, `actionLabel`, `onAction` |
| `DConfirmDialog`| Confirmation and alert dialog | `title`, `message`, `confirmLabel`, `cancelLabel`, `isDestructive` |
| `DSectionHeading`| Heading row with action link | `title`, `buttontitle`, `onPressed` |
| `DFloatingActionButton`| Floating action button with Cyan accent | `onPressed` |
| `DDropdown` | Form dropdown selector | `value`, `items`, `onChanged`, `title` |
| `DFilterChip` | Filter/category selection pill | `label`, `isSelected`, `onSelected` |
| `DToggleListTile`| Settings toggle tile | `title`, `subtitle`, `value`, `onChanged`, `icon` |

---

## 3. Light & Dark Theme Support

- The application must support both **Light** and **Dark** themes seamlessly.
- Never assume a white background. Always query:
  ```dart
  final isDark = DHelperFunctions.isDarkMode(context);
  // or
  final theme = Theme.of(context);
  ```
- Use `DColors.cardDark` / `DColors.cardLight` and `DColors.bgDark` / `DColors.bgLight` based on brightness.

---

## 4. UI Performance Best Practices

1. **Const Subtrees**: Add `const` to all static widgets.
2. **ListView.builder**: Always use `.builder` with item counts for scrollable lists to ensure off-screen widgets are lazily created and destroyed.
3. **Repaint Boundaries**: Wrap complex paint operations (such as `fl_chart` charts in `insights/` or `profile/`) with `RepaintBoundary`.
4. **Avoid Intrinsic Calculations**: Avoid nesting unbounded `IntrinsicHeight` or `IntrinsicWidth` widgets which cause $O(N^2)$ layout passes.
