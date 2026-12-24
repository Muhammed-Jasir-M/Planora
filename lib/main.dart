import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';

import 'package:planora/app.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/repositories/category_repository.dart';
import 'package:planora/data/repositories/checklists_repository.dart';
import 'package:planora/data/repositories/notes_repository.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:planora/data/seed/sample_data_seeder.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/onboarding/onboarding_screen.dart';
import 'package:planora/features/username/username.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/notification_helper.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/permission_handler.dart';
import 'package:planora/core/services/user_services.dart';

void main() async {
  // Ensure Flutter bindings are initialized before using any plugins or async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize persistent storage for simple key-value data
  await GetStorage.init();

  // Check onboarding state and username to decide the initial screen
  final hasUsername = UserService.hasUsername;
  final onboardingCompleted = UserService.onboardingCompleted;

  final Widget? initialScreen = hasUsername
      ? null
      : (!onboardingCompleted
            ? const OnboardingScreen()
            : const UsernameScreen());

  // Initialize database helper singleton instance
  final dbHelper = DBHelper.instance;

  // Create repository instances that interact with database
  final categoryRepo = CategoryRepository(dbHelper);
  final taskRepo = TaskRepository(dbHelper);
  final notesRepo = NotesRepository(dbHelper);
  final checklistsRepo = ChecklistsRepository(dbHelper);

  // Auto-seed sample data only when the database is completely empty;
  // otherwise ensure default categories exist if categories table is empty.
  await SampleDataSeeder.seedIfDatabaseEmpty(
    categoryRepo: categoryRepo,
    taskRepo: taskRepo,
    notesRepo: notesRepo,
    checklistsRepo: checklistsRepo,
  );
  await SampleDataSeeder.seedDefaultCategoriesIfEmpty(categoryRepo);

  // Initialize notification service safely so startup never aborts on plugin/tz errors
  final notificationService = NotificationService();
  try {
    await notificationService.init();
    await AppPermissions.requestNotificationPermissions();
    await notificationService.scheduleBackupReminder();
  } catch (e) {
    debugPrint('Notification initialization failed: $e');
  }

  // Pre-warm biometric capability cache without blocking startup
  LockService().canUseBiometrics().ignore();

  // Create helper to manage task notifications using the notification service
  final taskNotificationHelper = TaskNotificationHelper(notificationService);

  // Run the Flutter app with multiple Bloc providers for global state management
  runApp(
    MultiBlocProvider(
      providers: [
        // ThemeBloc to handle theme switching state
        BlocProvider(create: (context) => ThemeBloc()),

        // TaskBloc to manage task-related state and send notifications
        BlocProvider(
          create: (context) => TaskBloc(taskRepo, taskNotificationHelper),
        ),

        // CategoryBloc to manage category-related state
        BlocProvider(create: (context) => CategoryBloc(categoryRepo)),

        // NotesBloc to manage notes created from Home or Settings
        BlocProvider(create: (context) => NotesBloc(notesRepo)),

        // ChecklistsBloc to manage reusable quick lists
        BlocProvider(create: (context) => ChecklistsBloc(checklistsRepo)),
      ],

      // Root app with dynamic theme and initial screen
      child: MyApp(home: initialScreen),
    ),
  );
}
