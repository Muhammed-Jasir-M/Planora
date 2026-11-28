# Project Architecture & Folder Organization — Planora (Dedo)

This project strictly adheres to a **Feature-First + Clean Architecture** structure.

---

## 1. Directory Structure & Responsibilities

```
lib/
├── app.dart                   # Root MaterialApp with ThemeBloc, MultiBlocProvider, LockGate
├── main.dart                  # Services init, DB bootstrap, Dependency Injection
├── core/                      # Global cross-cutting infrastructure & utilities
│   ├── constants/             # DColors, DSizes, DTexts, Enums (TaskFilter, SortOption)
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
    └── widgets/               # Canonical design system widgets (DButton, DTextFormField, DAppBar, DContainer, etc.)
```

---

## 2. Feature Slicing Anatomy

Every active feature under `lib/features/<feature>/` maintains the following internal structure:
- `bloc/`: `<feature>_bloc.dart`, `<feature>_event.dart`, `<feature>_state.dart`.
- Screens: Root screen widget (e.g. `home.dart`, `tasks_screen.dart`, `profile.dart`).
- `widgets/`: Feature-scoped reusable UI components used only inside this feature.

### Naming Conventions for Feature Folders
- Keep feature folder names clean and unified:
  - `features/task/` (Task management, add/edit/details)
  - `features/category/` (Category management and details)
  - `features/home/` (Dashboard, date timeline, quick list)
  - `features/insights/` (Charts, productivity metrics)
  - `features/profile/` (Settings, security, statistics, backup)
  - `features/main/` (Navigation shell)
  - `features/username/` (Username onboarding)

---

## 3. Layer Dependency Rules

```
UI (Screens & Feature Widgets)
        ↓
BLoC (lib/features/<feature>/bloc/)
        ↓
Repositories (lib/data/repositories/)
        ↓
Datasource (lib/data/datasources/local/db_helper.dart)
        ↓
Storage Engine (SQLite task_manager.db)
```

1. **Downwards Only**: Upper layers can depend on lower layers, never the reverse.
2. **No Skipping Layers**: UI widgets must not access Repositories or Datasources directly.
3. **Cross-Feature Decoupling**: Feature A must never import internal private widgets from Feature B. If a widget or utility is needed by multiple features, promote it to `lib/shared/widgets/` or `lib/core/utils/`.
4. **Data Layer Independence**: `lib/data/` must never import from `lib/features/` or `lib/shared/`.
