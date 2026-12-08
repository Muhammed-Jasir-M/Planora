# Project Structure — Planora

Verified map of the repository as audited. Update this file in the same change that adds, moves, or removes folders, services, dependencies, or entry-point behavior.

- Source of truth: the repository itself, `pubspec.yaml`, `analysis_options.yaml`, platform manifests.
- Labels: VERIFIED, INFERRED, UNKNOWN.

## 1. Identity and toolchain (VERIFIED)

| Item | Value |
|---|---|
| Package / app | `planora` (formerly `dedo`; repo `Dedo-Todo-App`) |
| Version | `1.0.0+1` |
| Dart SDK | `^3.14.0` |
| Flutter SDK constraint | Not declared in `pubspec.yaml` |
| CI Flutter version | 3.50.1 (`.github/workflows/main.yaml`) |
| CI JDK | Temurin 21 (`actions/setup-java@v5`); app bytecode target stays Java 17 |
| Local Flutter version | UNKNOWN |
| Lints | `flutter_lints` default set via `analysis_options.yaml`; no custom or strict rules |
| UI | Material 3, light and dark |
| Platforms | VERIFIED folders: `android/`, `ios/`, `linux/`, `web/`. `macos` and `windows` appear only in `.metadata` (INFERRED: not active targets) |

## 2. Entry point and startup (VERIFIED)

`lib/main.dart`: init bindings → `GetStorage.init` → read onboarding/username → build `DBHelper`, repositories (`CategoryRepository`, `TaskRepository`, `NotesRepository`), `NotificationService`, `TaskNotificationHelper` → request notification permission → `MultiBlocProvider` (`ThemeBloc`, `TaskBloc`, `CategoryBloc`, `NotesBloc`) → `MyApp(home: initialScreen)`.

Startup routing:

```
no username + onboarding incomplete -> OnboardingScreen
no username + onboarding complete   -> UsernameScreen
username exists                     -> app.dart installs LockGate(MainPage)
```

`MaterialApp` has only `home` (no named routes, no deep links). `MainPage` switches four tabs by local index: Home, Tasks, Insights, Settings (the tab label is Settings while the class/file remain `ProfileScreen`/`profile`). `MainPage` also owns navigation to the Notes screen; the Notes entry points are the Home app bar and Settings → Manage. Factory reset uses `pushAndRemoveUntil` back to onboarding.

## 3. Layering (VERIFIED)

```
features (UI) -> BLoC -> Repository -> DBHelper -> SQLite (task_manager.db)
```

`main.dart` is the composition root and constructs `DBHelper`, repositories, and BLoCs. Known boundary violations are listed in `known-issues.md` §B.

## 4. `lib/` tree

```
lib/
├── app.dart
├── main.dart
├── core/
│   ├── constants/   app_branding, category_colors, category_icons, colors, enum, sizes, text
│   ├── services/    backup_service, lock_gate, lock_service, notification_helper,
│   │                notification_service, permission_handler, user_services
│   ├── theme/       appbar_theme, text_theme, theme, bloc/{theme_bloc, theme_event}
│   └── utils/       helper_functions
├── data/
│   ├── datasources/local/db_helper.dart
│   ├── models/      category_model, note_model, subtask_model, task_model
│   ├── repositories/ category_repository, notes_repository, task_repository
│   └── seed/        sample_data_seeder
├── features/
│   ├── category/    category, category_detail, bloc/*, widgets/{all_category_list_section}
│   ├── home/        home, schedule_timeline_screen, widgets/{category_card_container, category_list_section, daily_routine_card,
│   │                daily_routine_skeleton, date_timeline, home_appbar, overdue_task_list, priority_task_list, productivity_card, task_list}
│   ├── insights/    insights, widgets/{category_breakdown_card, insights_kpi_grid, insights_skeleton,
│   │                productivity_peak_badge, productivity_trend_card}
│   ├── main/        main_page, widgets/bottom_navbar
│   ├── notes/       notes, note_editor_screen, secret_vault_screen, bloc/*, utils/{note_rich_text}, widgets/{note_card}
│   ├── onboarding/  onboarding_screen, widgets/onboarding_preview_cards
│   ├── profile/     profile, widgets/{about_section, analytics, app_updates_section, auto_lock_delay_sheet, backup_reminder_sheet,
│   │                lock_screen, pin_entry_sheet, pin_pad, profile_header, settings_section, stat_card,
│   │                statistics_section, trend_chart_section}
│   ├── task/        add_task, edit_task, tasks_screen, bloc/*, widgets/{subtask_editor, task_detail_sheet,
│   │                task_filter_sort_sheet, task_form, task_header}
│   └── username/    username
└── shared/widgets/  appbar, button, category_form_sheet, category_picker_sheet, category_tile,
                     color_picker_modal, color_swatch_picker, confirm_dialog, container, dropdown,
                     empty_state, filter_chip, floating_button, option_chip, section_heading,
                     settings_section_card, shimmer_skeleton, task_tile, text_form_field,
                     todo_trend_chart, toggle_list_tile
```

Only `task`, `category`, and `notes` have `bloc/` folders; other features use the global BLoCs. `bloc/` folders hold `*_bloc.dart`, `*_event.dart`, `*_state.dart` (events/states via `part`).

## 5. Responsibilities (VERIFIED)

| Folder | Responsibility |
|---|---|
| `core/constants/` | Tokens, enums, branding, category swatches and icons |
| `core/services/` | Backup, lock/security, notifications, permissions, username preferences |
| `core/theme/` | Material themes, text theme, app bar theme, `ThemeBloc` |
| `core/utils/` | `DHelperFunctions` (navigation, snackbars, dialog helper, brightness, dates) |
| `data/` | SQLite wrapper, models, repositories, seeder. Must not import `features/` or `shared/` |
| `features/*` | Vertical UI slices |
| `shared/widgets/` | Reusable design-system widgets (see `component-catalog.md`) |

## 6. Assets (VERIFIED)

`assets/fonts/poppins/` (10 TTFs), `assets/images/` (`dp.png`, `verified.png`), `assets/logos/` (`app_foreground.png`, `app_icon.png`, `app_splash_logo.png`, `logo.jpg`). `pubspec.yaml` declares `assets/images/` and `assets/logos/` plus the Poppins fonts. Splash is configured in `splash.yaml` (web splash disabled).

## 7. Dependencies (VERIFIED)

Used runtime packages: `flutter_bloc ^9.1.0`, `equatable ^3.0.0`, `sqflite ^2.4.2`, `get_storage ^2.1.1`, `flutter_local_notifications ^23.0.4`, `timezone ^0.11.2`, `flutter_timezone ^5.1.1`, `permission_handler ^13.0.2`, `local_auth ^3.0.2`, `flutter_secure_storage ^11.2.0`, `crypto ^3.0.6`, `fl_chart ^1.3.2`, `font_awesome_flutter ^11.0.0`, `easy_date_timeline ^2.0.9`, `flutter_staggered_animations ^1.1.1`, `shimmer ^4.0.0` (loading skeletons), `intl`, `path`, `path_provider ^2.1.6`, `share_plus ^13.3.1`, `file_picker ^13.4.1`, `csv ^8.0.0`, `archive ^4.0.9` (restore only), `url_launcher ^6.3.3`, `cupertino_icons ^2.0.0`, `material_ui ^1.12.0`, `cupertino_ui ^1.1.7`.

`bloc` is **not** a direct dependency (transitive via `flutter_bloc`). Dev tools: `flutter_lints ^6.0.0`, `flutter_test`, `flutter_launcher_icons ^0.14.4`, `flutter_native_splash ^2.4.6` (build-time tool). `pubspec.yaml` is authoritative for versions; this list can go stale.

## 8. Platform configuration highlights (VERIFIED)

- Android: permissions for notifications, exact alarms, boot completion, vibration, biometrics; scheduled-notification receivers; `applicationId` `com.example.planora` (KI-29); release uses debug signing (KI-28). Build uses Gradle 9.5.0, AGP 9.3.1, built-in Kotlin, Java 17 bytecode target, and `compileSdk = 37` (required by `flutter_local_notifications` and `permission_handler`).
- Build types & launcher branding: `build.gradle.kts` configures `applicationIdSuffix = ".debug"` for debug (`com.example.planora.debug`), allowing side-by-side installation with release (`com.example.planora`). Launcher app label is driven by `manifestPlaceholders["appName"]` (`Planora (Debug)` for debug, `Planora` for release), consumed by `src/main/AndroidManifest.xml` via `android:label="${appName}"`.
- Debug UI differentiation: `lib/app.dart` configures `debugShowCheckedModeBanner: kDebugMode` to display the Flutter debug watermark banner exclusively in debug builds; `lib/features/profile/widgets/about_section.dart` renders a terracotta `DEBUG` badge beside `v1.0.0` when running in `kDebugMode`.
- iOS: background modes and usage descriptions in `Info.plist`; no `NSFaceIDUsageDescription` (KI-27).
- Web: scaffold exists, default/`dedo` text remains (KI-30).
- CI: Android build/release workflow triggered by `v*` tags only; sets up Temurin JDK 21 + Flutter 3.50.1, decodes the keystore when secrets exist, and builds universal and `arm64-v8a` release APKs. It does **not** run `dart format`, `flutter analyze`, or `flutter test` (KI-46, accepted).

## 9. Core services (VERIFIED)

| Service | Notes |
|---|---|
| `NotificationService` | Factory singleton; timezone via `flutter_timezone`; exact alarm with inexact fallback |
| `TaskNotificationHelper` | Schedules/cancels per-task reminders; id `taskId*10+{1,2,3}` |
| `LockService` / `LockGate` | PIN (SHA-256 hash in secure storage), biometrics, relock on resume with a 2-second grace window and a configurable auto-lock delay; PIN setup asks for confirmation, and changing/disabling verifies the current PIN |
| `BackupService` | JSON/CSV export (share sheet, plus save-to-file via system dialog), restore (see `db-schema.md` §9) |
| `UserService` | Username/onboarding preferences, app-lock flags (including auto-lock delay), and reminder preferences (master toggle, default lead time) |
| `AppPermissions` | Permission helper; `openAppSettings` recursion bug (KI-24) |

## 10. Other agent-related files (VERIFIED)

`AGENTS.md`, `CLAUDE.md`, `GEMINI.md` (proposed), `.agents/**`, `README.md`, `analysis_options.yaml`, `.github/workflows/main.yaml`, `test/widget_test.dart` (stale template, KI-45).
