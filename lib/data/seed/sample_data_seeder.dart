import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/category_repository.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class SampleDataSeeder {
  static Future<void> seed({
    required CategoryRepository categoryRepo,
    required TaskRepository taskRepo,
    bool force = false,
  }) async {
    try {
      // 1. Check if categories already exist
      final existingCategories = await categoryRepo.getAllCategories();
      if (existingCategories.isNotEmpty && !force) {
        debugPrint('Database already seeded. Skipping.');
        return;
      }

      debugPrint(
        'Seeding database with default categories and sample tasks...',
      );

      // 2. Define default categories
      final categories = [
        const CategoryModel(
          id: 'work',
          name: 'Work',
          color: 0xFF4B68FF,
          iconIndex: 1,
        ),
        const CategoryModel(
          id: 'personal',
          name: 'Personal',
          color: 0xFFFF9800,
          iconIndex: 0,
        ),
        const CategoryModel(
          id: 'health',
          name: 'Health',
          color: 0xFF4CAF50,
          iconIndex: 2,
        ),
        const CategoryModel(
          id: 'shopping',
          name: 'Shopping',
          color: 0xFFE064F7,
          iconIndex: 3,
        ),
      ];

      for (final category in categories) {
        final exists = existingCategories.any((c) => c.id == category.id);
        if (!exists) {
          await categoryRepo.insertCategory(category);
        }
      }

      // 3. Define sample tasks with different dates/statuses to populate UI & charts
      final now = DateTime.now();
      final todayStr = DateFormat('dd/MM/yyyy').format(now);
      final yesterdayStr = DateFormat(
        'dd/MM/yyyy',
      ).format(now.subtract(const Duration(days: 1)));
      final twoDaysAgoStr = DateFormat(
        'dd/MM/yyyy',
      ).format(now.subtract(const Duration(days: 2)));

      final sampleTasks = [
        // Tasks for Today
        TaskModel(
          title: 'Project Standup',
          note: 'Discuss sprint goals and check blockers with the team.',
          date: todayStr,
          startTime: '09:30 AM',
          endTime: '10:00 AM',
          color: 0xFF4B68FF,
          remind: 10,
          isCompleted: false,
          categoryId: 'work',
          createdAt: now.toIso8601String(),
          updatedAt: now.toIso8601String(),
        ),
        TaskModel(
          title: 'Morning Run & Workout',
          note: 'Cardio run followed by core exercises.',
          date: todayStr,
          startTime: '07:00 AM',
          endTime: '08:00 AM',
          color: 0xFF4CAF50,
          remind: 5,
          isCompleted: true,
          categoryId: 'health',
          completedAt: now.toIso8601String(),
          createdAt: now.toIso8601String(),
          updatedAt: now.toIso8601String(),
        ),
        TaskModel(
          title: 'Buy Groceries',
          note: 'Milk, eggs, spinach, chicken breasts, and bread.',
          date: todayStr,
          startTime: '06:00 PM',
          endTime: '06:45 PM',
          color: 0xFFE064F7,
          remind: 15,
          isCompleted: true,
          categoryId: 'shopping',
          completedAt: now.toIso8601String(),
          createdAt: now.toIso8601String(),
          updatedAt: now.toIso8601String(),
        ),
        TaskModel(
          title: 'Read 10 pages',
          note: 'Read the next chapter of Atomic Habits.',
          date: todayStr,
          startTime: '09:00 PM',
          endTime: '09:30 PM',
          color: 0xFFFF9800,
          remind: 0,
          isCompleted: false,
          categoryId: 'personal',
          createdAt: now.toIso8601String(),
          updatedAt: now.toIso8601String(),
        ),

        // Tasks for Yesterday (to show historical trend / streak)
        TaskModel(
          title: 'Code Review',
          note: 'Review PRs for the authentication feature.',
          date: yesterdayStr,
          startTime: '02:00 PM',
          endTime: '03:00 PM',
          color: 0xFF4B68FF,
          remind: 0,
          isCompleted: true,
          categoryId: 'work',
          completedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
          createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
          updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        ),
        TaskModel(
          title: 'Yoga Practice',
          note: '20 minutes of flexibility yoga.',
          date: yesterdayStr,
          startTime: '08:00 AM',
          endTime: '08:30 AM',
          color: 0xFF4CAF50,
          remind: 5,
          isCompleted: true,
          categoryId: 'health',
          completedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
          createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
          updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        ),

        // Tasks for 2 Days Ago
        TaskModel(
          title: 'Weekly Meal Prep',
          note: 'Prepare lunch meals for Monday through Wednesday.',
          date: twoDaysAgoStr,
          startTime: '04:00 PM',
          endTime: '06:00 PM',
          color: 0xFFFF9800,
          remind: 10,
          isCompleted: true,
          categoryId: 'personal',
          completedAt: now.subtract(const Duration(days: 2)).toIso8601String(),
          createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
          updatedAt: now.subtract(const Duration(days: 2)).toIso8601String(),
        ),
      ];

      for (final task in sampleTasks) {
        await taskRepo.insertTask(task);
      }

      debugPrint('Database successfully seeded!');
    } catch (e) {
      debugPrint('Error seeding database: $e');
    }
  }
}
