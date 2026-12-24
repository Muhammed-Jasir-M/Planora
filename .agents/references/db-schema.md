# Database and Data Formats — Planora

Verified description of persisted data. **This is the only place the schema is written down.** Rules point here.

- Source of truth: `lib/data/datasources/local/db_helper.dart`, `lib/data/models/*.dart`, `lib/data/repositories/*.dart`, `lib/core/services/backup_service.dart`.
- If this file and the code disagree, the code wins. Update this file in the same change that alters the schema, models, formats, or backup shape.
- Labels: VERIFIED, INFERRED, UNKNOWN (see `known-issues.md`).

## 1. Storage overview (VERIFIED)

| Store | Technology | Holds |
|---|---|---|
| SQLite `task_manager.db` | `sqflite` via `DBHelper.instance` | `categories`, `tasks`, `task_completions`, `subtasks`, `subtask_completions`, `focus_sessions`, `notes` |
| Key-value | `get_storage` | username, onboarding flag, theme mode, lock flags (exact keys: read `user_services.dart`, `theme_bloc.dart`, `lock_service.dart`; not enumerated here) |
| Secure storage | `flutter_secure_storage` | PIN hash (`lock_service.dart`) |

Hive is a declared dependency with **no usage**. Do not use Hive (KI-47).

## 2. Connection (VERIFIED)

- `DBHelper` is a singleton (`DBHelper.instance`); file name `task_manager.db`; **schema version 14**.
- `onCreate` → `_createDatabase`; `onUpgrade` → `_upgradeDatabase`; `onConfigure` runs `PRAGMA foreign_keys = ON`. No `onDowngrade`.

## 3. Schema (VERIFIED)

```sql
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  color INTEGER NOT NULL,
  iconIndex INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE tasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  note TEXT NOT NULL,
  date TEXT,
  startTime TEXT,
  endTime TEXT,
  remind INTEGER,
  color INTEGER,
  isCompleted INTEGER NOT NULL DEFAULT 0,
  completedAt TEXT,
  categoryId TEXT,
  createdAt TEXT,
  updatedAt TEXT,
  recurrenceType TEXT NOT NULL DEFAULT 'none',
  recurrenceDays TEXT,
  recurrenceEndDate TEXT,
  priority INTEGER NOT NULL DEFAULT 1,
  FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
);

CREATE TABLE task_completions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taskId INTEGER NOT NULL,
  date TEXT NOT NULL,
  completedAt TEXT NOT NULL,
  FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
);

CREATE TABLE subtasks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taskId INTEGER NOT NULL,
  title TEXT NOT NULL,
  isCompleted INTEGER NOT NULL DEFAULT 0,
  sortOrder INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
);

CREATE TABLE subtask_completions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  subtaskId INTEGER NOT NULL,
  date TEXT NOT NULL,
  completedAt TEXT NOT NULL,
  FOREIGN KEY (subtaskId) REFERENCES subtasks (id) ON DELETE CASCADE
);

CREATE TABLE focus_sessions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taskId INTEGER,
  durationMinutes INTEGER NOT NULL,
  sessionType TEXT NOT NULL DEFAULT 'focus',
  completedAt TEXT NOT NULL,
  FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE SET NULL
);

CREATE TABLE notes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  color INTEGER NOT NULL,
  categoryId TEXT,
  isPinned INTEGER NOT NULL DEFAULT 0,
  attachments TEXT NOT NULL DEFAULT '[]',
  dailyDate TEXT,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL,
  FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
);
```

Notes:
- `tasks.id` is an **integer autoincrement**; `categories.id` is **text**.
- `recurrenceType` values: `'none'`, `'daily'`, `'weekdays'`, `'weekends'`, `'custom'`.
- `recurrenceDays` is comma-separated weekday integers (1=Monday .. 7=Sunday), e.g. `'1,3,5'`.
- For recurring tasks (`recurrenceType != 'none'`), individual day completions are recorded in `task_completions` table (`taskId`, `date` as `dd/MM/yyyy`, and `completedAt` timestamp).
- Booleans are `INTEGER` 0/1. Colors are `INTEGER` (ARGB int).
- `notes.categoryId` is an optional text reference to `categories.id`; it is used as a note tag and is `NULL` when untagged.

## 4. Migrations (VERIFIED)

| From → To | Change | Mechanism |
|---|---|---|
| 1 → 2 | Add `categories.iconIndex` | `PRAGMA table_info(categories)` check, then `ALTER TABLE`; rethrows non-duplicate-column errors |
| 2 → 3 | Add `tasks.recurrenceType`, `tasks.recurrenceDays`, create `task_completions` | `PRAGMA table_info(tasks)` check, then `ALTER TABLE` and `CREATE TABLE IF NOT EXISTS task_completions` |
| 3 → 4 | Create `subtasks` | `CREATE TABLE IF NOT EXISTS subtasks` |
| 4 → 5 | Create `subtask_completions` | `CREATE TABLE IF NOT EXISTS subtask_completions` for per-date recurring habit subtask check-ins |
| 5 → 6 | Add `tasks.priority` | `PRAGMA table_info(tasks)` check, then `ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 1` |
| 6 → 7 | Create `focus_sessions` | `CREATE TABLE IF NOT EXISTS focus_sessions` for Pomodoro / focus timer sessions |
| 7 → 8 | Add `tasks.recurrenceEndDate` | `PRAGMA table_info(tasks)` check, then `ALTER TABLE tasks ADD COLUMN recurrenceEndDate TEXT` |
| 8 → 9 | Create `notes` | `CREATE TABLE IF NOT EXISTS notes` |
| 9 → 10 | Create `checklists` & `checklist_items` | `CREATE TABLE IF NOT EXISTS checklists` and `checklist_items` |
| 10 → 11 | Add `checklists.note` | `PRAGMA table_info(checklists)` check, then `ALTER TABLE checklists ADD COLUMN note TEXT NOT NULL DEFAULT ''` |
| 11 → 12 | Add `checklist_items.unit` | `PRAGMA table_info(checklist_items)` check, then `ALTER TABLE checklist_items ADD COLUMN unit TEXT NOT NULL DEFAULT ''` |
| 12 → 13 | Add `checklist_items.groupName` | `PRAGMA table_info(checklist_items)` check, then `ALTER TABLE checklist_items ADD COLUMN groupName TEXT NOT NULL DEFAULT ''` |
| 13 → 14 | Add `notes.attachments` | `PRAGMA table_info(notes)` check, then `ALTER TABLE notes ADD COLUMN attachments TEXT NOT NULL DEFAULT '[]'` |
| 14 → 15 | Add `notes.dailyDate` | `PRAGMA table_info(notes)` check, then `ALTER TABLE notes ADD COLUMN dailyDate TEXT` (Timeline-only daily notes) |

## 5. Models (VERIFIED)

| Model | Shape | Notes |
|---|---|---|
| `TaskModel` | Fields: `id`, `title`, `note`, `date`, `startTime`, `endTime`, `color`, `remind`, `isCompleted`, `categoryId`, `completedAt`, `createdAt`, `updatedAt`, `recurrenceType`, `recurrenceDays`, `subtasks`. Has `copyWith`, `toMap`, `fromMap`, `==`/`hashCode`, `isRecurring`, `hasSubtasks`, `completedSubtasksCount`, `subtaskProgress`, `matchesDate()`, `recurrenceLabel` | Date format is `dd/MM/yyyy`. Recurrence helper `matchesDate(DateTime targetDate)`. `toMap()` excludes `subtasks` (persisted in `subtasks` table) |
| `SubtaskModel` | Immutable, const constructor, `id`, `taskId`, `title`, `isCompleted`, `sortOrder`, `copyWith`, `toMap`, `fromMap`, `==`/`hashCode` | Persisted in `subtasks` table |
| `CategoryModel` | Immutable, const constructor, `copyWith`, `toMap`/`fromMap` | `==`/`hashCode` compare `id`, `name`, `color`, `iconIndex` |
| `NoteModel` | Fields: `id`, `title`, `body`, `color`, `categoryId`, `isPinned`, `createdAt`, `updatedAt`. Has `copyWith`, `toMap`, `fromMap`, `==`/`hashCode`, `defaultColor` | `toMap()` stores `isPinned` as `0`/`1`; `categoryId` is nullable; timestamps are ISO-8601 strings |

## 6. Repositories (VERIFIED)

| Repository | File | Notes |
|---|---|---|
| `TaskRepository` | `lib/data/repositories/task_repository.dart` | CRUD and queries via `dbHelper.database`; joins `task_completions` for recurring task statuses; incorporates habit completions in streaks and weekly stats |
| `CategoryRepository` | `lib/data/repositories/category_repository.dart` | CRUD via `dbHelper.database`; parameterized queries |
| `NotesRepository` | `lib/data/repositories/notes_repository.dart` | CRUD for `notes` via `dbHelper.database`; lists pinned notes first, then most recently updated |

## 7. Stored value formats (VERIFIED)

| Field | Format | Evidence |
|---|---|---|
| `tasks.date`, `task_completions.date` | `dd/MM/yyyy` string (not ISO) | `task_form.dart`, `task_repository.dart` |
| `tasks.startTime`, `tasks.endTime` | 12-hour `hh:mm a` string | `notification_helper.dart` parses `hh:mm a` |
| `tasks.createdAt`, `updatedAt`, `completedAt` | Text timestamps (ISO-8601 strings) | `task_model.dart`, `task_repository.dart` |
| `notes.createdAt`, `notes.updatedAt` | Text timestamps (ISO-8601 strings) | `note_model.dart`, `note_form_sheet.dart` |
| `categories.color`, `tasks.color`, `notes.color` | Integer color value | schema |

## 8. Notifications tied to data (VERIFIED)

- Notification id scheme: `taskId * 10 + {1, 2, 3}` (`notification_helper.dart`).
- `tasks.remind`: Integer minutes before `startTime` (`0` = no reminder).
- `TaskNotificationHelper` parses `dd/MM/yyyy` and `hh:mm a`.
- For recurring tasks, next upcoming valid occurrence datetime in the future is computed and scheduled.

## 9. Backup and restore format (VERIFIED)

| Aspect | Fact |
|---|---|
| Backup version | `BackupService.backupVersion` is `3` |
| JSON export | Plain `JsonEncoder.withIndent`, categories + tasks + task_completions + subtasks + subtask_completions + focus_sessions + notes + checklists + checklist_items + non-sensitive `preferences` (`username`, `themeMode`, `autoLockDelaySeconds`, `onboardingCompleted`, `remindersEnabled`, `backupReminderFrequency`, `lastBackupAt`) + metadata. Two delivery paths: `exportAndShareBackup` writes a temp `.json` and opens the share sheet; `exportBackupToFile` opens the system save dialog (`FilePicker.saveFile`) and writes to the chosen location (no extra permission; the file is not encrypted) |
| CSV export | Supported via `csv` package; includes recurrence fields (tasks only) |
| Restore input | `.json` or ZIP containing `data.json` (validated via `BackupService.validateBackupPayload` before any table deletes) |
| Restore behavior | Deletes `focus_sessions`, `notes`, `subtask_completions`, `subtasks`, `task_completions`, `tasks`, and `categories`, then inserts in a transaction; restores `preferences` map if present (unknown/missing reminder keys keep the current values); backwards-compatible defaults for missing notes, recurrence, and subtasks fields |
| Excluded | Secure-storage PIN and lock flags (`isAppLockEnabled`, `isBiometricEnabled`) |
