# Editorial Design System Rule — Planora (Dedo)

All Flutter UI code must adhere to Planora's **Hybrid Modern Editorial** design tokens defined in `lib/core/constants/` (`DColors`, `DSizes`) and `lib/core/theme/`:
- **Strict Design Token Usage**: Always use `DColors` and `DSizes` (or `Theme.of(context)`). Never hardcode raw hex color values (`Color(0xFF...)`), ad-hoc `Colors.*` swatches, or magic spacing numbers inside feature widgets.
- **Tactile Hairline Borders**: Interactive containers, task cards, chips, form inputs, settings tiles, and modal sheets must carry crisp `1.0dp` hairline borders (`DColors.lightBorder` / `DColors.darkBorder`) paired with subtle surface contrast (`DColors.lightSurfaceSubtle` / `DColors.darkSurfaceSubtle`) so elements never wash out against card backgrounds.
- **Restrained Radii**: Keep border radii between `4.0` and `12.0` (`DSizes.borderRadiusMd` = 8dp, `10dp` for cards/inputs, `12dp` for action buttons). Never use oversized circular pill containers (`24dp+`) for large content blocks.
- **Harmonious Palette Separation (Finora Twin)**:
  - Primary Accent: `DColors.primary` (`#00B2E7` Cyan) — main actions, active navigation, calendar selection.
  - Secondary Accent: `DColors.secondary` / `DColors.warmAmber` (`#D97706`) — warm complement for medium priority and categories.
  - Semantic Tones: `DColors.forestSage` (`#264E36`) for completed tasks/streaks, `DColors.terracotta` (`#B3542B`) for urgent/high-priority/destructive actions.
- **Unified Card Surfaces**: All cards in Dark Mode must consistently use `DColors.cardDark` (`#1C1C1A`) on `DColors.bgDark` (`#131312`); in Light Mode, `DColors.cardLight` (`#FFFFFF`) on `DColors.bgLight` (`#FBFBFA`).
