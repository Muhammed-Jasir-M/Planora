import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Singleton helper class to manage SQLite database connection and schema for task management.
/// Handles database initialization, table creation, and closing the database.
class DBHelper {
  // Singleton instance to ensure a single database connection throughout the app lifecycle.
  static final DBHelper instance = DBHelper._init();

  // Private field to hold the database instance once opened.
  static Database? _database;

  // Private constructor to enforce singleton pattern.
  DBHelper._init();

  /// Provides access to the open database instance.
  /// If the database is not initialized, it triggers initialization first.
  Future<Database> get database async {
    if (_database != null) return _database!;

    // Lazily initialize the database on first access.
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes the SQLite database by setting its path and opening the connection.
  /// If the database doesn't exist, it triggers the [_createDatabase] callback.
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath(); // Platform-specific default database directory.
    final path = join(
      dbPath,
      'task_manager.db',
    ); // Database filename with full path.

    // Open the database and create tables if necessary.
    return await openDatabase(
      path,
      version: 15,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  /// Callback to create database schema on first database creation.
  /// Defines tables: `categories`, `tasks`, and `task_completions`.
  Future _createDatabase(Database db, int version) async {
    // Categories table holds user-defined task categories with unique text IDs and color.
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        iconIndex INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Tasks table holds detailed task information with foreign key relation to categories.
    await db.execute('''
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
      )
    ''');

    // Task completions log for recurring habits across specific dates.
    await db.execute('''
      CREATE TABLE task_completions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER NOT NULL,
        date TEXT NOT NULL,
        completedAt TEXT NOT NULL,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');

    // Subtasks / checklist items belonging to tasks.
    await db.execute('''
      CREATE TABLE subtasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER NOT NULL,
        title TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');

    // Per-date completion log for subtasks belonging to recurring habits.
    await db.execute('''
      CREATE TABLE subtask_completions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subtaskId INTEGER NOT NULL,
        date TEXT NOT NULL,
        completedAt TEXT NOT NULL,
        FOREIGN KEY (subtaskId) REFERENCES subtasks (id) ON DELETE CASCADE
      )
    ''');

    // Completed Pomodoro / focus timer sessions.
    await db.execute('''
      CREATE TABLE focus_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER,
        durationMinutes INTEGER NOT NULL,
        sessionType TEXT NOT NULL DEFAULT 'focus',
        completedAt TEXT NOT NULL,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE SET NULL
      )
    ''');

    // User notes with an optional task-category tag.
    await db.execute('''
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
      )
    ''');

    // Reusable shopping / quick checklist lists.
    await db.execute('''
      CREATE TABLE checklists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        color INTEGER NOT NULL,
        categoryId TEXT,
        isPinned INTEGER NOT NULL DEFAULT 0,
        attachments TEXT NOT NULL DEFAULT '[]',
        dailyDate TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');

    // Items belonging to a quick list, with quantity and optional category tag.
    await db.execute('''
      CREATE TABLE checklist_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        checklistId INTEGER NOT NULL,
        title TEXT NOT NULL,
        quantity REAL NOT NULL DEFAULT 1,
        unit TEXT NOT NULL DEFAULT '',
        groupName TEXT NOT NULL DEFAULT '',
        categoryId TEXT,
        isChecked INTEGER NOT NULL DEFAULT 0,
        position INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (checklistId) REFERENCES checklists (id) ON DELETE CASCADE,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');
  }

  Future _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        final columns = await db.rawQuery('PRAGMA table_info(categories)');
        final columnNames = columns
            .map((col) => col['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!columnNames.contains('iconIndex')) {
          await db.execute(
            'ALTER TABLE categories ADD COLUMN iconIndex INTEGER NOT NULL DEFAULT 0',
          );
        }
      } catch (e) {
        // Safely ignore if column already exists
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 3) {
      try {
        final taskColumns = await db.rawQuery('PRAGMA table_info(tasks)');
        final taskColumnNames = taskColumns
            .map((col) => col['name']?.toString())
            .whereType<String>()
            .toSet();

        if (!taskColumnNames.contains('recurrenceType')) {
          await db.execute(
            "ALTER TABLE tasks ADD COLUMN recurrenceType TEXT NOT NULL DEFAULT 'none'",
          );
        }
        if (!taskColumnNames.contains('recurrenceDays')) {
          await db.execute('ALTER TABLE tasks ADD COLUMN recurrenceDays TEXT');
        }

        await db.execute('''
          CREATE TABLE IF NOT EXISTS task_completions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            taskId INTEGER NOT NULL,
            date TEXT NOT NULL,
            completedAt TEXT NOT NULL,
            FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
          )
        ''');
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS subtasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          taskId INTEGER NOT NULL,
          title TEXT NOT NULL,
          isCompleted INTEGER NOT NULL DEFAULT 0,
          sortOrder INTEGER NOT NULL DEFAULT 0,
          FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS subtask_completions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          subtaskId INTEGER NOT NULL,
          date TEXT NOT NULL,
          completedAt TEXT NOT NULL,
          FOREIGN KEY (subtaskId) REFERENCES subtasks (id) ON DELETE CASCADE
        )
      ''');
    }

    if (oldVersion < 6) {
      try {
        final taskColumns = await db.rawQuery('PRAGMA table_info(tasks)');
        final taskColumnNames = taskColumns
            .map((col) => col['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!taskColumnNames.contains('priority')) {
          await db.execute(
            'ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 1',
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS focus_sessions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          taskId INTEGER,
          durationMinutes INTEGER NOT NULL,
          sessionType TEXT NOT NULL DEFAULT 'focus',
          completedAt TEXT NOT NULL,
          FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE SET NULL
        )
      ''');
    }

    if (oldVersion < 8) {
      try {
        final taskColumns = await db.rawQuery('PRAGMA table_info(tasks)');
        final taskColumnNames = taskColumns
            .map((col) => col['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!taskColumnNames.contains('recurrenceEndDate')) {
          await db.execute(
            'ALTER TABLE tasks ADD COLUMN recurrenceEndDate TEXT',
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 9) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS notes (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          body TEXT NOT NULL,
          color INTEGER NOT NULL,
          categoryId TEXT,
          isPinned INTEGER NOT NULL DEFAULT 0,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
        )
      ''');
    }

    if (oldVersion < 10) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS checklists (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          note TEXT NOT NULL DEFAULT '',
          color INTEGER NOT NULL,
          categoryId TEXT,
          isPinned INTEGER NOT NULL DEFAULT 0,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS checklist_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          checklistId INTEGER NOT NULL,
          title TEXT NOT NULL,
          quantity INTEGER NOT NULL DEFAULT 1,
          categoryId TEXT,
          isChecked INTEGER NOT NULL DEFAULT 0,
          position INTEGER NOT NULL DEFAULT 0,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL,
          FOREIGN KEY (checklistId) REFERENCES checklists (id) ON DELETE CASCADE,
          FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
        )
      ''');
    }

    if (oldVersion < 11) {
      try {
        final cols = await db.rawQuery('PRAGMA table_info(checklists)');
        final colNames = cols
            .map((c) => c['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!colNames.contains('note')) {
          await db.execute(
            "ALTER TABLE checklists ADD COLUMN note TEXT NOT NULL DEFAULT ''",
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 12) {
      try {
        final cols = await db.rawQuery('PRAGMA table_info(checklist_items)');
        final colNames = cols
            .map((c) => c['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!colNames.contains('unit')) {
          await db.execute(
            "ALTER TABLE checklist_items ADD COLUMN unit TEXT NOT NULL DEFAULT ''",
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 13) {
      try {
        final cols = await db.rawQuery('PRAGMA table_info(checklist_items)');
        final colNames = cols
            .map((c) => c['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!colNames.contains('groupName')) {
          await db.execute(
            "ALTER TABLE checklist_items ADD COLUMN groupName TEXT NOT NULL DEFAULT ''",
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 14) {
      try {
        final cols = await db.rawQuery('PRAGMA table_info(notes)');
        final colNames = cols
            .map((c) => c['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!colNames.contains('attachments')) {
          await db.execute(
            "ALTER TABLE notes ADD COLUMN attachments TEXT NOT NULL DEFAULT '[]'",
          );
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }

    if (oldVersion < 15) {
      try {
        final cols = await db.rawQuery('PRAGMA table_info(notes)');
        final colNames = cols
            .map((c) => c['name']?.toString())
            .whereType<String>()
            .toSet();
        if (!colNames.contains('dailyDate')) {
          await db.execute('ALTER TABLE notes ADD COLUMN dailyDate TEXT');
        }
      } catch (e) {
        if (!e.toString().contains('duplicate column name')) {
          rethrow;
        }
      }
    }
  }

  /// Closes the database connection safely.
  /// Should be called when the app or feature using the database shuts down.
  Future close() async {
    final db = await database;
    await db.close();
  }
}
