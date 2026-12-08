import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/checklist_item_model.dart';
import 'package:planora/data/models/checklist_model.dart';
import 'package:planora/data/models/note_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/category_repository.dart';
import 'package:planora/data/repositories/checklists_repository.dart';
import 'package:planora/data/repositories/notes_repository.dart';
import 'package:planora/data/repositories/task_repository.dart';

class SampleDataSeeder {
  /// Standard curated default categories for Planora.
  static const defaultCategories = [
    CategoryModel(
      id: 'work',
      name: 'Work',
      color: 0xFF4B68FF,
      iconIndex: 1, // briefcase
    ),
    CategoryModel(
      id: 'personal',
      name: 'Personal',
      color: 0xFFFF9800,
      iconIndex: 44, // user
    ),
    CategoryModel(
      id: 'health',
      name: 'Health',
      color: 0xFF4CAF50,
      iconIndex: 9, // heartPulse
    ),
    CategoryModel(
      id: 'study',
      name: 'Study',
      color: 0xFF9C27B0,
      iconIndex: 4, // graduationCap
    ),
    CategoryModel(
      id: 'fitness',
      name: 'Fitness',
      color: 0xFFFF5722,
      iconIndex: 8, // dumbbell
    ),
    CategoryModel(
      id: 'finance',
      name: 'Finance',
      color: 0xFF009688,
      iconIndex: 20, // wallet
    ),
    CategoryModel(
      id: 'shopping',
      name: 'Shopping',
      color: 0xFFE064F7,
      iconIndex: 6, // cartShopping
    ),
    CategoryModel(
      id: 'routine',
      name: 'Routine',
      color: 0xFF00B2E7,
      iconIndex: 0, // listCheck
    ),
  ];

  /// Seeds default categories if the database categories table is completely empty.
  static Future<void> seedDefaultCategoriesIfEmpty(
    CategoryRepository categoryRepo,
  ) async {
    try {
      final existingCategories = await categoryRepo.getAllCategories();
      if (existingCategories.isEmpty) {
        for (final category in defaultCategories) {
          await categoryRepo.insertCategory(category);
        }
        debugPrint(
          'Default categories successfully seeded on initial startup.',
        );
      }
    } catch (e) {
      debugPrint('Error seeding initial default categories: $e');
    }
  }

  static Future<void> seed({
    required CategoryRepository categoryRepo,
    required TaskRepository taskRepo,
    NotesRepository? notesRepo,
    ChecklistsRepository? checklistsRepo,
    bool force = false,
  }) async {
    try {
      final existingCategories = await categoryRepo.getAllCategories();
      final existingTasks = await taskRepo.getAllTasks();
      final existingNotes = notesRepo == null
          ? const <NoteModel>[]
          : await notesRepo.getAllNotes();
      final existingChecklists = checklistsRepo == null
          ? const <ChecklistModel>[]
          : await checklistsRepo.getAllChecklists();

      if (existingCategories.isNotEmpty &&
          existingTasks.isNotEmpty &&
          (notesRepo == null || existingNotes.isNotEmpty) &&
          (checklistsRepo == null || existingChecklists.isNotEmpty) &&
          !force) {
        debugPrint('Database already seeded. Skipping.');
        return;
      }

      debugPrint(
        'Seeding database with default categories, sample tasks, daily habits, notes, and quick lists...',
      );

      // Seed categories
      for (final category in defaultCategories) {
        final exists = existingCategories.any((c) => c.id == category.id);
        if (!exists) {
          await categoryRepo.insertCategory(category);
        }
      }

      // Define sample dates
      final now = DateTime.now();
      final todayStr = DateFormat('dd/MM/yyyy').format(now);
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayStr = DateFormat('dd/MM/yyyy').format(yesterday);
      final twoDaysAgo = now.subtract(const Duration(days: 2));
      final twoDaysAgoStr = DateFormat('dd/MM/yyyy').format(twoDaysAgo);
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowStr = DateFormat('dd/MM/yyyy').format(tomorrow);

      // Define sample tasks and recurring habits with initial completion dates
      final sampleTaskSpecs = <(TaskModel, List<String>)>[
        // Daily Habit: Brushing & Morning Care
        (
          TaskModel(
            title: 'Brush Teeth & Morning Care',
            note: 'Oral care and refreshing morning facial routine.',
            date: twoDaysAgoStr,
            startTime: '07:00 AM',
            endTime: '07:15 AM',
            color: 0xFF4CAF50,
            remind: 5,
            categoryId: 'health',
            recurrenceType: 'daily',
            priority: 2,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr, yesterdayStr, todayStr],
        ),

        // Daily Habit: Hydration
        (
          TaskModel(
            title: 'Morning Glass of Water & Hydrate',
            note: 'Drink 500ml water right after waking up.',
            date: twoDaysAgoStr,
            startTime: '07:15 AM',
            endTime: '07:30 AM',
            color: 0xFF00B2E7,
            remind: 5,
            categoryId: 'health',
            recurrenceType: 'daily',
            priority: 2,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr, yesterdayStr, todayStr],
        ),

        // Daily Habit: Mindfulness / Meditation
        (
          TaskModel(
            title: '10-Min Mindfulness Meditation',
            note: 'Mindful breathing, presence and positive intention setting.',
            date: twoDaysAgoStr,
            startTime: '07:30 AM',
            endTime: '07:45 AM',
            color: 0xFFFF9800,
            remind: 5,
            categoryId: 'personal',
            recurrenceType: 'daily',
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [yesterdayStr],
        ),

        // Weekdays Habit: Morning Workout
        (
          TaskModel(
            title: 'Morning Workout & Stretch',
            note: '30-minute cardio circuit followed by core flexibility.',
            date: twoDaysAgoStr,
            startTime: '06:30 AM',
            endTime: '07:30 AM',
            color: 0xFFFF5722,
            remind: 10,
            categoryId: 'fitness',
            recurrenceType: 'weekdays',
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr, yesterdayStr],
        ),

        // Weekdays Habit: Deep Work Block
        (
          TaskModel(
            title: 'Deep Work Block (Pomodoro)',
            note: 'Focused distraction-free deep work on core deliverables.',
            date: twoDaysAgoStr,
            startTime: '09:30 AM',
            endTime: '11:00 AM',
            color: 0xFF4B68FF,
            remind: 10,
            categoryId: 'work',
            recurrenceType: 'weekdays',
            recurrenceEndDate: DateFormat('dd/MM/yyyy')
                .format(now.add(const Duration(days: 60))),
            priority: 3,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr],
        ),

        // Daily Habit: Evening Walk
        (
          TaskModel(
            title: 'Evening Walk & Fresh Air',
            note:
                '30-minute outdoor walk for clearing the mind and daily steps.',
            date: twoDaysAgoStr,
            startTime: '06:00 PM',
            endTime: '06:30 PM',
            color: 0xFFFF5722,
            remind: 10,
            categoryId: 'fitness',
            recurrenceType: 'daily',
            priority: 0,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [yesterdayStr],
        ),

        // Daily Habit: Evening Reading
        (
          TaskModel(
            title: 'Daily Reading (15 Pages)',
            note: 'Read the next chapter of Atomic Habits before bed.',
            date: twoDaysAgoStr,
            startTime: '09:00 PM',
            endTime: '09:30 PM',
            color: 0xFF9C27B0,
            remind: 10,
            categoryId: 'study',
            recurrenceType: 'daily',
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr, yesterdayStr],
        ),

        // Daily Habit: Journaling
        (
          TaskModel(
            title: 'Evening Journaling & Reflection',
            note: '3 things I am grateful for and quick daily reflection.',
            date: twoDaysAgoStr,
            startTime: '09:45 PM',
            endTime: '10:00 PM',
            color: 0xFFFF9800,
            remind: 5,
            categoryId: 'personal',
            recurrenceType: 'daily',
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr],
        ),

        // Daily Habit: Sleep Routine
        (
          TaskModel(
            title: 'Wind Down & Sleep Routine',
            note: 'Turn off screens by 10:15 PM for 8 hours of restorative sleep.',
            date: todayStr,
            startTime: '10:30 PM',
            endTime: '06:30 AM',
            color: 0xFF4CAF50,
            remind: 15,
            categoryId: 'health',
            recurrenceType: 'daily',
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),

        // Custom Habit: Weekly Review (Mondays & Fridays)
        (
          TaskModel(
            title: 'Weekly Review & Planning',
            note: 'Review key objectives, reflect on milestones, and align priorities.',
            date: twoDaysAgoStr,
            startTime: '05:00 PM',
            endTime: '05:45 PM',
            color: 0xFF4B68FF,
            remind: 15,
            categoryId: 'work',
            recurrenceType: 'custom',
            recurrenceDays: '1,5',
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [twoDaysAgoStr],
        ),

        // One-off Task: Today (Pending)
        (
          TaskModel(
            title: 'Project Sprint Standup',
            note: 'Sync with product and engineering leads on milestone progress.',
            date: todayStr,
            startTime: '10:00 AM',
            endTime: '10:30 AM',
            color: 0xFF4B68FF,
            remind: 10,
            isCompleted: false,
            categoryId: 'work',
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),

        // One-off Task: Today (Pending)
        (
          TaskModel(
            title: 'Team Design & Feature Review',
            note: 'Walk through the latest UI prototypes and gather team feedback.',
            date: todayStr,
            startTime: '03:00 PM',
            endTime: '03:45 PM',
            color: 0xFF4B68FF,
            remind: 10,
            isCompleted: false,
            categoryId: 'work',
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),

        // One-off Task: Today (Completed)
        (
          TaskModel(
            title: 'Grocery Restock',
            note: 'Fresh greens, Greek yogurt, oats, and fruit.',
            date: todayStr,
            startTime: '05:30 PM',
            endTime: '06:15 PM',
            color: 0xFFE064F7,
            remind: 15,
            isCompleted: true,
            categoryId: 'shopping',
            completedAt: now.toIso8601String(),
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),

        // One-off Task: Tomorrow (Upcoming)
        (
          TaskModel(
            title: 'Monthly Budget & Expense Review',
            note: 'Reconcile bills, subscriptions, and investments.',
            date: tomorrowStr,
            startTime: '11:00 AM',
            endTime: '11:45 AM',
            color: 0xFF009688,
            remind: 15,
            isCompleted: false,
            categoryId: 'finance',
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),

        // One-off Task: Tomorrow (Upcoming)
        (
          TaskModel(
            title: 'Quarterly Architecture Presentation',
            note: 'Finalize design deck for the offline-first sync proposal.',
            date: tomorrowStr,
            startTime: '02:00 PM',
            endTime: '03:15 PM',
            color: 0xFF4B68FF,
            remind: 30,
            isCompleted: false,
            categoryId: 'work',
            createdAt: now.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          [],
        ),
      ];

      for (final spec in sampleTaskSpecs) {
        final task = spec.$1;
        final completionDates = spec.$2;

        final existing = existingTasks.where((t) => t.title == task.title);
        final int taskId;
        if (existing.isEmpty) {
          taskId = await taskRepo.insertTask(task);
        } else {
          taskId = existing.first.id!;
        }

        // Populate sample completion check-ins for habits
        for (final completedDate in completionDates) {
          final isAlreadyCompleted = await taskRepo.isTaskCompletedOnDate(
            taskId,
            completedDate,
          );
          if (!isAlreadyCompleted) {
            await taskRepo.setTaskCompletionForDate(
              taskId,
              completedDate,
              true,
            );
          }
        }
      }

      // Seed sample notes that use the existing task categories as tags.
      if (notesRepo != null) {
        final sampleNotes = <NoteModel>[
          NoteModel(
            title: "This week's priorities",
            body: 'Finish the offline-first sync proposal, prepare the design review deck, and block two hours for deep work each morning.',
            color: 0xFF4B68FF,
            categoryId: 'work',
            isPinned: true,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: now.toIso8601String(),
          ),
          NoteModel(
            title: 'Books to read next',
            body: 'Atomic Habits, Deep Work, and The Almanack of Naval Ravikant. Add a short reflection after each chapter.',
            color: 0xFF9C27B0,
            categoryId: 'study',
            isPinned: true,
            createdAt: yesterday.toIso8601String(),
            updatedAt: yesterday.toIso8601String(),
          ),
          NoteModel(
            title: 'Grocery & meal ideas',
            body: 'Greek yogurt, oats, berries, spinach, eggs, chicken, brown rice, and olive oil for the week.',
            color: 0xFFE064F7,
            categoryId: 'shopping',
            isPinned: false,
            createdAt: yesterday.toIso8601String(),
            updatedAt: twoDaysAgo.toIso8601String(),
          ),
          NoteModel(
            title: 'Health check-in',
            body: 'Book a dental appointment, refill vitamin D, and plan three workouts for next week.',
            color: 0xFF4CAF50,
            categoryId: 'health',
            isPinned: false,
            createdAt: twoDaysAgo.toIso8601String(),
            updatedAt: twoDaysAgo.toIso8601String(),
          ),
        ];

        for (final note in sampleNotes) {
          final exists = existingNotes.any((n) => n.title == note.title);
          if (!exists) {
            await notesRepo.insertNote(note);
          }
        }
      }

      // Seed sample reusable quick lists with quantities and categories.
      if (checklistsRepo != null) {
        final sampleChecklists = <(ChecklistModel, List<ChecklistItemModel>)>[
          (
            ChecklistModel(
              title: 'Weekly groceries',
              note: 'Budget ₹1,500 — check fresh produce first',
              color: 0xFFE064F7,
              categoryId: 'shopping',
              isPinned: true,
              createdAt: twoDaysAgo.toIso8601String(),
              updatedAt: now.toIso8601String(),
            ),
            [
              ChecklistItemModel(
                checklistId: 0,
                title: 'Milk',
                quantity: 2,
                unit: 'L',
                groupName: 'Dairy',
                categoryId: 'shopping',
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Eggs',
                quantity: 12,
                unit: 'pcs',
                groupName: 'Dairy',
                categoryId: 'shopping',
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Spinach',
                quantity: 0.5,
                unit: 'kg',
                groupName: 'Vegetables',
                categoryId: 'shopping',
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Tomatoes',
                quantity: 1,
                unit: 'kg',
                groupName: 'Vegetables',
                categoryId: 'shopping',
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Apples',
                quantity: 1,
                unit: 'kg',
                groupName: 'Fruits',
                categoryId: 'shopping',
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Olive oil',
                quantity: 1,
                unit: 'L',
                groupName: 'Pantry',
                categoryId: 'shopping',
                isChecked: true,
                createdAt: now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              ),
            ],
          ),
          (
            ChecklistModel(
              title: 'Travel packing',
              note: 'Keep passport & chargers in carry-on',
              color: 0xFF4B68FF,
              categoryId: 'personal',
              isPinned: false,
              createdAt: yesterday.toIso8601String(),
              updatedAt: yesterday.toIso8601String(),
            ),
            [
              ChecklistItemModel(
                checklistId: 0,
                title: 'Passport',
                groupName: 'Documents',
                categoryId: 'personal',
                createdAt: yesterday.toIso8601String(),
                updatedAt: yesterday.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Phone charger',
                quantity: 2,
                unit: 'pcs',
                groupName: 'Tech',
                categoryId: 'personal',
                createdAt: yesterday.toIso8601String(),
                updatedAt: yesterday.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'T-shirts',
                quantity: 4,
                unit: 'pcs',
                groupName: 'Clothing',
                categoryId: 'personal',
                createdAt: yesterday.toIso8601String(),
                updatedAt: yesterday.toIso8601String(),
              ),
              ChecklistItemModel(
                checklistId: 0,
                title: 'Toothbrush',
                groupName: 'Toiletries',
                categoryId: 'health',
                isChecked: true,
                createdAt: yesterday.toIso8601String(),
                updatedAt: yesterday.toIso8601String(),
              ),
            ],
          ),
        ];

        for (final spec in sampleChecklists) {
          final checklist = spec.$1;
          final items = spec.$2;
          final existing = existingChecklists
              .where((list) => list.title == checklist.title)
              .toList();

          final int listId;
          final Set<String> existingItemTitles;
          if (existing.isEmpty) {
            listId = await checklistsRepo.insertChecklist(checklist);
            existingItemTitles = const <String>{};
          } else {
            listId = existing.first.id!;
            existingItemTitles = existing.first.items
                .map((item) => item.title)
                .toSet();
          }

          for (final item in items) {
            if (!existingItemTitles.contains(item.title)) {
              await checklistsRepo.insertItem(
                item.copyWith(checklistId: listId),
              );
            }
          }
        }
      }

      debugPrint(
        'Database successfully seeded with sample habits, tasks, notes & quick lists!',
      );
    } catch (e) {
      debugPrint('Error seeding database: $e');
      rethrow;
    }
  }
}
