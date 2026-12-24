# Planora

Offline-first personal task, daily routine, notes, and productivity manager built with Flutter. Plan your day, build recurring habits, capture rich notes, and keep everything on your device — no account, no cloud.

|                |                    |
| -------------- | ------------------ |
| **App name**   | Planora            |
| **Package ID** | `com.example.planora` |
| **Version**    | 1.5.0              |
| **Platform**   | Android            |

## About

Planora helps you organize your day and stay consistent: manage one-off tasks and recurring habits in a unified chronological timeline, break work down with nested subtasks, write rich formatted notes, store private entries in a PIN-locked Secret Vault, reuse quick lists, run Pomodoro focus sessions, and track streaks and insights. All data is stored locally in SQLite (`sqflite`). Optional 4-digit PIN and biometric lock protect the app on your device.

## Features

- **Today's Focus & Home Widget** — Unified chronological daily checklist combining one-off tasks and recurring habits (`Daily`, `Weekdays`, `Weekends`, `Custom`), plus an Android home-screen widget and launcher shortcuts (`New Task`, `Focus Timer`, `New Note`, `Quick Lists`)
- **Nested Subtasks** — Checklist items inside both one-off tasks and recurring habits with progress indicators, modal editing, drag-and-drop reordering, and per-date completion tracking (`task_completions` & `subtask_completions`)
- **Schedule Timeline & Daily Notes** — Interactive week & month calendar browser to review past and future schedules, log historical habit check-ins, and write a date-linked Daily Note (optionally toggleable in the Notes filter sheet)
- **Rich Notes** — Full-screen WYSIWYG editor powered by `flutter_quill` with images, freehand drawings, voice recordings (`record`, `audioplayers`), color swatches, category tags, pinning, drag-and-drop / step reordering, in-note search, reminders, task conversion, and sharing
- **Secret Vault** — PIN/biometric-locked private notes with full rich-text editing, attachments, grid/list views, filtering, and one-tap lock/unlock between Notes and Vault
- **Quick Lists** — Reusable shopping and packing checklists with quantities, units, section groups, drag-and-drop / step reordering, duplication, and one-tap clear checked
- **Focus Timer & Hub** — Pomodoro focus sessions with a live mini-bar, plus a 4-column **Hub** app drawer for one-tap access to Calendar, Notes, Vault, Quick Lists, Categories, Focus, and Settings
- **Insights & Streaks** — Completion trend charts, category breakdown, and streak tracking
- **Categories** — Curated default categories plus custom category creation with color swatches and icons
- **Local Reminders & App Lock** — Scheduled local notifications (`flutter_local_notifications`), 4-digit PIN (salted SHA-256 in `flutter_secure_storage`), and optional biometrics (`local_auth`) with configurable auto-lock delay
- **Backup, Reminders & Export** — JSON backup/restore (`.json` and legacy `.zip`) with non-sensitive preferences, optional passphrase/PIN-encrypted Secret Vault payload (`PBKDF2-HMAC-SHA256` + `AES-256-CBC` + `HMAC-SHA256`), backup reminders, CSV task export, and GitHub Release update checks preferring `arm64-v8a` APKs
- **Offline & Private** — 100% offline-first storage (no login, no tracking, no cloud dependencies)

## Tech stack

| Layer                | Tools                                                                      |
| -------------------- | -------------------------------------------------------------------------- |
| **Framework**        | Flutter `3.50.1`, Dart `^3.14.0`                                           |
| **State management** | `flutter_bloc`, `equatable`                                                |
| **Local database**   | `sqflite` (SQLite schema v15), `get_storage`                               |
| **Rich text & media**  | `flutter_quill`, `image_picker`, `record`, `audioplayers`, `fl_chart`, `easy_date_timeline` |
| **Security**         | `local_auth`, `flutter_secure_storage`, `crypto`, `encrypt`                |
| **Export / share**   | `share_plus`, `csv`, `archive`, `file_picker`, `path_provider`, `url_launcher` |
| **Notifications**    | `flutter_local_notifications`, `flutter_timezone`, `timezone`              |
| **UI**               | Material 3, bundled `Poppins` & `Lato` fonts, `font_awesome_flutter`, `shimmer` |

## Architecture

```text
lib/
├── core/           # Constants, theme, backup, app lock, notifications, helpers
├── data/           # Models, SQLite DBHelper, repositories, sample seeder
├── features/       # Feature modules (home, task, notes, checklists, focus, hub, insights, profile, …)
└── shared/         # Reusable widgets (app bar, task tiles, dialogs, sheets, …)
```

Each feature follows **UI → BLoC → Repository → DBHelper → SQLite** as the single source of truth on device.

## Getting started

### Prerequisites

1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.50.1` or newer)
2. Install [Git](https://git-scm.com/)
3. Use **VS Code** or **Android Studio** with Flutter/Dart plugins
4. Connect a device or start an emulator, then verify:

```bash
flutter doctor
```

### Clone & run

```bash
git clone https://github.com/Muhammed-Jasir-M/Planora.git
cd Planora
flutter pub get
flutter run
```

When prompted, pick your device (Android phone, emulator, etc.).

### Quality checks & release build

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Developer notes

**Regenerate app icon** — replace `assets/logos/app_icon.png` (1024×1024), then:

```bash
dart run flutter_launcher_icons
```

**Regenerate splash screen** — after updating `splash.yaml`:

```bash
dart run flutter_native_splash:create
```

## Author

**Muhammed Jasir** — [GitHub](https://github.com/Muhammed-Jasir-M)
