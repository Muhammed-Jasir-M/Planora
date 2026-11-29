# Planora — Intentional Productivity & Task Architecture

Planora is an offline-first personal task, schedule, and productivity management app crafted with Flutter. Built on clean architecture and state-driven BLoC patterns, Planora marries strict local data sovereignty with a tactile **Hybrid Modern Editorial** design system.

---

## Highlights & Capabilities

### 1. Intentional Daily Focus & Priority Management

- **Dashboard Overview**: Personalized greeting with live date formatting and a distraction-free daily focus snapshot.
- **Priority Tiering**: Automated classification of Overdue, Today's Focus, and Upcoming tasks.
- **Time-Block Scheduling**: Dedicated start and end time scheduling with custom reminder intervals.
- **Collapsible Search & Quick Filtering**: Fast search bar with toggle control, quick status chips (**All**, **Pending**, **Completed**, **Overdue**), and advanced modal filters (sort by date, creation, priority).

### 2. Category Architecture & Structure

- **Multi-Category Management**: Add, edit, or customize categories with custom editorial colors and icons.
- **Tactile Category Cards**: Expandable container showing category progress, pending counters, and quick category filtering.

### 3. Productivity Insights & Analytics

- **Performance Metrics**: Real-time KPI grid tracking Overall Completion Rate, On-Time Delivery Rate, and Active Streaks.
- **Weekly Activity Chart**: Clean interactive line graph visualizing completed tasks across the week with touch tooltips and peak focus indicators.
- **Actionable Category Breakdown**: Categories ordered by pending priority so actionable tasks stay in focus.
- **Productivity Peak Window**: Smart detection of your most productive hours (e.g. Morning vs Afternoon focus).

### 4. Security & Biometrics

- **App Lock**: Protect your tasks with an encrypted 4-digit PIN lock.
- **Biometric Unlock**: Seamless fingerprint and face authentication powered by `local_auth` and `flutter_secure_storage`.
- **Auto-Lock Security Gate**: Automatic protection on app minimize and cold start.

### 5. Data Sovereignty & Portability

- **100% Offline-First**: Local persistence powered by SQLite (`sqflite`). No mandatory accounts or cloud telemetry.
- **Complete JSON Backup & Restore**: Export your entire database, categories, and settings to a single encrypted JSON file and restore anytime.
- **CSV Spreadsheet Export**: Export full task logs for analysis in Excel or Google Sheets.
- **Granular Data Management**: Selectively clear completed tasks, all tasks, or reset app defaults.
- **Sample Data Seeder**: Built-in debug seeder to quickly populate demo tasks and categories for testing.

### 6. Hybrid Modern Editorial Design System

- **Twin Design Language**: Editorial typography (`Poppins`, `Lato`), tactile hairline borders, and restrained radii (8–12dp).
- **Tactile Color Tokens**:
  - Light Palette: Warm archival paper (`#FBFBFA`), crisp white cards (`#FFFFFF`), visible hairline borders (`#C5C2BC`).
  - Dark Palette: Deep slate charcoal (`#131312`), dark surfaces (`#1C1C1A`), subtle outlines (`#383834`).
  - Brand Accent: Signature Finora Cyan (`#00B2E7`) paired with Warm Amber (`#D97706`), Forest Sage (`#264E36`), and Terracotta (`#B3542B`).
- **Dynamic Theming**: Seamless switching between Light, Dark, and System modes across all screens including splash and onboarding.
- **Multi-Step Onboarding**: Interactive walkthrough slides featuring tactile editorial UI mockups before initial name setup.

---

## Architecture & Codebase Structure

Planora adheres to a **Feature-First + Clean Architecture** structure:

```
lib/
├── app.dart                   # Root MaterialApp with dynamic ThemeBloc & LockGate
├── main.dart                  # Services init, DB bootstrap, Dependency Injection
├── core/                      # Global cross-cutting infrastructure & utilities
│   ├── constants/             # DColors, DSizes, DTexts, CategoryIcons, Enums
│   ├── services/              # LockGate, LockService, BackupService, NotificationService, UserService
│   ├── theme/                 # DAppTheme, DTextTheme, DAppbarTheme, ThemeBloc
│   └── utils/                 # DHelperFunctions
├── data/                      # Persistence, models, repositories, seeders
│   ├── datasources/local/     # DBHelper (SQLite singleton database wrapper)
│   ├── models/                # TaskModel, CategoryModel
│   ├── repositories/          # TaskRepository, CategoryRepository
│   └── seed/                  # SampleDataSeeder
├── features/                  # Feature slices
│   ├── category/              # Category management, chips, and details
│   ├── home/                  # Daily dashboard, category container, priority action list
│   ├── insights/              # Completion metrics, weekly trend chart, peak hours
│   ├── main/                  # Bottom navigation shell (MainPage, DBottomNavbar)
│   ├── onboarding/            # Multi-step walkthrough with tactile UI previews
│   ├── profile/               # Security, PIN lock, backup/export, settings
│   ├── task/                  # Add/edit task forms, collapsible search, task tiles
│   └── username/              # Name setup with Planora brand emblem
└── shared/                    # Reusable canonical design system widgets
    └── widgets/               # DButton, DTextFormField, DAppBar, DTaskTile, DEmptyState, DConfirmDialog
```

---

## Technology Stack

| Layer                 | Technologies                                                                            |
| --------------------- | --------------------------------------------------------------------------------------- |
| **Framework**         | Flutter `>=3.29.0`, Dart SDK `^3.7.0`                                                   |
| **State Management**  | `flutter_bloc: ^9.1.0`, `bloc: ^9.0.0`, `equatable: ^2.0.7`                             |
| **Local Database**    | `sqflite: ^2.4.2` (`DBHelper` singleton SQLite)                                         |
| **Key-Value & Cache** | `get_storage: ^2.1.1`, `hive: ^2.2.3`                                                   |
| **Security & Auth**   | `local_auth: ^2.3.0`, `flutter_secure_storage: ^9.2.4`                                  |
| **Notifications**     | `flutter_local_notifications: ^19.1.0`, `timezone: ^0.10.1`, `flutter_timezone: ^4.1.0` |
| **Data Export**       | `csv: ^6.0.0`, `archive: ^4.0.9`, `share_plus: ^10.1.4`, `file_picker: ^8.1.7`          |
| **Analytics & UI**    | `fl_chart: ^0.71.0`, `font_awesome_flutter: ^10.8.0`, `google_fonts: ^6.2.1`            |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) `>=3.29.0`
- [Android Studio](https://developer.android.com/studio) or VS Code with Flutter extension
- Physical device or Android emulator (API 26+)

### Installation & Run

1. **Clone the repository**:

   ```bash
   git clone https://github.com/Muhammed-Jasir-M/Planora.git
   cd Planora
   ```

2. **Install dependencies**:

   ```bash
   flutter pub get
   ```

3. **Run static analysis & verify zero errors**:

   ```bash
   dart analyze
   ```

4. **Launch the application**:
   ```bash
   flutter run
   ```

---

## Testing & Sample Data

To explore the dashboard and charts with pre-populated tasks:

1. Navigate to **Profile / Settings** (last tab).
2. Scroll to the **Data Management** section.
3. Tap **Load sample data (Debug)**.
4. Return to **Home** and **Insights** to explore the populated charts, priority matrices, and category breakdowns.
