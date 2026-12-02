# Planora

Planora (repository `Dedo-Todo-App`) is an offline-first Flutter task, daily routine, and productivity analytics app built with **Material 3**, **BLoC (`flutter_bloc`)**, and **SQLite (`sqflite`)**.

## Key Features
- **Today's Focus & Schedule**: Unified chronological daily checklist combining one-off tasks and recurring habits (`Daily`, `Weekdays`, `Weekends`, `Custom`), with per-date completion tracking (`task_completions` & `subtask_completions`).
- **Nested Subtasks**: Checklist items inside both one-off tasks and recurring habits, with progress indicators, modal editing, and drag-and-drop reordering.
- **Schedule Timeline**: Interactive horizontal date browser to review past and future schedules and log historical habit check-ins.
- **Insights & Streaks**: Completion trend charts, category breakdown, and streak tracking.
- **Categories**: Curated default categories plus custom category creation with color swatches and icons.
- **Local Reminders**: Scheduled local notifications via `flutter_local_notifications` and device timezone detection.
- **App Lock**: 4-digit PIN (salted SHA-256 stored in `flutter_secure_storage`) and optional biometrics (`local_auth`) with configurable auto-lock delay.
- **Offline Backup & Export**: Plain-text JSON backup/restore (`.json` and legacy `.zip`) and CSV task export (`GetStorage` preferences and the app PIN are excluded from backups).

## Tech Stack
- **Flutter / Dart**: Flutter `3.50.1` / Dart SDK `^3.14.0`
- **State Management**: `flutter_bloc`, `equatable`
- **Local Storage**: `sqflite` (SQLite schema v5), `get_storage`, `flutter_secure_storage`
- **UI & Charts**: Bundled `Poppins` font family (100% offline), `fl_chart`, `easy_date_timeline`, `shimmer`, `font_awesome_flutter`

## Getting Started
```bash
flutter pub get
flutter run
```

## Quality Checks
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```
