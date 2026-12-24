import 'dart:convert';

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

  /// Seeds full sample data on startup ONLY when the database has no existing
  /// categories, tasks, notes, or checklists (works in both debug & release).
  static Future<void> seedIfDatabaseEmpty({
    required CategoryRepository categoryRepo,
    required TaskRepository taskRepo,
    required NotesRepository notesRepo,
    required ChecklistsRepository checklistsRepo,
  }) async {
    try {
      final hasCategories = (await categoryRepo.getAllCategories()).isNotEmpty;
      final hasTasks = (await taskRepo.getAllTasks()).isNotEmpty;
      final hasNotes = (await notesRepo.getAllNotes()).isNotEmpty;
      final hasChecklists =
          (await checklistsRepo.getAllChecklists()).isNotEmpty;
      if (hasCategories || hasTasks || hasNotes || hasChecklists) {
        return;
      }
      await seed(
        categoryRepo: categoryRepo,
        taskRepo: taskRepo,
        notesRepo: notesRepo,
        checklistsRepo: checklistsRepo,
        force: true,
      );
    } catch (e) {
      debugPrint('Error auto-seeding empty database: $e');
    }
  }

  static Future<void> seed({
    required CategoryRepository categoryRepo,
    required TaskRepository taskRepo,
    NotesRepository? notesRepo,
    ChecklistsRepository? checklistsRepo,
    bool force = false,
    bool clearExisting = false,
  }) async {
    try {
      if (clearExisting) {
        await taskRepo.restoreBackupSnapshot(
          categories: const [],
          tasks: const [],
          taskCompletions: const [],
          subtasks: const [],
          subtaskCompletions: const [],
          focusSessions: const [],
          notes: const [],
          checklists: const [],
          checklistItems: const [],
        );
      }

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
      final existingCategoryIds = existingCategories.map((c) => c.id).toSet();
      for (final category in defaultCategories) {
        if (!existingCategoryIds.contains(category.id)) {
          await categoryRepo.insertCategory(category);
        }
      }

      // Define sample dates & ISO timestamps once
      final now = DateTime.now();
      final nowIso = now.toIso8601String();
      final todayStr = DateFormat('dd/MM/yyyy').format(now);
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayIso = yesterday.toIso8601String();
      final yesterdayStr = DateFormat('dd/MM/yyyy').format(yesterday);
      final twoDaysAgo = now.subtract(const Duration(days: 2));
      final twoDaysAgoIso = twoDaysAgo.toIso8601String();
      final twoDaysAgoStr = DateFormat('dd/MM/yyyy').format(twoDaysAgo);
      final tomorrowStr = DateFormat('dd/MM/yyyy')
          .format(now.add(const Duration(days: 1)));
      final sixtyDaysLaterStr = DateFormat('dd/MM/yyyy')
          .format(now.add(const Duration(days: 60)));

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
            recurrenceEndDate: sixtyDaysLaterStr,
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

      final existingTaskIdsByTitle = <String, int>{
        for (final task in existingTasks)
          if (task.id != null) task.title: task.id!,
      };

      for (final spec in sampleTaskSpecs) {
        final task = spec.$1;
        final completionDates = spec.$2;

        final existingId = existingTaskIdsByTitle[task.title];
        final taskId = existingId ?? await taskRepo.insertTask(task);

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
            body: jsonEncode([
              {'insert': 'Top Focus'},
              {
                'insert': '\n',
                'attributes': {'header': 2},
              },
              {
                'insert': 'Finish offline-first sync proposal',
                'attributes': {'bold': true},
              },
              {
                'insert': '\n',
                'attributes': {'list': 'unchecked'},
              },
              {'insert': 'Prepare design review deck'},
              {
                'insert': '\n',
                'attributes': {'list': 'unchecked'},
              },
              {'insert': 'Block 2 hours for deep work every morning'},
              {
                'insert': '\n',
                'attributes': {'list': 'checked'},
              },
            ]),
            color: 0xFF4B68FF,
            categoryId: 'work',
            isPinned: true,
            createdAt: twoDaysAgoIso,
            updatedAt: nowIso,
          ),
          NoteModel(
            title: 'Books to read next',
            body: jsonEncode([
              {'insert': 'Reading List'},
              {
                'insert': '\n',
                'attributes': {'header': 2},
              },
              {
                'insert': 'Atomic Habits',
                'attributes': {'bold': true},
              },
              {'insert': ' — James Clear'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
              {
                'insert': 'Deep Work',
                'attributes': {'bold': true},
              },
              {'insert': ' — Cal Newport'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
              {'insert': 'The Almanack of Naval Ravikant'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
              {
                'insert': 'Add a short reflection after each chapter.',
                'attributes': {'italic': true},
              },
              {'insert': '\n'},
            ]),
            color: 0xFF9C27B0,
            categoryId: 'study',
            isPinned: true,
            createdAt: yesterdayIso,
            updatedAt: yesterdayIso,
          ),
          NoteModel(
            title: 'Grocery & meal ideas',
            body: jsonEncode([
              {'insert': 'Weekly Staples'},
              {
                'insert': '\n',
                'attributes': {'header': 2},
              },
              {'insert': 'Breakfast: Greek yogurt, oats, and berries'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
              {'insert': 'Protein: Eggs and grilled chicken'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
              {'insert': 'Sides: Spinach, brown rice, and olive oil'},
              {
                'insert': '\n',
                'attributes': {'list': 'bullet'},
              },
            ]),
            color: 0xFFE064F7,
            categoryId: 'shopping',
            isPinned: false,
            createdAt: twoDaysAgoIso,
            updatedAt: yesterdayIso,
          ),
          NoteModel(
            title: 'Health check-in',
            body: jsonEncode([
              {'insert': 'Book dental appointment'},
              {
                'insert': '\n',
                'attributes': {'list': 'unchecked'},
              },
              {'insert': 'Refill vitamin D'},
              {
                'insert': '\n',
                'attributes': {'list': 'checked'},
              },
              {'insert': 'Plan three workouts for next week'},
              {
                'insert': '\n',
                'attributes': {'list': 'unchecked'},
              },
            ]),
            color: 0xFF4CAF50,
            categoryId: 'health',
            isPinned: false,
            createdAt: twoDaysAgoIso,
            updatedAt: twoDaysAgoIso,
          ),
        ];

        final existingNoteTitles = existingNotes.map((n) => n.title).toSet();
        for (final note in sampleNotes) {
          if (!existingNoteTitles.contains(note.title)) {
            await notesRepo.insertNote(note);
          }
        }

        // Seed sample Timeline-only Daily Notes for Today and Yesterday.
        final todayDailyKey = DateFormat('yyyy-MM-dd').format(now);
        final yesterdayDailyKey = DateFormat('yyyy-MM-dd').format(yesterday);
        final sampleDailyNotes = [
          NoteModel(
            title: DateFormat('d MMM yyyy').format(now),
            body: jsonEncode([
              {
                'insert': 'Today Focus & Log\n',
                'attributes': {'header': 2},
              },
              {'insert': 'Review sprint tasks and wrap up design polish.'},
              {
                'insert': '\n',
                'attributes': {'list': 'checked'},
              },
              {'insert': 'Write end-of-day reflection before 8 PM.'},
              {
                'insert': '\n',
                'attributes': {'list': 'unchecked'},
              },
            ]),
            color: 0xFF00B2E7,
            isPinned: false,
            dailyDate: todayDailyKey,
            createdAt: nowIso,
            updatedAt: nowIso,
          ),
          NoteModel(
            title: DateFormat('d MMM yyyy').format(yesterday),
            body: jsonEncode([
              {
                'insert': 'Yesterday Summary\n',
                'attributes': {'header': 2},
              },
              {
                'insert':
                    'Completed morning routine and cleared backlog items.\n',
              },
            ]),
            color: 0xFF4CAF50,
            isPinned: false,
            dailyDate: yesterdayDailyKey,
            createdAt: yesterdayIso,
            updatedAt: yesterdayIso,
          ),
        ];

        for (final dailyNote in sampleDailyNotes) {
          final key = dailyNote.dailyDate;
          if (key != null && await notesRepo.getDailyNoteForDate(key) == null) {
            await notesRepo.insertNote(dailyNote);
          }
        }
      }

      // Seed sample reusable quick lists with quantities and categories.
      if (checklistsRepo != null) {
        ChecklistItemModel item(
          String title, {
          double quantity = 1,
          String unit = '',
          String groupName = '',
          String categoryId = 'shopping',
          bool isChecked = false,
          int position = 0,
          String? timestamp,
        }) {
          final ts = timestamp ?? nowIso;
          return ChecklistItemModel(
            checklistId: 0,
            title: title,
            quantity: quantity,
            unit: unit,
            groupName: groupName,
            categoryId: categoryId,
            isChecked: isChecked,
            position: position,
            createdAt: ts,
            updatedAt: ts,
          );
        }

        final sampleChecklists = <(ChecklistModel, List<ChecklistItemModel>)>[
          (
            ChecklistModel(
              title: 'Weekly groceries',
              note: 'Budget ₹1,500 — check fresh produce first',
              color: 0xFFE064F7,
              categoryId: 'shopping',
              isPinned: true,
              createdAt: twoDaysAgoIso,
              updatedAt: nowIso,
            ),
            [
              item(
                'Milk',
                quantity: 2,
                unit: 'L',
                groupName: 'Dairy',
                position: 0,
              ),
              item(
                'Eggs',
                quantity: 12,
                unit: 'pcs',
                groupName: 'Dairy',
                position: 1,
              ),
              item(
                'Spinach',
                quantity: 0.5,
                unit: 'kg',
                groupName: 'Vegetables',
                position: 2,
              ),
              item(
                'Tomatoes',
                quantity: 1,
                unit: 'kg',
                groupName: 'Vegetables',
                position: 3,
              ),
              item(
                'Apples',
                quantity: 1,
                unit: 'kg',
                groupName: 'Fruits',
                position: 4,
              ),
              item(
                'Olive oil',
                quantity: 1,
                unit: 'L',
                groupName: 'Pantry',
                isChecked: true,
                position: 5,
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
              createdAt: yesterdayIso,
              updatedAt: yesterdayIso,
            ),
            [
              item(
                'Passport',
                groupName: 'Documents',
                categoryId: 'personal',
                position: 0,
                timestamp: yesterdayIso,
              ),
              item(
                'Phone charger',
                quantity: 2,
                unit: 'pcs',
                groupName: 'Tech',
                categoryId: 'personal',
                position: 1,
                timestamp: yesterdayIso,
              ),
              item(
                'T-shirts',
                quantity: 4,
                unit: 'pcs',
                groupName: 'Clothing',
                categoryId: 'personal',
                position: 2,
                timestamp: yesterdayIso,
              ),
              item(
                'Toothbrush',
                groupName: 'Toiletries',
                categoryId: 'health',
                isChecked: true,
                position: 3,
                timestamp: yesterdayIso,
              ),
            ],
          ),
        ];

        final existingChecklistsByTitle = <String, ChecklistModel>{
          for (final list in existingChecklists) list.title: list,
        };

        for (final spec in sampleChecklists) {
          final checklist = spec.$1;
          final items = spec.$2;
          final existing = existingChecklistsByTitle[checklist.title];

          final int listId;
          final Set<String> existingItemTitles;
          if (existing == null) {
            listId = await checklistsRepo.insertChecklist(checklist);
            existingItemTitles = const <String>{};
          } else {
            listId = existing.id!;
            existingItemTitles = existing.items
                .map((entry) => entry.title)
                .toSet();
          }

          for (final entry in items) {
            if (!existingItemTitles.contains(entry.title)) {
              await checklistsRepo.insertItem(
                entry.copyWith(checklistId: listId),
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
