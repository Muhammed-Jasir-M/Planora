# Design Tokens — Planora

Verified catalog of the design tokens that exist in code. **This file is the single place where token values are written down.** Rules and skills point here; they must not repeat these values.

- Source of truth: `lib/core/constants/colors.dart` (`DColors`), `lib/core/constants/sizes.dart` (`DSizes`), `lib/core/theme/text_theme.dart` (`DTextTheme`), `lib/core/theme/theme.dart` (`DAppTheme`), `lib/core/constants/category_colors.dart`.
- If this file and the code disagree, the code wins. Fix this file in the same change that alters a token.
- Line numbers are from the audit snapshot; re-open the file before relying on them.
- Labels: VERIFIED (observed in source), DERIVED (computed from verified values, not rendered on a device), PROPOSED (does not exist; do not use).

## 1. Identity

Hybrid Modern Editorial: warm paper surfaces, hairline borders, restrained radii, cyan primary. Primary cyan `#00B2E7` is consistent across `DColors.primary`, `AppBranding.primaryColorHex`, theme, and `splash.yaml`. Any other "primary" value in any document is wrong.

## 2. Canonical palette (VERIFIED)

### Brand and accents

| Token | Hex | Meaning |
|---|---|---|
| `DColors.primary` | `#00B2E7` | Brand/action, selected nav, FAB, selected timeline date |
| `DColors.secondary` | `#D97706` | Theme `ColorScheme.secondary` |
| `DColors.tertiary` | `#FF8D6C` | Theme `ColorScheme.tertiary` |

### Light surfaces and ink

| Token | Hex | Meaning |
|---|---|---|
| `bgLight` | `#FBFBFA` | Scaffold background |
| `cardLight` | `#FFFFFF` | Cards, dialogs, sheets |
| `lightSurfaceSubtle` | `#F4F3EF` | Chips, meta pills, nested areas |
| `lightDivider` | `#E8E7E3` | Dividers |
| `lightBorder` | `#C5C2BC` | Hairline borders |
| `lightInkPrimary` | `#191918` | Primary text |
| `lightInkSecondary` | `#686862` | Secondary text |
| `lightInkTertiary` | `#9E9D97` | Muted text |

### Dark surfaces and ink

| Token | Hex | Meaning |
|---|---|---|
| `bgDark` | `#131312` | Scaffold background |
| `cardDark` | `#1C1C1A` | Cards, dialogs, sheets |
| `darkSurfaceSubtle` | `#262624` | Chips, meta pills, nested areas |
| `darkDivider` | `#2C2C29` | Dividers |
| `darkBorder` | `#383834` | Hairline borders |
| `darkInkPrimary` | `#EBEBE8` | Primary text |
| `darkInkSecondary` | `#9C9C94` | Secondary text |
| `darkInkTertiary` | `#6B6B65` | Muted text |

### Semantic status colors

| Token | Hex | Used for |
|---|---|---|
| `forestSage` | `#264E36` | Success, completed tasks, streaks |
| `terracotta` | `#B3542B` | Error, overdue, high priority, destructive actions |
| `warmAmber` | `#D97706` | Warning, pending, medium priority |

### Other palette members

`info` `#1976D2`, `lightGrey` `#F0EDED` (light disabled color in theme), `darkerGrey` `#20242C` (header icon, date timeline), `darkGrey` `#2E2E2E` (light icon theme), `grey` `#E0E0E0` (dropdown icon default), `softGrey` `#F4F4F4`, `black` `#000000`, `white` `#FFFFFF`, `light` `#FBFBFA`, `dark` `#131312`, `buttonSecondary` `#6C757D`, `buttonDisabled` `#C4C4C4`, `amberMuted` `#9E7118`, `sageLight` `#EBF2ED`, `sageDark` `#1A3324`, `terracottaLight` `#FAECE6`, `terracottaDark` `#3D1E10`.

## 3. Aliases and unused tokens (VERIFIED)

Aliases (same value as a canonical token): `accent`, `primaryColor`, `buttonPrimary` → primary; `parchment`, `primaryBackground` → `bgLight`; `success` → `forestSage`; `error` → `terracotta`; `warning` → `warmAmber`; `lightContainer` → `cardLight`; `darkContainer` → `cardDark`; `textPrimary` → `lightInkPrimary`; `textSecondary` → `lightInkSecondary`; `textWhite` → white; `borderPrimary`, `outline` → `lightBorder`; `borderSecondary` → `lightDivider`.

**Prefer the canonical name** in new code. Aliases with no direct use found at audit time: `accent`, `primaryColor`, `parchment`, `sageLight`, `sageDark`, `success`, `terracottaLight`, `terracottaDark`, `error`, `amberMuted`, `warning`, `info`, `primaryBackground`, `textPrimary`, `textWhite`, `buttonPrimary`, `buttonSecondary`, `buttonDisabled`, `borderPrimary`, `borderSecondary`, `outline`, `softGrey`. Unused does not mean safe to delete (KI-38).

## 4. Gradients (VERIFIED, all unused)

`floatingButtonGradient`, `linearGradient`, `boxGradient`, `barChartGradient` exist in `colors.dart` (cyan family `#0096C7` / `#00B2E7` / `#48CAE4`). No feature code uses them. The design direction is anti-gradient. **Do not add or use gradients.**

## 5. Category colors (VERIFIED / INCONSISTENT, KI-33)

- `categoryColorSwatches` in `lib/core/constants/category_colors.dart` is the live set (24 swatches, includes `#00B2E7`, `#0096C7`, `#D97706`, `#264E36`, `#B3542B`, `#6366F1`). `DColorSwatchPicker` shows the first 12 in a wrapping two-row palette; `DColorPickerModal` offers the full HSV spectrum; the category form sheet uses both.
- `DColors.categoryColors` (six pastels) has no usage.
- Category colors are **user data** stored as an integer in `categories.color` / `tasks.color`. They are not design tokens and must not be used for static UI chrome.
- Icons come from `lib/core/constants/category_icons.dart` (`font_awesome_flutter`), stored as `categories.iconIndex`.

## 6. Typography (VERIFIED)

Defined in `DTextTheme` and applied in `DAppTheme` with ink colors via `.apply(...)`. Headings and titles use bundled `Poppins`; body, labels, and `titleSmall` use bundled `Lato`. `DAppTheme` keeps `fontFamily: 'Poppins'` only as the theme-level fallback.

| Style | Family | Size | Weight |
|---|---|---|---|
| `headlineLarge` | Poppins | 32 | 700 |
| `headlineMedium` | Poppins | 24 | 600 |
| `headlineSmall` | Poppins | 20 | 600 |
| `titleLarge` | Poppins | 18 | 600 |
| `titleMedium` | Poppins | 16 | 600 |
| `titleSmall` | Lato | 16 | 500 |
| `bodyLarge` | Lato | 14 | 600 |
| `bodyMedium` | Lato | 14 | 500 |
| `bodySmall` | Lato | 14 | 400 |
| `labelLarge` | Lato | 12 | 600 |
| `labelMedium` | Lato | 12 | 400 |
| `labelSmall` | Lato | 10 | 400 |

- No canonical `letterSpacing` or `height` exists. Ad-hoc overrides exist (for example `settings_section_card.dart` uses size 11.5 / letterSpacing 0.8; `task_tile.dart` uses size 11).
- Bundled font files: `assets/fonts/poppins/` (10 TTFs). Declared in `pubspec.yaml`: Light (300), Regular (400), Italic, Medium (500), MediumItalic, SemiBold (600), Bold (700). Present but not declared: LightItalic, SemiBoldItalic, BoldItalic.
- Bundled font files: `assets/fonts/lato/` (`Lato-Regular.ttf` at 400, `Lato-Bold.ttf` at 700), both declared. Lato ships no 500/600 static faces, so Flutter resolves `FontWeight.w500` to Regular and `w600` to Bold.
- `DSizes.fontSizeSm/Md/Lg` exist and are unused.

## 7. Sizing and spacing tokens (VERIFIED)

From `lib/core/constants/sizes.dart`.

| Group | Tokens (value) |
|---|---|
| Spacing scale | `xs` 4, `sm` 8, `md` 16, `lg` 24, `xl` 32 |
| Layout gaps | `defaultSpace` 16, `spaceBtwItems` 16, `spaceBtwSections` **24**, `spaceBtwInputFields` 16, `gridViewSpacing` 16 |
| Font sizes (unused) | `fontSizeSm` 14, `fontSizeMd` 16, `fontSizeLg` 18 |
| Icons | `iconXs` 12, `iconSm` 16, `iconMd` 24, `iconLg` 32 |
| Buttons | `buttonHeight` 48, `buttonWidth` 120, `buttonRadius` 12, `buttonElevation` 0 |
| Radii | `borderRadiusSm` 4, `borderRadiusMd` 8, `borderRadiusLg` 12, `borderRadiusXl` 16, `cardRadius` 10, `inputFieldRadius` 10, `sheetRadius` 20 |
| Borders and dividers | `dividerHeight` 1, `hairlineBorder` 1 |
| Bottom sheets | `sheetRadius` 20, `sheetHandleWidth` 36, `sheetHandleHeight` 4, `sheetMaxHeightFactor` 0.9, `sheetIconBadge` 38, `sheetIconBadgeRadius` 10 |
| Other | `appBarHeight` 60 (no consistent use), `formLabelSize` 15, `loadingIndicatorSize` 36 |

Unused at audit time: `fontSize*`, `buttonWidth`, `loadingIndicatorSize`, `gridViewSpacing`.
`spaceBtwSections` is 24, not 30. Any document saying 30 is wrong.

## 8. Component dimensions and theme configuration (VERIFIED)

| Component | Dimensions | Where |
|---|---|---|
| `DButton` | height 48 (literal default), radius 12 | `shared/widgets/button.dart` |
| `DTextFormField` | default height 52, radius 10 | `shared/widgets/text_form_field.dart` |
| `DContainer` | radius `cardRadius` (10), padding `md`, hairline 1 | `shared/widgets/container.dart` |
| `DTaskTile` | strap 3.5, toggle 26×26 | `shared/widgets/task_tile.dart` |
| `DCategoryTile` | icon box 42×42, border 0.8 | `shared/widgets/category_tile.dart` |
| `DEmptyState` | icon box 52/72, CTA 140×42 | `shared/widgets/empty_state.dart` |
| `DSettings*` | padding/radius 14, icon box 38×38 | `shared/widgets/settings_section_card.dart` |
| Bottom nav | height 72, top radius 24, FAB gap 56 | `features/main/widgets/bottom_navbar.dart` |
| Bottom sheets | one `DSheetBody` contract: max height `sheetMaxHeightFactor` (0.9), side padding `md`, bottom `lg` + keyboard inset, native drag handle 36×4, top radius `sheetRadius` (20). Header = optional 38×38 icon badge (radius 10, accent at 14% tint) + `titleMedium`/Poppins-bold title + optional `labelMedium` subtitle in secondary ink + optional trailing action, closed by a hairline divider | `shared/widgets/app_sheet.dart`, `theme.dart` `bottomSheetTheme` |
| Home welcome card | `DContainer` at `borderRadiusXl` (16), padding `md`/`sm + xs`, hairline border, light-mode shadow 4% / blur 10 / offset (0, 4); label `labelLarge` secondary, name `titleMedium` bold, right date chip (radius `cardRadius`, subtle surface, 12px calendar icon) | `features/home/home.dart` |
| Schedule week strip | `DContainer` radius 16, day cells 56×56 radius `borderRadiusLg`; inactive neutral subtle fill + hairline border, today 10% primary tint + 55% primary border, selected solid `primary` with `black` text | `features/home/widgets/date_timeline.dart` |

Theme (`DAppTheme.lightTheme`/`darkTheme`, Material 3, `fontFamily` Poppins) configures: divider, card (radius 10, 1px border, `CardThemeData`), input decoration (horizontal 16, vertical 14, radius 10), app bar, text, icon, color scheme, segmented button, FAB, list tile, and `bottomSheetTheme` (modal surface, drag handle, `sheetRadius`). It does **not** configure `buttonTheme`, `dialogTheme`, or `snackBarTheme`, and there is no `ThemeExtension` (KI-39). Theme mode is driven by `ThemeBloc` (`light`/`dark`/`system`).

## 9. Hardcoded values outside the token files (VERIFIED, KI-31, KI-32)

Known leaks. These are **not precedent**.

| Value | Location |
|---|---|
| `#4CAF50`, `#4B68FF` | `features/onboarding/widgets/onboarding_preview_cards.dart` (mockup accents) |
| `#6366F1` | `features/insights/widgets/insights_kpi_grid.dart`, `features/profile/widgets/settings_section.dart` |
| `Color.fromARGB(255, 230, 233, 255)` | `features/home/widgets/date_timeline.dart` |
| `Colors.black/white/red/transparent/white24/black12/white10` and `.withValues(...)` | `main_page.dart`, `bottom_navbar.dart`, `task_list.dart`, `date_timeline.dart`, `lock_screen.dart`, `color_picker_modal.dart` (hue spectrum), `color_swatch_picker.dart` (check-mark contrast), `todo_trend_chart.dart` |
| Literal font sizes, letter spacing, heights | `bottom_navbar.dart`, `onboarding_screen.dart`, `productivity_card.dart`, `todo_trend_chart.dart`, `settings_section_card.dart`, `task_tile.dart` |

UNKNOWN: whether any of these are intentional design exceptions.

## 10. Contrast (DERIVED)

WCAG 2.x ratios computed from the verified hex values above. They were **not** measured on rendered UI. Thresholds: normal text 4.5, large text and UI component/icon 3.0.

| Foreground on background | Ratio | Verdict |
|---|---|---|
| `lightInkPrimary` on `bgLight` / `cardLight` | 16.99 / 17.59 | Pass |
| `lightInkSecondary` on `bgLight` / `cardLight` / `lightSurfaceSubtle` | 5.42 / 5.61 / 5.05 | Pass |
| `lightInkTertiary` on `bgLight` / `cardLight` | 2.63 / 2.72 | **Fail**: decorative or non-essential only |
| `primary` on `bgLight` / `cardLight` | 2.38 / 2.46 | **Fail as text**; icons/UI need an extra cue |
| White on `primary` | 2.46 | **Fail**: never white text on a primary fill |
| `dark` (`#131312`) on `primary` | 7.54 | Pass |
| `black` on `primary` | 8.52 | Pass |
| `terracotta` on `cardLight` (and white on `terracotta`) | 4.98 | Pass |
| `warmAmber` on `cardLight` (and white on `warmAmber`) | 3.19 | Large text/icons only; fails normal text |
| `forestSage` on `cardLight` (and white on `forestSage`) | 9.44 | Pass |
| `darkInkPrimary` on `bgDark` / `cardDark` | 15.56 / 14.29 | Pass |
| `darkInkSecondary` on `bgDark` / `cardDark` | 6.73 / 6.17 | Pass |
| `darkInkTertiary` on `bgDark` / `cardDark` | 3.47 / 3.18 | **Fail** for normal text |
| `primary` on `cardDark` | 6.93 | Pass |
| `warmAmber` on `cardDark` | 5.36 | Pass |
| `terracotta` on `cardDark` | 3.43 | Large text/icons only; fails normal text |
| `forestSage` on `cardDark` | 1.81 | **Fail**: do not use as text/icon color on dark surfaces |
| `#6366F1` on `cardLight` / `cardDark` | 4.47 / 3.82 | Borderline / fails normal text |
| `lightBorder` on `bgLight` / `cardLight` | 1.72 / 1.78 | Decorative hairline only |
| `darkBorder` on `bgDark` / `cardDark` | 1.58 / 1.45 | Decorative hairline only |

Consequences: status colors need a label or icon, not color alone; on dark surfaces use a lighter treatment or a fill with readable text for `forestSage` and `terracotta`; hairline borders are decoration and must never be the only boundary for an interactive control.

## 11. PROPOSED tokens (do not exist; do not use)

These are suggestions only. Adding any of them needs an approved change that edits the token file and this catalog together. Until then, use the current token and obey §10.

| Proposed name | Purpose |
|---|---|
| `DColors.accentIndigo` | Give `#6366F1` one semantic home (replaces the leaks in KI-32) |
| `DColors.onPrimary` | Explicit text/icon color for primary fills (today use `DColors.dark` or `DColors.black`) |
| `DColors.successOnDark` | Readable completed-state color on dark surfaces (forestSage fails there) |
