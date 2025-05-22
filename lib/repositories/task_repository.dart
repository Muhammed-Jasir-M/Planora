import 'package:dedo/db/db_helper.dart';
import 'package:dedo/models/task_model.dart';
import 'package:flutter/material.dart';

class TaskRepository {
  final DBHelper dbHelper;

  TaskRepository(this.dbHelper);

  Future<int> insertTask(TaskModel task) async {
    final db = await dbHelper.database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<TaskModel>> getAllTasks() async {
    final db = await dbHelper.database;
    final results = await db.query('tasks');
    return results.map((result) => TaskModel.fromMap(result)).toList();
  }

  Future<List<TaskModel>> getTasksByCategory(String categoryId) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'tasks',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
    );
    return results.map((result) => TaskModel.fromMap(result)).toList();
  }

  Future<int> updateTask(TaskModel task) async {
    final db = await dbHelper.database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id, bool deleteAllRepeatTasks) async {
    final db = await dbHelper.database;

    if (deleteAllRepeatTasks) {
      final task = await getTaskById(id);
      if (task != null) {
        if (task.repeat != 'None') {
          return await db.delete(
            'tasks',
            where: 'title = ? AND note = ?',
            whereArgs: [task.title, task.note],
          );
        }
      }
    }

    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<TaskModel?> getTaskById(int id) async {
    final db = await dbHelper.database;
    final results = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isNotEmpty) return TaskModel.fromMap(results.first);
    return null;
  }

  Future<int> toggleTaskCompletion(int id, bool isCompleted) async {
    final db = await dbHelper.database;
    final now = DateTime.now().toIso8601String();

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

  Future<List<double>> getCurrentWeekCompletionStats() async {
    final db = await dbHelper.database;
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND date >= ?',
      whereArgs: [startOfWeek.toIso8601String()],
    );

    List<double> dailyCounts = List.filled(7, 0);

    for (var row in results) {
      final dateStr = row['date'] as String?;
      if (dateStr != null) {
        try {
          final date = DateTime.parse(dateStr);
          final dayOfWeek = date.weekday - 1; // 0=Monday, 6=Sunday
          if (dayOfWeek >= 0 && dayOfWeek < 7) {
            dailyCounts[dayOfWeek] += 1;
          }
        } catch (e) {
          debugPrint('Error parsing date: $e');
        }
      }
    }

    return dailyCounts;
  }

  Future<int> getCurrentStreak() async {
    final db = await dbHelper.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Get all completed tasks with their completion dates
    final results = await db.query(
      'tasks',
      where: 'isCompleted = 1 AND completedAt IS NOT NULL',
      orderBy: 'completedAt DESC',
    );

    int streak = 0;
    DateTime currentDate = today;

    // Convert all completion dates to unique dates
    final completionDates =
        results
            .map((row) {
              final completedAt = row['completedAt'] as String?;
              if (completedAt != null) {
                final dateTime = DateTime.parse(completedAt);
                return DateTime(dateTime.year, dateTime.month, dateTime.day);
              }
              return null;
            })
            .whereType<DateTime>()
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    // Calculate streak
    for (final date in completionDates) {
      if (date.isAtSameMomentAs(currentDate)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(currentDate)) {
        // If we find a date before our current streak, break
        break;
      }
    }

    return streak;
  }
}
