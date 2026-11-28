# AI Engineering & Architecture Guidelines — Planora (Dedo)

This document is the **single source of truth** for all AI engineering assistants (Antigravity, Cursor, Codex, Claude Code, etc.) and software engineers working on this repository. Every agent working in this codebase must strictly adhere to these instructions.

---

## 1. Executive Summary & Technology Stack

- **Application**: **Planora** (formerly `dedo`) — Offline-first personal task, habit, and productivity management app (task scheduling, priority matrices, category tracking, completion analytics, timeline calendar, biometric app lock, local SQLite storage, notifications, and backup/restore).
- **Flutter & Dart SDK**: Flutter `>=3.29.0`, Dart SDK `^3.7.0`.
- **State Management**: `flutter_bloc: ^9.1.0` with `bloc: ^9.0.0` and `equatable: ^2.0.7`.
- **Persistence**: `sqflite: ^2.4.2` (via `DBHelper` singleton), `get_storage: ^2.1.1`, and `hive: ^2.2.3` / `hive_flutter: ^1.1.0`.
- **Notifications & Scheduling**: `flutter_local_notifications: ^19.1.0`, `timezone: ^0.10.1`, `flutter_timezone: ^4.1.0`.
- **UI & Theming**: Material 3 (Light & Dark), Google Fonts (`Poppins`, `Lato`), `fl_chart: ^0.71.0`, FontAwesome, custom **Hybrid Modern Editorial** design system (`DColors`, `DSizes`, `DAppTheme`), twin to Finora.
- **Security & Storage**: `local_auth: ^2.3.0`, `flutter_secure_storage: ^9.2.4`, `path_provider: ^2.1.5`.

---

## 2. Architecture & Layer Separation

The codebase strictly follows a **Feature-First + Clean Architecture** model with four distinct layers:

```
lib/
├── app.dart                   # Root MaterialApp (ThemeBloc, MultiBlocProvider, LockGate)
├── main.dart                  # Services init, DB bootstrap, Dependency Injection
├── core/                      # Global cross-cutting infrastructure & utilities
│   ├── constants/             # AppBranding, DColors, DSizes, DTexts, Enums (TaskFilter, SortOption)
│   ├── services/              # LockGate, LockService, BackupService, NotificationService, PermissionHandler, UserService
│   ├── theme/                 # DAppTheme, DTextTheme, DAppbarTheme, ThemeBloc
│   └── utils/                 # DHelperFunctions
├── data/                      # Persistence, models, repositories, seeders
│   ├── datasources/local/     # DBHelper (SQLite singleton database wrapper)
│   ├── models/                # Domain entities (TaskModel, CategoryModel)
│   ├── repositories/          # Domain repositories (TaskRepository, CategoryRepository)
│   └── seed/                  # SampleDataSeeder
├── features/                  # Vertical feature slices
│   ├── category/              # Category management, category items & category details
│   ├── home/                  # Daily dashboard, date timeline, category list, task bottom sheet
│   ├── insights/              # Productivity analytics, completion rates, weekly trends
│   ├── main/                  # Bottom navigation shell (MainScreen, BottomNavbar)
│   ├── profile/               # Profile, security, lock screen, statistics, settings, backup
│   ├── task/                  # Add, edit, tasks screen, task detail, task form & tiles
│   └── username/              # Username dialog & onboarding setup
└── shared/                    # Reusable cross-feature UI components
    └── widgets/               # Canonical design system widgets (DButton, DTextFormField, DAppBar, DContainer, DEmptyState, DConfirmDialog, DSectionHeading)
```

### Dependency Flow & Communication Rules

```
UI (View / Screen / Widget)
        ↓  dispatches Event / listens to State
BLoC (Feature BLoC)
        ↓  calls domain methods
Repository (Domain Repository)
        ↓  coordinates datasource queries
Datasource (Local SQLite DBHelper)
        ↓  executes SQL
Database Storage (task_manager.db)
```

**Non-Negotiable Layer Boundaries:**
1. **Zero Database Access in UI & BLoC**: UI widgets and BLoCs must **NEVER** query `DBHelper` or raw SQL directly. All data access flows through `Repository` $\rightarrow$ `Datasource`.
2. **Feature Isolation**: A feature within `lib/features/<feature>/` contains its own `bloc/`, `widgets/`, and screens. Feature-specific widgets live in `features/<feature>/widgets/` and must not be imported by unrelated features.
3. **Cross-Feature Reusability**: Components used across two or more features **MUST** live in `lib/shared/widgets/`.
4. **Data Isolation**: `data/` has zero dependency on `features/` or UI widgets.

---

## 3. Core Engineering & Architecture Principles

- **SOLID Principles**:
  - **Single Responsibility (SRP)**: Each class has one clear concern. `DBHelper` manages the SQLite schema; `TaskRepository` orchestrates CRUD; `TaskBloc` manages task state transitions; Widgets handle rendering.
  - **Open/Closed (OCP)**: Extend functionality through composition and interfaces rather than modifying core contracts.
  - **Liskov Substitution (LSP)**: Derived state/model classes must be substitutable for their base types.
  - **Interface Segregation (ISP)**: Keep interfaces lean and focused on specific consumer needs.
  - **Dependency Inversion (DIP)**: Depend on abstractions; inject repositories into BLoCs via constructors.
- **DRY (Don't Repeat Yourself)**: Never duplicate widget trees, calculations, or formatting logic. Reuse canonical components from `shared/widgets/` and helpers from `core/utils/`.
- **KISS (Keep It Simple, Stupid)**: Do not introduce unnecessary abstractions, micro-packages, or boilerplate.
- **Clean State Flow**: One-way data flow. Events go in $\rightarrow$ State comes out.

---

## 4. Performance & Production-Readiness Guidelines

1. **Const Constructors Everywhere**: Always mark widget constructors as `const` when inputs are compile-time constants to avoid subtree rebuilds.
2. **Pure & Lightweight `build()`**:
   - Never perform data fetching, database queries, file I/O, or heavy computations inside `build()`.
   - Never instantiate controllers or listeners inside `build()`.
3. **Selective Widget Rebuilding**:
   - Use `buildWhen` in `BlocBuilder` to rebuild only when relevant state properties change.
   - Use `listenWhen` in `BlocListener` for side effects (navigation, SnackBars).
4. **List & Chart Rendering**:
   - Always use `ListView.builder` or `CustomScrollView` with `SliverList` for collections to ensure lazy rendering.
   - Wrap complex charts (`fl_chart` in `profile/widgets/todo_trend_chart.dart` or `insights/`) in `RepaintBoundary` to prevent redundant chart repaints.
5. **Resource Disposal**:
   - Always dispose `TextEditingController`, `FocusNode`, `AnimationController`, and cancel stream subscriptions in `dispose()`.

---

## 5. Persistence & Local Database Standards

- The app uses SQLite via `sqflite` managed by `DBHelper.instance` (`task_manager.db`).
- **Tables**:
  - `categories`: `id TEXT PRIMARY KEY`, `name TEXT NOT NULL`, `color INTEGER NOT NULL`, `iconIndex INTEGER NOT NULL DEFAULT 0`
  - `tasks`: `id INTEGER PRIMARY KEY AUTOINCREMENT`, `title TEXT NOT NULL`, `note TEXT NOT NULL`, `date TEXT`, `startTime TEXT`, `endTime TEXT`, `remind INTEGER`, `color INTEGER`, `isCompleted INTEGER NOT NULL DEFAULT 0`, `completedAt TEXT`, `categoryId TEXT`, `createdAt TEXT`, `updatedAt TEXT`
- **Rules**:
  - Models must implement `toMap()` and `fromMap()` and provide a full `copyWith(...)` method for immutable updates.
  - Always execute schema changes safely with dynamic column checks (`PRAGMA table_info(...)`) in `onUpgrade` of `DBHelper`.
  - Always use parameterized queries (`whereArgs`) to prevent SQL errors.

---

## 6. Hybrid Modern Editorial Design System Standards

1. **Canonical Shared Widgets (`lib/shared/widgets/`)**:
   Check this list before writing any custom UI element:
   - `DButton`: Tactile primary/tonal action button with loading states, border support, and icon support.
   - `DTextFormField`: Standardized input field with prefix/suffix icons, read-only mode, and validation.
   - `DAppBar`: Standard application bar styled for the editorial theme.
   - `DContainer`: Versatile tactile container supporting hairline borders and subtle surface tinting.
   - `DEmptyState`: Standard editorial empty state illustration with title, subtitle, and CTA button.
   - `DConfirmDialog`: Standard confirmation and alert dialog with tactile surfaces and destructive mode.
   - `DSectionHeading`: Standard section heading with optional trailing action button.
   - `DFloatingActionButton`: Floating action button with signature Finora Cyan (`#00B2E7`) and haptic feedback.
   - `DTaskTile`: Standard task item row with completion checkbox, category indicator, and time pill.
   - `DCategoryItem`: Standard category chip/tile with custom color and icon.
2. **Design Tokens (`DColors` & `DSizes`)**:
   - **Centralized Constants Enforcement**: NEVER declare raw color hex codes (`Color(0xFF...)`), ad-hoc color variables, or magic spacing numbers in single widget files.
   - **Always Import**: Always import and use `DColors` (`lib/core/constants/colors.dart`) and `DSizes` (`lib/core/constants/sizes.dart`).
   - **Tactile Surfaces**:
     - Light: `DColors.bgLight` (`#FBFBFA`), `DColors.cardLight` (`#FFFFFF`), `DColors.lightSurfaceSubtle` (`#F4F3EF`), `DColors.lightBorder` (`#C5C2BC`).
     - Dark: `DColors.bgDark` (`#131312`), `DColors.cardDark` (`#1C1C1A`), `DColors.darkSurfaceSubtle` (`#262624`), `DColors.darkBorder` (`#383834`).
   - **Semantic Editorial Palette (Finora Twin)**:
     - `DColors.primary` (`#00B2E7` Cyan): Signature brand accent for key actions and active navigation.
     - `DColors.secondary` / `DColors.warmAmber` (`#D97706`): Medium priority, in-progress items, pending alerts.
     - `DColors.forestSage` (`#264E36`): Completed tasks, streaks, productivity milestones.
     - `DColors.terracotta` (`#B3542B`): Overdue tasks, high priority, destructive actions.
   - **Restrained Radii**: Keep radii between `4dp` and `12dp` (`DSizes.borderRadiusMd` = 8dp, `10dp` for cards/inputs, `12dp` for action buttons).
3. **Theme Support**:
   - Support both Light and Dark themes seamlessly. Never assume a white background.
   - Use `Theme.of(context)` or `DHelperFunctions.isDarkMode(context)` for brightness-dependent rendering.

---

## 7. Modular Rules Reference

For detailed standards on specific subsystems, consult the modular rule files:
- [Architecture & Layer Organization](.agents/rules/architecture.md)
- [Flutter & Dart Coding Standards](.agents/rules/flutter-standards.md)
- [BLoC & State Management Standards](.agents/rules/bloc-standards.md)
- [Database & Persistence Standards](.agents/rules/database-standards.md)
- [UI & Reusable Widget Standards](.agents/rules/ui-standards.md)
- [Editorial Design System](.agents/rules/editorial-design-system.md)
- [Editorial Frontend Design Skill](.agents/skills/editorial-frontend-design/SKILL.md)

---

## 8. AI Agent Pre-Completion Checklist & Zero Problems Policy

> [!IMPORTANT]
> **Zero Problems in IDE Policy**: Before ending ANY turn or submitting any response, the agent **MUST** ensure the IDE Problems tab has **0 errors, 0 warnings, and 0 infos**.
> - **Clean Imports**: No unused imports, no redundant imports.
> - **SDK Version Accuracy**: Use Flutter 3.29+ / Dart 3.7+ compatible types.
> - **No Broken Contracts**: Type arguments must be valid, null safety respected, and const applied cleanly.

Before marking any task as complete, every AI agent must execute this verification workflow:

1. [ ] **Verify Reusability**: Did you reuse `DButton`, `DTextFormField`, `DColors`, `DSizes`, and `shared/widgets/` instead of reinventing them?
2. [ ] **Verify Architecture**: Does the change respect `UI -> BLoC -> Repository -> Datasource` without layer bypassing?
3. [ ] **Verify Type Safety & Null Safety**: Are all types explicit and sound null-safe?
4. [ ] **Verify Zero IDE Problems**:
   Ensure **0 errors**, **0 warnings**, and **0 infos** across all modified files.
5. [ ] **Format Dart Files**:
   ```bash
   dart format lib/
   ```
