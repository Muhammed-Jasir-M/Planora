import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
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
      completedSubtaskIds =
          subCompletions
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
    final recurringIds =
        parsedTasks
            .where((t) => t.isRecurring && t.id != null)
            .map((t) => t.id!)
            .toSet();

    final subtasksMap = await _loadSubtasksMap(
      db,
      targetDate: targetDate,
      recurringTaskIds: recurringIds,
    );

    return parsedTasks.map((task) {
      final subtasks =
          task.id != null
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
    final recurringIds =
        parsedTasks
            .where((t) => t.isRecurring && t.id != null)
            .map((t) => t.id!)
            .toSet();

    final subtasksMap = await _loadSubtasksMap(
      db,
      targetDate: targetDate,
      recurringTaskIds: recurringIds,
    );

    return parsedTasks.map((task) {
      final subtasks =
          task.id != null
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

  /// Parses a stored `dd/MM/yyyy` date string into a local [DateTime].
  DateTime? _parseStoredDate(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  /// Gets tasks filtered by an inclusive date range, ordered by date ascending.
  Future<List<TaskModel>> getTasksByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final allTasks = await getAllTasks();
    final filtered =
        allTasks.where((task) {
          final parsed = _parseStoredDate(task.date);
          if (parsed == null) return false;
          return !parsed.isBefore(start) && !parsed.isAfter(end);
        }).toList();
    filtered.sort((a, b) {
      final da = _parseStoredDate(a.date) ?? DateTime(2100);
      final db = _parseStoredDate(b.date) ?? DateTime(2100);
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
    };
  }

  /// Replaces all SQLite tables from a validated backup payload inside one transaction.
  Future<void> restoreBackupSnapshot({
    required List<Map<String, dynamic>> categories,
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> taskCompletions,
    required List<Map<String, dynamic>> subtasks,
    required List<Map<String, dynamic>> subtaskCompletions,
  }) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('subtask_completions');
      await txn.delete('subtasks');
      await txn.delete('task_completions');
      await txn.delete('tasks');
      await txn.delete('categories');

      for (final cat in categories) {
        await txn.insert('categories', cat);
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
      where:
          'subtaskId IN (SELECT id FROM subtasks WHERE taskId IN (SELECT id FROM tasks WHERE isCompleted = 1))',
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
        final completedSubIds =
            subCompletions
                .map((r) => r['subtaskId'] as int?)
                .whereType<int>()
                .toSet();
        subtasks =
            subtasks
                .map(
                  (s) =>
                      s.id != null
                          ? s.copyWith(
                            isCompleted: completedSubIds.contains(s.id),
                          )
                          : s,
                )
                .toList();
      }
      final isDone = completions.isNotEmpty;
      return task.copyWith(
        isCompleted: isDone,
        completedAt:
            isDone ? completions.first['completedAt'] as String? : null,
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

    final sortedDates =
        completionDates.toList()..sort((a, b) => b.compareTo(a));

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

  /// Provides a summary of task counts: completed, pending, overdue, total.
  Future<Map<String, int>> getTaskCompletionSummary({String? forDate}) async {
    final tasks = await getAllTasks(forDate: forDate);

    int completed = 0;
    int pending = 0;
    int overdue = 0;
    final now = DateTime.now();

    for (var task in tasks) {
      if (task.isCompleted) {
        completed++;
      } else {
        pending++;
        if (!task.isRecurring && task.date.isNotEmpty) {
          try {
            final parts = task.date.split('/');
            if (parts.length == 3) {
              final dueDate = DateTime(
                int.parse(parts[2]),
                int.parse(parts[1]),
                int.parse(parts[0]),
              );
              if (dueDate.isBefore(DateTime(now.year, now.month, now.day))) {
                overdue++;
              }
            }
          } catch (e) {
            debugPrint('Error parsing due date: $e');
          }
        }
      }
    }

    return {
      'completed': completed,
      'pending': pending,
      'overdue': overdue,
      'total': tasks.length,
    };
  }

  /// Returns daily counts of completed tasks for the current month.
  Future<List<double>> getMonthlyCompletionStats() async {
    final db = await dbHelper.database;
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND completedAt >= ? AND completedAt <= ?',
      whereArgs: [startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
    );

    final habitResults = await db.query(
      'task_completions',
      where: 'completedAt >= ? AND completedAt <= ?',
      whereArgs: [startOfMonth.toIso8601String(), endOfMonth.toIso8601String()],
    );

    final daysInMonth = endOfMonth.day;
    List<double> dailyCounts = List.filled(daysInMonth, 0);

    void countMonthlyRow(dynamic row) {
      final completedAtStr = row['completedAt'] as String?;
      if (completedAtStr != null) {
        try {
          final completedAt = DateTime.parse(completedAtStr);
          if (completedAt.month == now.month && completedAt.year == now.year) {
            final dayOfMonth = completedAt.day - 1;
            if (dayOfMonth >= 0 && dayOfMonth < dailyCounts.length) {
              dailyCounts[dayOfMonth] += 1;
            }
          }
        } catch (e) {
          debugPrint('Error parsing date for monthly stats: $e');
        }
      }
    }

    for (var row in results) {
      countMonthlyRow(row);
    }
    for (var row in habitResults) {
      countMonthlyRow(row);
    }

    return dailyCounts;
  }

  /// Returns completion rates (%) per category.
  Future<Map<String, double>> getCategoryCompletionStats() async {
    final tasks = await getAllTasks();
    final categoryStats = <String, Map<String, int>>{};

    for (var task in tasks) {
      final categoryId = task.categoryId ?? 'Uncategorized';
      categoryStats.putIfAbsent(categoryId, () => {'completed': 0, 'total': 0});
      categoryStats[categoryId]!['total'] =
          categoryStats[categoryId]!['total']! + 1;

      if (task.isCompleted) {
        categoryStats[categoryId]!['completed'] =
            categoryStats[categoryId]!['completed']! + 1;
      }
    }

    final completionRates = <String, double>{};
    categoryStats.forEach((category, stats) {
      final total = stats['total']!;
      final completed = stats['completed']!;
      completionRates[category] = total > 0 ? (completed / total) * 100 : 0.0;
    });

    return completionRates;
  }

  /// Calculates the longest consecutive day streak of completed tasks.
  Future<int> getLongestStreak() async {
    final db = await dbHelper.database;

    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND completedAt IS NOT NULL',
      orderBy: 'completedAt ASC',
    );

    final habitResults = await db.query(
      'task_completions',
      where: 'completedAt IS NOT NULL',
      orderBy: 'completedAt ASC',
    );

    if (results.isEmpty && habitResults.isEmpty) return 0;

    final completionDates = <DateTime>{};

    void addDate(dynamic row) {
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
          debugPrint('Error parsing date for longest streak: $e');
        }
      }
    }

    for (var row in results) {
      addDate(row);
    }
    for (var row in habitResults) {
      addDate(row);
    }

    final sortedDates = completionDates.toList()..sort();

    int longestStreak = 0;
    int currentStreak = 1;

    for (int i = 1; i < sortedDates.length; i++) {
      final currentDate = sortedDates[i];
      final previousDate = sortedDates[i - 1];

      if (currentDate.difference(previousDate).inDays == 1) {
        currentStreak++;
      } else {
        longestStreak =
            longestStreak > currentStreak ? longestStreak : currentStreak;
        currentStreak = 1;
      }
    }

    return longestStreak > currentStreak ? longestStreak : currentStreak;
  }
}
