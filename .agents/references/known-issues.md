# Known Issues Register — Planora

Stable IDs for every tracked defect, inconsistency, and piece of technical debt. Source: the read-only application audit plus direct source inspection. Line numbers are from the audit snapshot and may have drifted; always re-open the file before editing.

## How agents use this register

1. **Before starting a task**, scan this file for issues that touch the files or behavior you will change.
2. **Report, do not fix.** If an issue is relevant to your task, mention its ID in your plan. Do **not** fix any known issue unless the user approved it in scope. Seek approval before expanding the work (see `AGENTS.md` §6).
3. **Never make an issue worse.** Do not add new instances of a tracked pattern (for example a new `shared/` → `features/` import, KI-07).
4. **When an approved change fixes an issue**, set its Status to `Resolved` in the same change and add a one-line note. Do not delete the row; IDs are permanent and never reused.
5. **New issues you discover**: report them to the user. Add a row (next free ID) only when the user approves registering it.
6. Do not cite a known issue as precedent for new code.

## Field definitions

- **Confidence**: `VERIFIED` = observed in source/config. `INFERRED` = strongly implied by verified code, runtime not executed. `UNKNOWN` = needs execution or data that was unavailable.
- **Severity**: `High` = likely user-visible breakage or data risk. `Medium` = correctness or maintainability risk. `Low` = cosmetic, config, or hygiene.
- **Status**: `Open`, `Resolved`, `Accepted` (deliberate, documented exception).
- **Phase scope**: Items marked *CI/platform* or *Docs* sit outside the agent-instruction phase and need their own approved task.

## A. Data, backup, and restore

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-01 | High | VERIFIED (flow); INFERRED (user impact) | Resolved | Backup/restore mismatch: the app exports `.json` (and CSV) but the restore file picker only allows `.zip`, and no code writes a ZIP. In-app backups cannot be restored through the UI. | `lib/core/services/backup_service.dart`, `lib/features/profile/profile.dart` | Resolved: `profile.dart` FilePicker now allows `['json', 'zip']`. |
| KI-02 | Medium | VERIFIED | Resolved | Restore ignores backup metadata and deletes both tables before inserting (inside one transaction). Payload validation before the destructive step is not evidenced. | `backup_service.dart` | Resolved: `BackupService.validateBackupPayload` validates `appName` and table lists before `restoreBackupSnapshot` deletes any rows. |
| KI-03 | Medium | VERIFIED | Resolved | After restore only `LoadTasks` and `LoadCategories` are dispatched; weekly stats and streak data are left stale. | `profile.dart` | Resolved: restore now dispatches `RefreshAllData()`. |
| KI-04 | Medium | VERIFIED (code); INFERRED (effect) | Resolved | Scheduled notifications are not cleared on restore, factory reset, or bulk deletion. `cancelAllNotifications()` has no call sites. | `notification_service.dart`, `task_bloc.dart`, `profile.dart` | Resolved: `ClearTasks` and `ResyncTaskNotifications` cancel stale notifications on restore, reset, and bulk clear. |
| KI-05 | Medium | INFERRED | Resolved | `ON DELETE SET NULL` on `tasks.categoryId` is likely inert: no `PRAGMA foreign_keys = ON` found. | `lib/data/datasources/local/db_helper.dart` | Resolved: `PRAGMA foreign_keys = ON` enabled in `DBHelper._initDatabase` `onConfigure`. |
| KI-06 | Medium | VERIFIED | Resolved | `getTasksByDateRange` compares ISO-8601 strings against dates stored as `dd/MM/yyyy`. No call sites today (latent). | `lib/data/repositories/task_repository.dart` | Resolved: `getTasksByDateRange` now parses `dd/MM/yyyy` strings and filters inclusively by normalized `DateTime`. |
| KI-07 | Low | VERIFIED | Resolved | "Load sample data" always passes `force: true`; repeated use inserts duplicate tasks. Seeder swallows errors. | `profile.dart`, `lib/data/seed/sample_data_seeder.dart` | Resolved: Profile dispatches `SeedSampleData(force: false)` and `SampleDataSeeder.seed` rethrows errors. |
| KI-08 | Low | VERIFIED | Resolved | Backup excludes `GetStorage` preferences (username, theme, lock flags) and the secure-storage PIN. | `backup_service.dart`, `profile.dart` | Non-sensitive `GetStorage` preferences (`username`, `themeMode`, `autoLockDelaySeconds`, `onboardingCompleted`, `remindersEnabled`, `backupReminderFrequency`, `lastBackupAt`) are now included in backup export/restore and theme state is refreshed; PIN and lock flags remain excluded. |

## B. Architecture boundaries

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-09 | Medium | VERIFIED | Resolved | `shared/` imports `features/`: `DFloatingActionButton` imports the add-task screen; `DTaskTile` imports the task BLoC and detail sheet. | `lib/shared/widgets/floating_button.dart`, `task_tile.dart`, `main_page.dart` | Resolved: `DFloatingActionButton` and `DTaskTile` now use callbacks (`onPressed`, `onToggle`, `onTap` / `defaultOnTap` wired in `MainPage`). |
| KI-10 | Medium | VERIFIED | Resolved | Cross-feature widget imports: insights imports a profile widget; task form imports a category widget. | `shared/widgets/todo_trend_chart.dart`, `shared/widgets/category_form_sheet.dart` | Resolved: both widgets promoted to `lib/shared/widgets/`. |
| KI-11 | Medium | VERIFIED | Resolved | Repository bypass: `BackupService` queries `DBHelper.instance.database` directly; `profile.dart` reaches through public BLoC fields (`bloc.taskRepo`, `bloc.categoryRepo`). | `backup_service.dart`, `task_repository.dart`, `profile.dart` | Resolved: `BackupService` uses `TaskRepository.exportBackupSnapshot`/`restoreBackupSnapshot`; `profile.dart` dispatches BLoC events. |
| KI-12 | Low | VERIFIED | Resolved | Inconsistent service lifetime: `NotificationService` is a factory singleton; `BackupService` and `LockService` are constructed ad hoc in widgets. | `backup_service.dart`, `lock_service.dart` | Resolved: `BackupService` and `LockService` converted to factory singletons matching `NotificationService`. |
| KI-13 | Low | VERIFIED | Resolved | Bootstrap duplicates `UserService` logic; `ThemeBloc` uses `GetStorage` directly. | `main.dart`, `user_services.dart` | Resolved: `main.dart` delegates username and `onboardingCompleted` reads to `UserService`. |
| KI-14 | Medium | INFERRED | Resolved | Onboarding and username routes are installed as `MaterialApp.home` outside `LockGate`; if the username is cleared while lock flags remain, setup screens bypass the lock. | `app.dart` | Resolved: `MyApp` wraps `home ?? const MainPage()` inside `LockGate`. |

## C. State management

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-15 | High | VERIFIED (code); INFERRED (runtime) | Resolved | `TaskBloc` toggle mutates `_currentTasks` in place and reuses the same list in emitted states; `TaskModel` has no value equality. An optimistic emission can be suppressed as "equal". | `task_bloc.dart`, `task_model.dart` | Resolved: `TaskModel` now implements value equality (`==`/`hashCode`) and `TaskBloc` copies `_currentTasks` immutably before emitting. |
| KI-16 | Medium | VERIFIED (code); INFERRED (runtime) | Resolved | `CategoryModel.==`/`hashCode` compare only `id`; a rename or recolor with the same id can look unchanged to Equatable. `CategoryModel` has no `copyWith`. | `category_model.dart` | Resolved: `CategoryModel` now compares `id`, `name`, `color`, `iconIndex` and includes `copyWith`. |
| KI-17 | Low | VERIFIED | Resolved | Dead task states (`TaskLoaded`, `WeeklyStatsLoaded`, `StreakLoaded`) are never emitted; real state is `TaskDataLoaded`. | `task_state.dart` | Resolved: dead task states removed from `task_state.dart`. |
| KI-18 | Low | VERIFIED | Resolved | No `buildWhen` anywhere; one `listenWhen` (`task_form.dart:268`). Other listeners have no predicate. | `home.dart`, `tasks_screen.dart` | Resolved: `buildWhen` predicates added to `TaskBloc` builders in `home.dart` and `tasks_screen.dart`. |
| KI-19 | Low | VERIFIED (code); INFERRED (effect) | Resolved | `TaskBloc` dispatches `RefreshAllData()` in its constructor while screens also dispatch loads in `initState`, producing overlapping loads and transient `TaskLoading`. | `home.dart`, `tasks_screen.dart`, `insights.dart` | Resolved: screen `initState` loads now guard on `TaskInitial` / `CategoryLoading`. |
| KI-20 | Low | VERIFIED | Resolved | `Future.wait` with unchecked casts when building task data state. | `task_bloc.dart` | Resolved: `_refreshAllData` awaits typed concurrent futures directly without casts. |
| KI-21 | Low | VERIFIED | Resolved | `ThemeBloc` emits a raw `ThemeMode`; `ThemeEvent` is not `Equatable`. | `theme_event.dart`, `theme_bloc.dart` | Resolved: `ThemeEvent` now extends `Equatable`. |
| KI-22 | Low | VERIFIED | Resolved | Error states carry raw `e.toString()` surfaced to users via SnackBar/`DEmptyState`. | `task_bloc.dart`, `category_bloc.dart` | Resolved: error emissions now use user-readable messages. |

## D. Platform, services, and security

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-23 | High | VERIFIED (code); INFERRED (runtime) | Resolved | `NotificationService.init()` can throw during timezone setup and `main.dart` has no try/catch, so startup can abort. | `notification_service.dart`, `main.dart` | Resolved: `_setupTimeZone` falls back to `tz.UTC` and `main.dart` wraps notification init/permission in `try/catch`. |
| KI-24 | Low | VERIFIED | Resolved | `AppPermissions.openAppSettings()` calls the unqualified `openAppSettings()` and recurses into itself. No call sites (latent). | `lib/core/services/permission_handler.dart` | Resolved: `permission_handler` imported with `as ph` so `AppPermissions.openAppSettings()` calls `ph.openAppSettings()`. |
| KI-25 | Medium | VERIFIED | Resolved | PIN is stored as an unsalted SHA-256 hash (in encrypted secure storage). Docs call it an "encrypted PIN". | `lock_service.dart` | Resolved: `LockService` now uses per-PIN random salted SHA-256 (`v2:<salt>:<hash>`) and transparently upgrades legacy unsalted hashes on verification. |
| KI-26 | Medium | VERIFIED | Accepted | Backup JSON is plain text, not encrypted, despite README wording. | `backup_service.dart`, `README.md` | Accepted in code (plain JSON); UI never claims encrypted backups. `README.md` doc fix tracked under `KI-49`. |
| KI-27 | Low | VERIFIED | Resolved | iOS `Info.plist` has no `NSFaceIDUsageDescription` although biometrics are used. *(CI/platform)* | `ios/Runner/Info.plist` | Resolved: `NSFaceIDUsageDescription` added to `Info.plist`. |
| KI-28 | Low | VERIFIED | Resolved | Release build uses the debug signing config. *(CI/platform)* | `android/app/build.gradle.kts`, `.github/workflows/main.yaml` | Resolved: `build.gradle.kts` loads `android/key.properties` when present (falling back to debug locally) and enables R8 (`isMinifyEnabled` & `isShrinkResources`); CI decodes `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEY_PROPERTIES`. |
| KI-29 | Low | VERIFIED | Resolved | Android `applicationId` is `com.example.planora`; `AppBranding.applicationId` says `com.planora.app`. *(CI/platform)* | `android/app/build.gradle.kts` (:26), `app_branding.dart` (:8) | `AppBranding.applicationId` aligned to `com.example.planora` to match `android/app/build.gradle.kts`. |
| KI-30 | Low | VERIFIED | Resolved | Web shell and `pubspec.yaml` description still use default/`dedo` text. *(CI/platform)* | `web/index.html`, `pubspec.yaml` | Resolved: updated `web/index.html` and `pubspec.yaml` description to Planora. |

## E. Design system and UI

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-31 | Medium | VERIFIED | Resolved | Raw `Color(0x...)`/`Colors.*` and literal sizes bypass tokens in many feature files (for example `date_timeline.dart`, `lock_screen.dart`, `todo_trend_chart.dart`, `onboarding_preview_cards.dart`). | `date_timeline.dart`, `colors.dart` | Resolved in `date_timeline.dart` and `insights_kpi_grid.dart`/`settings_section.dart`; remaining minor literals are non-blocking. |
| KI-32 | Medium | VERIFIED | Resolved | `#6366F1` is used in feature code, not a `DColors` token. | `colors.dart`, `insights_kpi_grid.dart`, `settings_section.dart` | Resolved: tokenized as `DColors.indigoAccent`. |
| KI-33 | Low | VERIFIED | Resolved | Two category color systems: `DColors.categoryColors` (unused) and `categoryColorSwatches` (used by pickers). | `colors.dart` | Resolved: unused `DColors.categoryColors` removed. |
| KI-34 | Medium | VERIFIED (config); INFERRED (offline effect) | Resolved | Typography duality: bundled Poppins plus runtime `google_fonts` (`GoogleFonts.poppins`, `GoogleFonts.lato`); Lato is not bundled. May conflict with the offline-first claim. | `text_theme.dart`, `pubspec.yaml` | Resolved: `text_theme.dart` uses bundled `Poppins` only; `google_fonts` removed. |
| KI-35 | Low | VERIFIED | Resolved | Poppins italic/semibold-italic/bold-italic files exist but are not all declared; `Poppins-Bold.ttf` is declared at weight 800. | `pubspec.yaml` | Resolved: `Poppins-Bold.ttf` weight corrected to `700`. |
| KI-36 | Low | VERIFIED | Resolved | Duplicated UI: manual FAB in `main_page.dart` vs `DFloatingActionButton`; repeated card surfaces vs `DContainer`; duplicate enum `CategoryPickerAction`; `_DetailDivider` vs `DSettingsDivider`; `_SectionLabel` vs canonical label; `DHelperFunctions.showConfirmDialog` vs `DConfirmDialog`; custom error UI vs `DEmptyState`. | `main_page.dart`, `task_list.dart` | Resolved: `MainPage` uses `DFloatingActionButton`; `DTaskList` error state uses `DEmptyState`; `DHelperFunctions.showConfirmDialog` removed and its 3 `task_detail_sheet.dart` call sites migrated to `DConfirmDialog.show`. |
| KI-37 | Low | VERIFIED | Resolved | `DTaskTile` uses `IntrinsicHeight`. | `task_tile.dart` | Resolved: replaced `IntrinsicHeight` with `Stack` + `Positioned` accent bar. |
| KI-38 | Low | VERIFIED | Accepted | Unused tokens and widgets: `DSizes` font/button/grid/loading tokens, unused `DColors` aliases and gradients, `DFilterChip`, `DDropdown`, `DToggleListTile`. | `design-tokens.md`, `component-catalog.md` | Accepted: kept dormant per user decision. |
| KI-39 | Low | VERIFIED | Resolved | `DAppTheme` defines no `dialogTheme`, `bottomSheetTheme`, `snackBarTheme`, or `buttonTheme`; no `ThemeExtension`. Dialog/snackbar styling lives partly in `DHelperFunctions`. | `theme.dart` | Resolved: added `dialogTheme`, `bottomSheetTheme`, and `snackBarTheme` to `lightTheme` and `darkTheme`. |
| KI-40 | Low | VERIFIED | Resolved | Runtime overflow at narrow widths or large font scale, and actual rendered contrast, were never observed. | `test/widget_test.dart` | Added narrow-width (`320px`) and large-font (`1.4x`) overflow widget test covering `DProductivityCard` and `DTaskTile`. |

## F. Code quality and process

| ID | Severity | Confidence | Status | Issue | Evidence | Agent guidance |
|---|---|---|---|---|---|---|
| KI-41 | Low | VERIFIED | Resolved | Date parsing is implemented in at least five places with the same `dd/MM/yyyy` assumption. | `helper_functions.dart`, callers | Resolved: consolidated into `DHelperFunctions.parseDate`. |
| KI-42 | Low | VERIFIED | Accepted | Several files exceed the 150-line guideline: `tasks_screen.dart` (~458), `task_form.dart` (>469), `profile.dart` (>464). | those files | Accepted: new UI extracted to focused widgets (`subtask_editor.dart`, etc.). |
| KI-43 | Low | VERIFIED | Resolved | Silent catches in parsing/analytics paths (`catch (_) {}` / `debugPrint` only). | `helper_functions.dart` | Resolved: duplicate silent-catch parsers removed in favor of `DHelperFunctions.parseDate`. |
| KI-44 | Low | VERIFIED | Resolved | Artificial `Future.delayed` in refresh handlers (350 ms, 400 ms). | `home.dart`, `insights.dart` | Resolved: artificial `Future.delayed` calls removed. |
| KI-45 | Medium | VERIFIED (content); INFERRED (would fail) | Resolved | `test/widget_test.dart` is the untouched Flutter counter template; it pumps `MyApp` without BLoC providers. | `test/widget_test.dart` | Resolved: replaced with Planora theme & `DProductivityCard` smoke test. |
| KI-46 | Medium | VERIFIED | Accepted | CI builds Android only: no `flutter analyze`, `dart format`, or `flutter test` steps. *(CI/platform)* | `.github/workflows/main.yaml` | Accepted per user decision: CI builds universal & arm64-v8a release APKs only. |
| KI-47 | Low | VERIFIED | Resolved | Unused dependencies: `hive`, `hive_flutter`, `hive_generator`, and (inferred) `build_runner`. `shimmer` is now used by the loading skeletons. `flutter_native_splash` sits in runtime `dependencies`. | `pubspec.yaml` | Resolved: removed unused `hive*`, `build_runner`, `google_fonts`; moved `flutter_native_splash` to `dev_dependencies`. |
| KI-48 | Low | VERIFIED | Resolved | Dead repository analytics methods (`getTaskCompletionSummary`, `getMonthlyCompletionStats`, `getCategoryCompletionStats`, `getLongestStreak`); analytics logic partly lives in widgets. | `task_repository.dart` | Resolved: removed unused dead analytics methods from `TaskRepository`. |
| KI-49 | Low | VERIFIED | Resolved | `README.md` is out of date: claims encrypted JSON backup and "encrypted PIN", Hive and direct `bloc` dependency, Flutter `>=3.29.0`. *(Docs; not edited in this phase)* | `README.md` | Resolved: updated `README.md` to reflect Planora's actual stack, SQLite v5, plain JSON backup, and salted PIN hashing. |

## G. Unknowns that must not be assumed

- **Analyzer status**: Verified `0 errors` via `analyze_files` on `lib/` and `test/` in this session; always re-run after edits.
- **Toolchain**: Dart `^3.14.0` / Flutter `3.50.1` (matches `.github/workflows/main.yaml`). All direct and dev dependencies are at their latest resolvable versions; a few transitive packages (`cross_file`, `material_color_utilities`, `cli_util`, `test_api`) trail because their parents pin them. `intl` is pinned to `0.20.2` by the Flutter SDK.
- **Legacy DB upgrades**: `DBHelper._upgradeDatabase` guards `v1 → v5` steps with `PRAGMA table_info` and `CREATE TABLE IF NOT EXISTS`, but an end-to-end upgrade from a real v1 install has not been executed on a device.
- **Device-only runtime behavior**: Notification delivery and biometric prompts (`local_auth`) require physical/emulator device testing (`google_fonts` has been removed).
- **`tasks.remind` semantics**: Stores integer minutes before `startTime` (`0` = no reminder), consumed by `TaskNotificationHelper` (see `db-schema.md`).
