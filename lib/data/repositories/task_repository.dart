import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:sqflite/sqflite.dart';

/// Repository for managing tasks and recurring habit completions in the database.
class TaskRepository {
  final DBHelper dbHelper;

  TaskRepository(this.dbHelper);

  /// Formats a [DateTime] into the standard Planora date string format (`dd/MM/yyyy`).
  String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy').format(dt);

  /// Inserts a new task along with any nested subtasks and returns the inserted task ID.
  Future<int> insertTask(TaskModel task) async {
    final db = await dbHelper.database;
    return await db.transaction((txn) async {
      final taskId = await txn.insert('tasks', task.toMap());
      for (var i = 0; i < task.subtasks.length; i++) {
        final sub = task.subtasks[i].copyWith(taskId: taskId, sortOrder: i);
        final map = sub.toMap()..remove('id');
        await txn.insert('subtasks', map);
      }
      return taskId;
    });
  }

  /// Batch-updates the scheduled [newDate] (`dd/MM/yyyy`) for all [taskIds].
  Future<void> rescheduleTasks(List<int> taskIds, String newDate) async {
    if (taskIds.isEmpty) return;
    final db = await dbHelper.database;
    final nowIso = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      final placeholders = List.filled(taskIds.length, '?').join(', ');
      await txn.rawUpdate(
        'UPDATE tasks SET date = ?, updatedAt = ? WHERE id IN ($placeholders)',
        [newDate, nowIso, ...taskIds],
      );
    });
  }

  Future<Map<int, List<SubtaskModel>>> _loadSubtasksMap(
    Database db, {
    required String targetDate,
    required Set<int> recurringTaskIds,
  }) async {
    final rows = await db.query('subtasks', orderBy: 'sortOrder ASC, id ASC');
    Set<int> completedSubtaskIds = {};
    if (recurringTaskIds.isNotEmpty) {
      final subCompletions = await db.query(
        'subtask_completions',
        columns: ['subtaskId'],
        where: 'date = ?',
        whereArgs: [targetDate],
      );
      completedSubtaskIds = subCompletions
          .map((r) => r['subtaskId'] as int?)
          .whereType<int>()
          .toSet();
    }

    final map = <int, List<SubtaskModel>>{};
    for (final row in rows) {
      var subtask = SubtaskModel.fromMap(row);
      final taskId = subtask.taskId;
      if (taskId != null) {
        if (recurringTaskIds.contains(taskId) && subtask.id != null) {
          subtask = subtask.copyWith(
            isCompleted: completedSubtaskIds.contains(subtask.id),
          );
        }
        map.putIfAbsent(taskId, () => []).add(subtask);
      }
    }
    return map;
  }

  /// Retrieves all tasks ordered by creation date (newest first).
  /// For recurring tasks, their [isCompleted] and [completedAt] values are resolved
  /// against the [task_completions] log for [forDate] (defaults to today).
  Future<List<TaskModel>> getAllTasks({String? forDate}) async {
    final db = await dbHelper.database;
    final results = await db.query('tasks', orderBy: 'createdAt DESC');
    final targetDate = forDate ?? _formatDate(DateTime.now());

    final completions = await db.query(
      'task_completions',
      where: 'date = ?',
      whereArgs: [targetDate],
    );
    final completedMap = <int, String>{};
    for (var row in completions) {
      final taskId = row['taskId'] as int?;
      final completedAt = row['completedAt'] as String?;
      if (taskId != null && completedAt != null) {
        completedMap[taskId] = completedAt;
      }
    }

    final parsedTasks = results.map(TaskModel.fromMap).toList();
    final recurringIds = parsedTasks
        .where((t) => t.isRecurring && t.id != null)
        .map((t) => t.id!)
        .toSet();

    final subtasksMap = await _loadSubtasksMap(
      db,
      targetDate: targetDate,
      recurringTaskIds: recurringIds,
    );

    return parsedTasks.map((task) {
      final subtasks = task.id != null
          ? (subtasksMap[task.id!] ?? const [])
          : const <SubtaskModel>[];
      if (task.isRecurring && task.id != null) {
        final isDone = completedMap.containsKey(task.id);
        return task.copyWith(
          isCompleted: isDone,
          completedAt: isDone ? completedMap[task.id] : null,
          subtasks: subtasks,
        );
      }
      return task.copyWith(subtasks: subtasks);
    }).toList();
  }

  /// Gets tasks filtered by category ID, ordered by creation date.
  Future<List<TaskModel>> getTasksByCategory(
    String categoryId, {
    String? forDate,
  }) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'tasks',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
      orderBy: 'createdAt DESC',
    );
    final targetDate = forDate ?? _formatDate(DateTime.now());

    final completions = await db.query(
      'task_completions',
      where: 'date = ?',
      whereArgs: [targetDate],
    );
    final completedMap = <int, String>{};
    for (var row in completions) {
      final taskId = row['taskId'] as int?;
      final completedAt = row['completedAt'] as String?;
      if (taskId != null && completedAt != null) {
        completedMap[taskId] = completedAt;
      }
    }

    final parsedTasks = results.map(TaskModel.fromMap).toList();
    final recurringIds = parsedTasks
        .where((t) => t.isRecurring && t.id != null)
        .map((t) => t.id!)
        .toSet();

    final subtasksMap = await _loadSubtasksMap(
      db,
      targetDate: targetDate,
      recurringTaskIds: recurringIds,
    );

    return parsedTasks.map((task) {
      final subtasks = task.id != null
          ? (subtasksMap[task.id!] ?? const [])
          : const <SubtaskModel>[];
      if (task.isRecurring && task.id != null) {
        final isDone = completedMap.containsKey(task.id);
        return task.copyWith(
          isCompleted: isDone,
          completedAt: isDone ? completedMap[task.id] : null,
          subtasks: subtasks,
        );
      }
      return task.copyWith(subtasks: subtasks);
    }).toList();
  }

  /// Gets tasks filtered by an inclusive date range, ordered by date ascending.
  Future<List<TaskModel>> getTasksByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final allTasks = await getAllTasks();
    final filtered = allTasks.where((task) {
      final parsed = DHelperFunctions.parseDate(task.date);
      if (parsed == null) return false;
      return !parsed.isBefore(start) && !parsed.isAfter(end);
    }).toList();
    filtered.sort((a, b) {
      final da = DHelperFunctions.parseDate(a.date) ?? DateTime(2100);
      final db = DHelperFunctions.parseDate(b.date) ?? DateTime(2100);
      return da.compareTo(db);
    });
    return filtered;
  }

  /// Exports raw SQLite tables for backup serialization.
  Future<Map<String, List<Map<String, dynamic>>>> exportBackupSnapshot() async {
    final db = await dbHelper.database;
    return {
      'categories': await db.query('categories'),
      'tasks': await db.query('tasks'),
      'task_completions': await db.query('task_completions'),
      'subtasks': await db.query('subtasks'),
      'subtask_completions': await db.query('subtask_completions'),
      'focus_sessions': await db.query('focus_sessions'),
      'notes': await db.query('notes'),
      'checklists': await db.query('checklists'),
      'checklist_items': await db.query('checklist_items'),
    };
  }

  /// Replaces all SQLite tables from a validated backup payload inside one transaction.
  Future<void> restoreBackupSnapshot({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> taskCompletions,
    required List<Map<String, dynamic>> subtasks,
    required List<Map<String, dynamic>> subtaskCompletions,
    List<Map<String, dynamic>> focusSessions = const [],
    List<Map<String, dynamic>> notes = const [],
    List<Map<String, dynamic>> checklists = const [],
    List<Map<String, dynamic>> checklistItems = const [],
  }) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('checklist_items');
      await txn.delete('checklists');
      await txn.delete('focus_sessions');
      await txn.delete('notes');
      await txn.delete('subtask_completions');
      await txn.delete('subtasks');
      await txn.delete('task_completions');
      await txn.delete('tasks');
      await txn.delete('categories');

      for (final cat in categories) {
        await txn.insert('categories', cat);
      }

      for (final checklist in checklists) {
        final cleanChecklist = Map<String, dynamic>.from(checklist);
        cleanChecklist.putIfAbsent('title', () => '');
        cleanChecklist.putIfAbsent('note', () => '');
        cleanChecklist.putIfAbsent('color', () => ChecklistModel.defaultColor);
        cleanChecklist.putIfAbsent('isPinned', () => 0);
        cleanChecklist.putIfAbsent('createdAt', () => '');
        cleanChecklist.putIfAbsent('updatedAt', () => '');
        await txn.insert('checklists', cleanChecklist);
      }

      for (final item in checklistItems) {
        final cleanItem = Map<String, dynamic>.from(item);
        cleanItem.putIfAbsent('title', () => '');
        cleanItem.putIfAbsent('quantity', () => 1.0);
        cleanItem.putIfAbsent('unit', () => '');
        cleanItem.putIfAbsent('groupName', () => '');
        cleanItem.putIfAbsent('isChecked', () => 0);
        cleanItem.putIfAbsent('position', () => 0);
        cleanItem.putIfAbsent('createdAt', () => '');
        cleanItem.putIfAbsent('updatedAt', () => '');
        await txn.insert('checklist_items', cleanItem);
      }

      for (final note in notes) {
        final cleanNote = Map<String, dynamic>.from(note);
        cleanNote.putIfAbsent('title', () => '');
        cleanNote.putIfAbsent('body', () => '');
        cleanNote.putIfAbsent('color', () => NoteModel.defaultColor);
        cleanNote.putIfAbsent('isPinned', () => 0);
        cleanNote.putIfAbsent('createdAt', () => '');
        cleanNote.putIfAbsent('updatedAt', () => '');
        await txn.insert('notes', cleanNote);
      }

      for (final task in tasks) {
        final cleanTask = Map<String, dynamic>.from(task);
        cleanTask.putIfAbsent('recurrenceType', () => 'none');
        await txn.insert('tasks', cleanTask);
      }

      for (final comp in taskCompletions) {
        await txn.insert('task_completions', comp);
      }

      for (final sub in subtasks) {
        await txn.insert('subtasks', sub);
      }

      for (final subComp in subtaskCompletions) {
        await txn.insert('subtask_completions', subComp);
      }

      for (final session in focusSessions) {
        await txn.insert('focus_sessions', session);
      }
    });
  }

  /// Updates an existing task identified by its ID.
  Future<int> updateTask(TaskModel task) async {
    final db = await dbHelper.database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  /// Deletes a task by ID, also removing any completion logs and subtasks.
  Future<int> deleteTask(int id) async {
    final db = await dbHelper.database;
    await db.delete(
      'subtask_completions',
      where: 'subtaskId IN (SELECT id FROM subtasks WHERE taskId = ?)',
      whereArgs: [id],
    );
    await db.delete('subtasks', where: 'taskId = ?', whereArgs: [id]);
    await db.delete('task_completions', where: 'taskId = ?', whereArgs: [id]);
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  /// Deletes every completed one-off task and its subtasks, returning the number of removed rows.
  Future<int> clearCompletedTasks() async {
    final db = await dbHelper.database;
    await db.delete(
      'subtask_completions',
      where: 'subtaskId IN (SELECT id FROM subtasks WHERE taskId IN (SELECT id FROM tasks WHERE isCompleted = 1))',
    );
    await db.delete(
      'subtasks',
      where: 'taskId IN (SELECT id FROM tasks WHERE isCompleted = 1)',
    );
    return await db.delete('tasks', where: 'isCompleted = ?', whereArgs: [1]);
  }

  /// Deletes every task, subtask, and completion log, returning the number of removed task rows.
  Future<int> clearAllTasks() async {
    final db = await dbHelper.database;
    await db.delete('subtask_completions');
    await db.delete('subtasks');
    await db.delete('task_completions');
    return await db.delete('tasks');
  }

  /// Retrieves a single task by ID.
  Future<TaskModel?> getTaskById(int id, {String? forDate}) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    final task = TaskModel.fromMap(results.first);

    final subtaskRows = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [id],
      orderBy: 'sortOrder ASC, id ASC',
    );
    var subtasks = subtaskRows.map(SubtaskModel.fromMap).toList();

    if (task.isRecurring) {
      final targetDate = forDate ?? _formatDate(DateTime.now());
      final completions = await db.query(
        'task_completions',
        where: 'taskId = ? AND date = ?',
        whereArgs: [id, targetDate],
        limit: 1,
      );
      if (subtasks.isNotEmpty) {
        final subCompletions = await db.query(
          'subtask_completions',
          columns: ['subtaskId'],
          where: 'date = ?',
          whereArgs: [targetDate],
        );
        final completedSubIds = subCompletions
            .map((r) => r['subtaskId'] as int?)
            .whereType<int>()
            .toSet();
        subtasks = subtasks
            .map(
              (s) => s.id != null
                  ? s.copyWith(isCompleted: completedSubIds.contains(s.id))
                  : s,
            )
            .toList();
      }
      final isDone = completions.isNotEmpty;
      return task.copyWith(
        isCompleted: isDone,
        completedAt: isDone
            ? completions.first['completedAt'] as String?
            : null,
        subtasks: subtasks,
      );
    }

    return task.copyWith(subtasks: subtasks);
  }

  /// Replaces all subtasks for [taskId] with [subtasks] inside a transaction.
  Future<List<SubtaskModel>> replaceSubtasksForTask(
    int taskId,
    List<SubtaskModel> subtasks,
  ) async {
    final db = await dbHelper.database;
    return await db.transaction((txn) async {
      await txn.delete(
        'subtask_completions',
        where: 'subtaskId IN (SELECT id FROM subtasks WHERE taskId = ?)',
        whereArgs: [taskId],
      );
      await txn.delete('subtasks', where: 'taskId = ?', whereArgs: [taskId]);
      final inserted = <SubtaskModel>[];
      for (var i = 0; i < subtasks.length; i++) {
        final sub = subtasks[i].copyWith(taskId: taskId, sortOrder: i);
        final map = sub.toMap()..remove('id');
        final newId = await txn.insert('subtasks', map);
        inserted.add(sub.copyWith(id: newId));
      }
      return inserted;
    });
  }

  /// Inserts a single subtask and returns its new row ID.
  Future<int> insertSubtask(SubtaskModel subtask) async {
    final db = await dbHelper.database;
    final map = subtask.toMap()..remove('id');
    return await db.insert('subtasks', map);
  }

  /// Toggles completion status of a single subtask.
  /// For recurring parent tasks, records per-date completion in `subtask_completions`.
  Future<int> toggleSubtaskCompletion(
    int subtaskId,
    bool isCompleted, {
    String? date,
    bool isRecurring = false,
  }) async {
    final db = await dbHelper.database;
    if (isRecurring) {
      final targetDate = date ?? _formatDate(DateTime.now());
      if (isCompleted) {
        final existing = await db.query(
          'subtask_completions',
          where: 'subtaskId = ? AND date = ?',
          whereArgs: [subtaskId, targetDate],
          limit: 1,
        );
        if (existing.isEmpty) {
          return await db.insert('subtask_completions', {
            'subtaskId': subtaskId,
            'date': targetDate,
            'completedAt': DateTime.now().toIso8601String(),
          });
        }
        return 1;
      } else {
        return await db.delete(
          'subtask_completions',
          where: 'subtaskId = ? AND date = ?',
          whereArgs: [subtaskId, targetDate],
        );
      }
    }
    return await db.update(
      'subtasks',
      {'isCompleted': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [subtaskId],
    );
  }

  /// Updates the title of a single subtask.
  Future<int> updateSubtaskTitle(int subtaskId, String title) async {
    final db = await dbHelper.database;
    return await db.update(
      'subtasks',
      {'title': title},
      where: 'id = ?',
      whereArgs: [subtaskId],
    );
  }

  /// Deletes a single subtask by ID.
  Future<int> deleteSubtask(int subtaskId) async {
    final db = await dbHelper.database;
    await db.delete(
      'subtask_completions',
      where: 'subtaskId = ?',
      whereArgs: [subtaskId],
    );
    return await db.delete('subtasks', where: 'id = ?', whereArgs: [subtaskId]);
  }

  /// Evaluates non-empty subtasks for [taskId] and auto-completes the parent
  /// task if at least one non-empty subtask exists and all are completed.
  /// Returns `true` if the parent transitioned from incomplete to completed.
  Future<bool> syncParentCompletionFromSubtasks(
    int taskId, {
    String? date,
  }) async {
    final task = await getTaskById(taskId, forDate: date);
    if (task == null || task.isCompleted) return false;

    final nonEmpty = task.subtasks
        .where((s) => s.title.trim().isNotEmpty)
        .toList();
    if (nonEmpty.isEmpty || !nonEmpty.every((s) => s.isCompleted)) {
      return false;
    }

    await toggleTaskCompletion(taskId, true, date: date);
    return true;
  }

  /// Persists the reordered [orderedSubtaskIds] sortOrder in SQLite.
  Future<void> reorderSubtasks(List<int> orderedSubtaskIds) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      for (var i = 0; i < orderedSubtaskIds.length; i++) {
        await txn.update(
          'subtasks',
          {'sortOrder': i},
          where: 'id = ?',
          whereArgs: [orderedSubtaskIds[i]],
        );
      }
    });
  }

  /// Checks if a recurring task was completed on a specific [dateStr] (`dd/MM/yyyy`).
  Future<bool> isTaskCompletedOnDate(int taskId, String dateStr) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'task_completions',
      where: 'taskId = ? AND date = ?',
      whereArgs: [taskId, dateStr],
      limit: 1,
    );
    return results.isNotEmpty;
  }

  /// Retrieves all completed dates (`dd/MM/yyyy`) for a given task ID.
  Future<List<String>> getCompletedDatesForTask(int taskId) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'task_completions',
      columns: ['date'],
      where: 'taskId = ?',
      whereArgs: [taskId],
      orderBy: 'completedAt DESC',
    );
    return results.map((row) => row['date'] as String).toList();
  }

  /// Explicitly records or clears completion for a task on a given date.
  Future<void> setTaskCompletionForDate(
    int taskId,
    String dateStr,
    bool isCompleted,
  ) async {
    final db = await dbHelper.database;
    final now = DateTime.now().toIso8601String();

    if (isCompleted) {
      await db.insert('task_completions', {
        'taskId': taskId,
        'date': dateStr,
        'completedAt': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } else {
      await db.delete(
        'task_completions',
        where: 'taskId = ? AND date = ?',
        whereArgs: [taskId, dateStr],
      );
    }
  }

  /// Toggles a task's completion status.
  /// For recurring tasks, logs or removes the completion in [task_completions] for [date]
  /// (defaulting to today). For one-off tasks, updates the [tasks] row.
  Future<int> toggleTaskCompletion(
    int id,
    bool isCompleted, {
    String? date,
  }) async {
    final db = await dbHelper.database;
    final now = DateTime.now().toIso8601String();
    final task = await getTaskById(id);

    if (task != null && task.isRecurring) {
      final targetDate = date ?? _formatDate(DateTime.now());
      if (isCompleted) {
        await db.insert('task_completions', {
          'taskId': id,
          'date': targetDate,
          'completedAt': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        // Rule 2: Marking parent completed completes all non-empty subtasks.
        for (final sub in task.subtasks) {
          if (sub.id == null || sub.title.trim().isEmpty) continue;
          final existing = await db.query(
            'subtask_completions',
            where: 'subtaskId = ? AND date = ?',
            whereArgs: [sub.id, targetDate],
            limit: 1,
          );
          if (existing.isEmpty) {
            await db.insert('subtask_completions', {
              'subtaskId': sub.id,
              'date': targetDate,
              'completedAt': now,
            });
          }
        }
      } else {
        await db.delete(
          'task_completions',
          where: 'taskId = ? AND date = ?',
          whereArgs: [id, targetDate],
        );
      }
      return await db.update(
        'tasks',
        {'updatedAt': now},
        where: 'id = ?',
        whereArgs: [id],
      );
    }

    if (isCompleted) {
      // Rule 2: Marking parent completed completes all non-empty subtasks.
      await db.update(
        'subtasks',
        {'isCompleted': 1},
        where: "taskId = ? AND TRIM(title) != ''",
        whereArgs: [id],
      );
    }

    return await db.update(
      'tasks',
      {
        'isCompleted': isCompleted ? 1 : 0,
        'completedAt': isCompleted ? now : null,
        'updatedAt': now,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Returns a list of counts of completed tasks per day for the current week (Mon-Sun),
  /// including both one-off tasks and recurring habit check-ins.
  Future<List<double>> getCurrentWeekCompletionStats() async {
    final db = await dbHelper.database;
    final now = DateTime.now();

    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day,
    );
    final endOfWeek = startOfWeekDate.add(
      const Duration(days: 6, hours: 23, minutes: 59, seconds: 59),
    );

    debugPrint(
      'Loading week stats from ${startOfWeekDate.toIso8601String()} to ${endOfWeek.toIso8601String()}',
    );

    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND completedAt >= ? AND completedAt <= ?',
      whereArgs: [
        startOfWeekDate.toIso8601String(),
        endOfWeek.toIso8601String(),
      ],
    );

    final habitResults = await db.query(
      'task_completions',
      where: 'completedAt >= ? AND completedAt <= ?',
      whereArgs: [
        startOfWeekDate.toIso8601String(),
        endOfWeek.toIso8601String(),
      ],
    );

    List<double> dailyCounts = List.filled(7, 0);

    void countRow(dynamic row) {
      final completedAtStr = row['completedAt'] as String?;
      if (completedAtStr != null) {
        try {
          final completedAt = DateTime.parse(completedAtStr);
          final dayOfWeek = completedAt.weekday - 1; // 0=Monday ... 6=Sunday
          if (dayOfWeek >= 0 && dayOfWeek < 7) {
            dailyCounts[dayOfWeek] += 1;
          }
        } catch (e) {
          debugPrint('Error parsing completedAt date: $e');
        }
      }
    }

    for (var row in results) {
      countRow(row);
    }
    for (var row in habitResults) {
      countRow(row);
    }

    debugPrint('Weekly stats: $dailyCounts');
    return dailyCounts;
  }

  /// Calculates the current consecutive day streak of completed tasks,
  /// including both one-off tasks and recurring habit check-ins.
  Future<int> getCurrentStreak() async {
    final db = await dbHelper.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND completedAt IS NOT NULL',
      orderBy: 'completedAt DESC',
    );

    final habitResults = await db.query(
      'task_completions',
      where: 'completedAt IS NOT NULL',
      orderBy: 'completedAt DESC',
    );

    if (results.isEmpty && habitResults.isEmpty) return 0;

    final completionDates = <DateTime>{};

    void addCompletionDate(dynamic row) {
      final completedAtStr = row['completedAt'] as String?;
      if (completedAtStr != null) {
        try {
          final completedAt = DateTime.parse(completedAtStr);
          final dateOnly = DateTime(
            completedAt.year,
            completedAt.month,
            completedAt.day,
          );
          completionDates.add(dateOnly);
        } catch (e) {
          debugPrint('Error parsing completedAt date for streak: $e');
        }
      }
    }

    for (var row in results) {
      addCompletionDate(row);
    }
    for (var row in habitResults) {
      addCompletionDate(row);
    }

    final sortedDates = completionDates.toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime currentDate = today;

    if (sortedDates.isNotEmpty && !sortedDates.contains(today)) {
      currentDate = today.subtract(const Duration(days: 1));
    }

    for (final date in sortedDates) {
      if (date.isAtSameMomentAs(currentDate)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(currentDate)) {
        break;
      }
    }

    debugPrint('Current streak: $streak days');
    return streak;
  }
}
