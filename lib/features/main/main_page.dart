import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/app_update_service.dart';
import 'package:planora/core/services/launcher_bridge_service.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/shared/widgets/app_update_dialog.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/checklists/checklists.dart';
import 'package:planora/features/focus/focus_timer_service.dart';
import 'package:planora/features/focus/widgets/focus_timer_sheet.dart';
import 'package:planora/features/home/home.dart';
import 'package:planora/features/home/schedule_timeline_screen.dart';
import 'package:planora/features/hub/hub_screen.dart';
import 'package:planora/features/insights/insights.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/notes/notes.dart';
import 'package:planora/features/notes/secret_vault_screen.dart';
import 'package:planora/features/profile/profile.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/tasks_screen.dart';
import 'package:planora/features/task/widgets/quick_add_sheet.dart';
import 'package:planora/features/task/widgets/task_detail_sheet.dart';
import 'package:planora/features/main/widgets/bottom_navbar.dart';
import 'package:planora/shared/widgets/floating_button.dart';
import 'package:planora/shared/widgets/task_tile.dart';

/// Main page that serves as the entry point of the app.
/// Contains a bottom navigation bar to switch between Home, Tasks, Insights,
/// and Settings screens, and owns navigation to Notes and Calendar.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  /// Switches the active bottom navigation tab from any descendant context.
  static void switchTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_MainPageState>();
    state?.setTab(index);
  }

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver {
  // Current index of the selected tab in bottom navigation
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DTaskTile.defaultOnTap = showTaskDetailSheet;
    NotificationService.onForegroundTaskMutated = _refreshIfNeeded;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkForAppUpdateSilently();
      LauncherBridgeService.init(onAction: _handleLauncherAction);
      if (UserService.remindersEnabled) {
        context.read<TaskBloc>().add(ResyncTaskNotifications());
      }
    });
  }

  void _handleLauncherAction(String action) {
    if (!mounted) return;
    switch (action) {
      case 'new_task':
        showQuickAddTaskSheet(context);
      case 'focus_timer':
        showFocusTimerSheet(context);
      case 'new_note':
        _openNotes();
      case 'quick_lists':
        _openChecklists();
    }
  }

  Future<void> _checkForAppUpdateSilently() async {
    try {
      final info = await AppUpdateService().checkForUpdate();
      if (!mounted || !info.hasUpdate) return;
      await AppUpdateDialog.show(context, info);
    } catch (_) {
      // Silent startup check: ignore offline/network errors.
    }
  }

  @override
  void dispose() {
    NotificationService.onForegroundTaskMutated = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshIfNeeded();
    }
  }

  void _refreshIfNeeded() {
    final box = GetStorage();
    if (box.read('needsTaskRefresh') == true) {
      box.write('needsTaskRefresh', false);
      if (mounted) {
        context.read<TaskBloc>().add(RefreshAllData());
      }
    }
  }

  void setTab(int index) {
    if (mounted) {
      setState(() => currentIndex = index);
    }
  }

  List<CategoryModel> get _categories {
    final state = context.read<CategoryBloc>().state;
    if (state is CategoryLoaded) return state.categories;
    if (state is CategorySuccess) return state.categories;
    return const [];
  }

  void _openNotes() {
    DHelperFunctions.navigateToScreen(
      context,
      NotesScreen(categories: _categories),
    );
  }

  void _openCalendar() {
    DHelperFunctions.navigateToScreen(context, const ScheduleTimelineScreen());
  }

  void _openChecklists() {
    DHelperFunctions.navigateToScreen(
      context,
      ChecklistsScreen(categories: _categories),
    );
  }

  void _openVault() {
    DHelperFunctions.navigateToScreen(context, const SecretVaultScreen());
  }

  void _openCategories() {
    DHelperFunctions.navigateToScreen(context, const CategoryScreen());
  }

  void _openFocusTimer() {
    showFocusTimerSheet(context);
  }

  void _openSettings() {
    DHelperFunctions.navigateToScreen(
      context,
      ProfileScreen(
        onRefreshNotes: _refreshNotes,
        onClearNotes: _clearNotes,
        onRefreshChecklists: _refreshChecklists,
        onClearChecklists: _clearChecklists,
      ),
    );
  }

  void _refreshNotes() {
    context.read<NotesBloc>().add(const LoadNotes());
  }

  void _clearNotes() {
    context.read<NotesBloc>().add(const ClearNotes());
  }

  void _refreshChecklists() {
    context.read<ChecklistsBloc>().add(const LoadChecklists());
  }

  void _clearChecklists() {
    context.read<ChecklistsBloc>().add(const ClearChecklists());
  }

  // Screens corresponding to the bottom navbar tabs
  Widget _screenFor(int index) {
    switch (index) {
      case 1:
        return const TasksScreen();
      case 2:
        return const InsightsScreen();
      case 3:
        return HubScreen(
          onOpenCalendar: _openCalendar,
          onOpenNotes: _openNotes,
          onOpenVault: _openVault,
          onOpenChecklists: _openChecklists,
          onOpenCategories: _openCategories,
          onOpenFocusTimer: _openFocusTimer,
          onOpenSettings: _openSettings,
        );
      case 0:
      default:
        return HomeScreen(
          onOpenNotes: _openNotes,
          onOpenChecklists: _openChecklists,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      // Floating Action Button to add a new task (center docked and hidden on keyboard open)
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: keyboardVisible
          ? null
          : DFloatingActionButton(
              onPressed: () => showQuickAddTaskSheet(context),
            ),

      // Custom Bottom Navigation Bar widget
      bottomNavigationBar: DBottomNavbar(
        currentIndex: currentIndex,
        onIndexChange: (index) => setState(() => currentIndex = index),
      ),

      // Display active tab screen + live Focus Mini-Bar at bottom (cleared above center FAB)
      body: BlocListener<TaskBloc, TaskState>(
        listenWhen: (_, current) =>
            current is TaskDataLoaded || current is TaskSuccess,
        listener: (_, state) {
          final tasks = state is TaskDataLoaded
              ? state.tasks
              : (state as TaskSuccess).tasks;
          LauncherBridgeService.updateTodayWidget(tasks);
        },
        child: Column(
          children: [
            Expanded(child: _screenFor(currentIndex)),
            ListenableBuilder(
              listenable: FocusTimerService.instance,
              builder: (context, _) {
                final timer = FocusTimerService.instance;
                if (!timer.hasActiveSession) return const SizedBox.shrink();
                final isDark = DHelperFunctions.isDarkMode(context);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DSizes.defaultSpace,
                    DSizes.xs,
                    DSizes.defaultSpace,
                    28,
                  ),
                  child: Material(
                    color: isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusLg,
                      ),
                      onTap: () => showFocusTimerSheet(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DSizes.md,
                          vertical: DSizes.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            DSizes.borderRadiusLg,
                          ),
                          border: Border.all(
                            color: DColors.primary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: DColors.primary,
                            ),
                            const SizedBox(width: DSizes.xs),
                            Text(
                              timer.formattedTime,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                            ),
                            const SizedBox(width: DSizes.sm),
                            Expanded(
                              child: Text(
                                timer.linkedTaskTitle ?? timer.preset.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: timer.isRunning ? 'Pause' : 'Resume',
                              icon: Icon(
                                timer.isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: DColors.primary,
                              ),
                              onPressed: timer.toggleStartPause,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
