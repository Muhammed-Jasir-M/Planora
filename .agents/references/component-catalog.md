# Component Catalog — Planora

Verified inventory of reusable UI. Open the widget file for its exact constructor; this catalog records **what exists, what it is for, and who uses it**, not parameter lists (which change).

- Source of truth: `lib/shared/widgets/` and the feature widget folders.
- If this file and the code disagree, the code wins. Update this file in the same change that adds, renames, or removes a shared widget.
- Class names here are the real ones. Older docs that mention `MainScreen`, `BottomNavbar`, or `DCategoryItem` are wrong; the classes are `MainPage`, `DBottomNavbar`, `DCategoryTile` / `DCategoryGridTile`.

## 1. Shared widgets (`lib/shared/widgets/`)

| Widget | File | Purpose | Consumers (audit) |
|---|---|---|---|
| `DButton` | `button.dart` | Tactile button: icon, border, haptics, optional disabled state (`enabled: false` drops the tap, haptics, and uses `buttonDisabled`). Default 48 high, radius 12 | username, category, onboarding, task detail/form, profile, profile inline name editor |
| `DTextFormField` | `text_form_field.dart` | Standard input with canonical label | username, category form, task filter sheet, tasks screen, task form, profile inline name editor |
| `DContainer` | `container.dart` | Tactile card surface (hairline, card radius) | `date_timeline.dart` only (see §5) |
| `DAppBar`, `tabScreenAppBar` | `appbar.dart` | Standard app bar and tab-screen app bar | home, category, insights, task, profile |
| `DEmptyState` | `empty_state.dart` | Empty and error placeholder with optional CTA | insights, category, home, tasks |
| `DConfirmDialog` | `confirm_dialog.dart` | Centered confirm/alert dialog (`show` wraps `showDialog`), destructive mode | profile, category list section |
| `DSectionHeading` | `section_heading.dart` | Section title row with optional action | home, priority task list |
| `DOptionChip` | `option_chip.dart` | Selectable option chip | tasks screen, task form, task filter/sort sheet |
| `DTaskTile` | `task_tile.dart` | Task row: completion toggle, category strap, time/meta pills, subtask progress | category detail, home lists, tasks screen (uses `onToggle`/`onTap` or `defaultOnTap`) |
| `DShimmer`, `DSkeletonBox` | `shimmer_skeleton.dart` | Shimmer wrapper and neutral placeholder block for loading skeletons; respects reduce-motion | all skeleton widgets below |
| `DTaskTileSkeleton`, `DTaskListSkeleton` | `shimmer_skeleton.dart` | Task-row loading placeholder and inline column of them | home task/focus lists, tasks screen, category detail |
| `DCategoryTileSkeleton`, `DCategoryListSkeleton`, `DCategoryCardSkeleton` | `shimmer_skeleton.dart` | Category loading placeholders (row, inline column, grouped Home card) | home category sections, categories screen |
| `DCategoryTile`, `DCategoryGridTile` | `category_tile.dart` | Category list and grid tiles | category list sections, category form sheet |
| `DSettingsSectionCard`, `DSettingsTile`, `DSettingsSwitchTile`, `DSettingsDivider` | `settings_section_card.dart` | Grouped settings UI | profile (mainly `settings_section.dart`) |
| `showAppSheet`, `DSheetBody` | `app_sheet.dart` | The only modal bottom-sheet entry point: theme surface, native drag handle, `SafeArea`, capped height, keyboard inset, and the shared header (optional tinted icon badge + title + optional subtitle + optional trailing action + hairline divider, or a custom `header`). Every sheet widget returns `DSheetBody` | task detail/subtask/filter-sort/quick-add, note form, checklist form/item, category form/picker, color picker, focus timer + task picker, auto-lock delay, PIN entry, profile clear-data, backup reminder |
| `showCategoryPickerSheet` | `category_picker_sheet.dart` | Modal bottom sheet category picker with always-visible Add Category action that opens `showCategoryFormSheet` and returns the created `CategoryModel` | task form, task filter/sort sheet, note form sheet, checklist form sheet |
| `DColorPickerModal` | `color_picker_modal.dart` | Custom color sheet: saturation/value plane, hue strip, hex chip, full-width `Select Color` | category form sheet, task form |
| `DColorSwatchPicker` | `color_swatch_picker.dart` | Wrapping two-row palette of the first 12 `categoryColorSwatches` (no horizontal scroll), optional Custom action | category form sheet, task form, note form sheet, checklist form sheet |
| `DFloatingActionButton` | `floating_button.dart` | FAB (`onPressed` callback). **Unused** | none |
| `DTodoTrendChart` | `todo_trend_chart.dart` | Weekly task completion trend bar chart | insights (`productivity_trend_card`), profile (`trend_chart_section`) |
| `showCategoryFormSheet` | `category_form_sheet.dart` | Modal bottom sheet to create/edit category; returns saved `CategoryModel?` | category screen, category picker sheet |
| `DFilterChip` | `filter_chip.dart` | Filter pill. **Unused** | none |
| `DDropdown<T>` | `dropdown.dart` | Form dropdown. **Unused** | none |
| `DToggleListTile` | `toggle_list_tile.dart` | Toggle tile. **Unused** | none |

Unused widgets are dormant, not deprecated. Do not delete or "clean up" in unrelated work (KI-38).

## 2. Feature-level widgets worth knowing

| Widget / file | Notes |
|---|---|
| `DBottomNavbar` (`features/main/widgets/bottom_navbar.dart`) | Custom nav, height 72; used by `MainPage` |
| `MainPage` (`features/main/main_page.dart`) | Shell. Builds the active tab on demand: Home, Tasks, Insights, Settings (`ProfileScreen`); also owns navigation to Notes and Calendar. `MainPage.switchTab` lets descendants change tab. Builds its own FAB (see §5) |
| `LockGate` (`core/services/lock_gate.dart`) | Wraps `MainPage`; hides the child with `Offstage` while locked |
| `LockScreen` (`features/profile/widgets/lock_screen.dart`) | PIN/biometric UI |
| Task sheets (`features/task/widgets/`) | `task_detail_sheet` (includes `_CategoryPill` which renders the category-specific FontAwesome icon via `categoryIcons[iconIndex]`, and `_StatusPill`), `task_filter_sort_sheet`, `task_form`, `task_header` |
| Category sheets (`features/category/widgets/`) | `all_category_list_section` |
| Profile widgets | `profile_header` (hosts the inline name editor: label, name, edit action, validated field, Cancel/Save), `settings_section` (includes Focus timer tile under Manage and Reminders with backup reminder + due banner), `app_updates_section`, `statistics_section`, `stat_card`, `trend_chart_section`, `analytics`, `about_section` (renders terracotta `DEBUG` badge in `kDebugMode`), `auto_lock_delay_sheet`, `backup_reminder_sheet` (`showAppSheet` + `DSheetBody` pickers) |
| Notes widgets | `note_card` (task-style tile with left color strap, title, meta pills and preview; list shows individual pin/delete actions, grid uses soft accent tint), `note_editor_screen` (full-screen WYSIWYG editor via `flutter_quill` with Undo/Redo, Pin, Save, timestamp + category pill, `QuillSimpleToolbar`, color/share/delete) |
| Insights widgets | `insights_kpi_grid` (uses `LayoutBuilder` for two equal columns), `category_breakdown_card`, `productivity_peak_badge`, `productivity_trend_card`, `insights_skeleton` |
| Home widgets | `date_timeline` (`easy_date_timeline`, card-styled week strip), `priority_task_list`, `task_list`, `productivity_card`, `category_list_section`, `category_card_container`, `home_appbar`, `daily_routine_skeleton`; the bordered welcome card + date chip is inline in `home.dart` |
| Onboarding | `onboarding_screen`, `onboarding_preview_cards` |

## 3. Loading, empty, and error patterns (VERIFIED)

- Loading: content-shaped shimmer skeletons for dynamic task/category/insights data (`DShimmer` + `DTaskTileSkeleton`, `DCategoryTileSkeleton`, `DInsightsSkeleton`, `DDailyRoutineSkeleton`). `CircularProgressIndicator` remains for action-busy states (PIN entry). `LinearProgressIndicator` in `category_breakdown_card.dart`. Skeleton primitives honor the platform reduce-motion setting.
- Empty: use `DEmptyState`. One custom empty view exists in `category_picker_sheet.dart`.
- Error: BLoCs emit `TaskError` / `CategoryError`. UI uses `DEmptyState`, SnackBars, or a custom red error view in `home/widgets/task_list.dart`. Prefer `DEmptyState` for new work.

## 4. Dialogs, sheets, navigation

- Centered confirmation: `DConfirmDialog.show`. Direct `showDialog` calls live only inside shared wrappers (`confirm_dialog.dart`, `app_update_dialog.dart`, `DHelperFunctions.showAlert`).
- Pickers, filters, forms: `showAppSheet`, with the sheet body wrapped in `DSheetBody` (height cap, padding, drag handle, icon/title/subtitle header). Do not call `showModalBottomSheet` directly, do not draw a manual drag handle, and do not set a per-sheet radius — see `design-tokens.md` §8.
- Navigation is `Navigator.push` (`DHelperFunctions.navigateToScreen`); there is no named-route table and no `Drawer` or Material `NavigationBar`.

## 5. Known duplicates (VERIFIED, KI-36)

Use the canonical form in new code. Do not refactor the duplicates unless approved.

| Duplicate | Canonical |
|---|---|
| Manual FAB in `main_page.dart` | `DFloatingActionButton` (but it carries KI-09; ask before using) |
| Card surface rebuilt in `stat_card.dart`, `insights_kpi_grid.dart`, `category_breakdown_card.dart`, `productivity_trend_card.dart`, `category_card_container.dart`, `productivity_peak_badge.dart` | `DContainer` |
| `_DetailDivider` in `task_detail_sheet.dart` | `DSettingsDivider` |
| `_SectionLabel` in `task_filter_sort_sheet.dart` | Label in `DTextFormField` |
| `DHelperFunctions.showConfirmDialog` | `DConfirmDialog` |
| `CategoryPickerAction` enum defined in `category_picker_sheet.dart` **and** `task_filter_sort_sheet.dart` | One definition (not yet consolidated); do not define a third |

## 6. Constants and helpers components rely on

`lib/core/constants/` (`colors.dart`, `sizes.dart`, `text.dart` `DTexts`, `enum.dart` `TaskFilter`/`SortOption`, `category_colors.dart`, `category_icons.dart`, `app_branding.dart`) and `lib/core/utils/helper_functions.dart` (`DHelperFunctions`: navigation, snackbars, dialog helper, `isDarkMode`, screen size, date formatting).
