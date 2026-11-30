# Data and SQLite Rules — Planora

How to work with persistence. The schema, formats, and backup shape are in `.agents/references/db-schema.md`. Do not copy them here; open that file. Known defects are in `.agents/references/known-issues.md`.

## 1. Access

- Only repositories in `lib/data/repositories/` call `DBHelper.instance.database`. UI and BLoCs never do. (The composition root in `main.dart` constructs them; see `.agents/rules/architecture.md` §3.)
- Existing exceptions (`BackupService`, `profile.dart`) are tracked as KI-11. New code must not copy them. If your task needs bulk data access, add a repository method.
- Use `sqflite` only. Hive is declared but unused; do not use it.

## 2. Queries

- Always parameterize with `whereArgs`. Never concatenate user text into SQL.
- Wrap database work in `try/catch` and surface failures as BLoC error states with a user-readable message. Do not add silent catches.
- Keep each repository method a single clear operation. Multi-step writes that must succeed or fail together use a transaction.
- Do not rely on `ON DELETE SET NULL`: foreign keys are probably not enforced (KI-05). If a feature deletes categories, check what `category_repository.dart` does to affected tasks and report any gap rather than assuming cascade.

## 3. Models

- Models implement `toMap()` / `fromMap()` and, for new models, `copyWith`.
- Booleans are stored `0/1`, colors as integers. Convert at the model boundary.
- `TaskModel` is mutable and has no value equality; `CategoryModel` compares only `id` (KI-15, KI-16). Do not mutate a model that is held in BLoC state. Create a copy with `copyWith`. Do not change equality semantics as a side effect of another task.

## 4. Dates and times

- Stored task dates are `dd/MM/yyyy` strings and times are `hh:mm a` strings (`db-schema.md` §7). They are **not** ISO and **not** lexicographically sortable.
- Never compare, sort, or range-filter these strings as text. Parse first.
- At least five date parsers already exist (KI-41). Do not write a sixth. Reuse the existing helper in `lib/core/utils/helper_functions.dart` where its behavior fits; if it does not fit, report the gap and ask whether to extend the helper.
- Do not call `getTasksByDateRange` (KI-06).
- When a task changes how dates are stored, the `db-schema.md` format table, notification parsing, seeder, task form, and backup must all be reviewed. Say so in the plan.

## 5. Schema changes (checklist)

A schema change is never incidental. Get approval first, then in one change:

1. Increment the database version in `db_helper.dart` and add an `onUpgrade` branch for the new `oldVersion`. Check column existence with `PRAGMA table_info(...)` before `ALTER TABLE`. Keep the existing 1 → 2 branch intact.
2. Update `onCreate` so fresh installs match upgraded installs.
3. Update the model (`toMap`, `fromMap`, `copyWith`) and the repository.
4. Update the seeder if columns are required.
5. Check backup export and restore (`BackupService`) include or tolerate the new column; old backups must still restore.
6. Update `.agents/references/db-schema.md` (schema, migrations, formats, backup).
7. Say explicitly that upgrade from older installs was not tested unless it was.

Never edit the v1 → v2 migration to "fix" history, and never drop user data in a migration.

## 6. Backup, restore, export

- Describe backups accurately: plain JSON/CSV, not encrypted, not including preferences or the PIN (KI-08, KI-26). Never write UI text or comments saying "encrypted" or "complete".
- Export format and restore picker currently disagree (KI-01). Do not alter either side as an incidental change; if your task touches backup, report KI-01 and ask.
- Any restore change must validate the payload before deleting existing rows, run in one transaction, and refresh all derived BLoC state (KI-02, KI-03).

## 7. Notifications tied to data

- Notification ids follow `taskId * 10 + {1,2,3}` (`db-schema.md` §8). Keep that scheme or change it everywhere at once.
- Any code that deletes tasks (single, bulk, restore, reset) must cancel the related notifications, or explicitly report KI-04 as not addressed.

## 8. Seeder

`SampleDataSeeder` with `force: true` duplicates tasks (KI-07). Do not call it from new code paths. Never run it against real user data without a visible confirmation.

## 9. Preferences

`get_storage` holds lightweight preferences; the PIN hash lives in secure storage. Do not move or duplicate keys between stores without approval, and do not store the PIN or any secret in `get_storage`.
