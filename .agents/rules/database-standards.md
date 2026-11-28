# Database & Persistence Standards — Planora (Dedo)

Planora is an offline-first task management application that relies on local **SQLite** via `sqflite` (encapsulated in `DBHelper.instance`), `get_storage`, and optionally `hive`.

---

## 1. SQLite Database Schema & Tables

The primary database is `task_manager.db` (Schema Version: `2`).

### Table: `categories`
```sql
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  color INTEGER NOT NULL,
  iconIndex INTEGER NOT NULL DEFAULT 0
);
```

### Table: `tasks`
```sql
CREATE TABLE tasks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  date TEXT NOT NULL,
  startTime TEXT NOT NULL,
  endTime TEXT NOT NULL,
  color INTEGER NOT NULL,
  isCompleted INTEGER NOT NULL,
  categoryId TEXT,
  priority INTEGER NOT NULL DEFAULT 1,
  reminder INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
);
```

---

## 2. Model Authoring Standards

1. **Mapping Functions**:
   - Every domain model (`TaskModel`, `CategoryModel`) must implement `Map<String, dynamic> toMap()` and `factory Model.fromMap(Map<String, dynamic> map)`.
2. **Immutability & Copying**:
   - Provide a complete `copyWith(...)` method for every model to support immutable updates throughout BLoCs.
3. **Sound Type Conversions**:
   - In SQLite, booleans are stored as `INTEGER` (`0` or `1`). Ensure safe conversion:
     ```dart
     isCompleted: (map['isCompleted'] as int?) == 1,
     ```
   - Colors are stored as integers (`Color.value`). Convert cleanly via `Color(map['color'] as int)`.

---

## 3. Safe Database Operations

1. **Singleton Access**:
   - Always access SQLite via `DBHelper.instance.database`.
2. **Parameterized Queries**:
   - Never concatenate user strings directly into SQL statements. Always use `whereArgs`:
     ```dart
     await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
     ```
3. **Database Migrations**:
   - Schema updates must increment `version` in `openDatabase` and handle schema alterations in `onUpgrade`:
     ```dart
     Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
       if (oldVersion < 2) {
         await db.execute('ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 1');
         await db.execute('ALTER TABLE tasks ADD COLUMN reminder INTEGER NOT NULL DEFAULT 0');
       }
     }
     ```
4. **Repository Isolation**:
   - Only classes inside `lib/data/repositories/` may call `DBHelper`. BLoCs and UI widgets must never touch `DBHelper` directly.
