import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/category_repository.dart';
import 'package:planora/data/repositories/checklists_repository.dart';
import 'package:planora/data/repositories/notes_repository.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:planora/data/seed/sample_data_seeder.dart';
import 'package:planora/core/services/notification_helper.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'task_event.dart';
part 'task_state.dart';

/// BLoC responsible for managing all task-related operations.
/// It handles loading, adding, updating, deleting tasks,
/// as well as computing weekly stats and tracking task streaks.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepo;
  final TaskNotificationHelper notificationHelper;

  // Internal state to keep current data for building composite states
  List<TaskModel> _currentTasks = [];
  List<double> _currentWeeklyStats = List.filled(
    7,
    0,
  ); // Stats for each weekday
  int _currentStreak = 0;

  TaskBloc(this.taskRepo, this.notificationHelper) : super(TaskInitial()) {
    // Registering event handlers
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);
    on<LoadWeeklyStats>(_onLoadWeeklyStats);
    on<LoadStreak>(_onLoadStreak);
    on<RefreshAllData>(_onRefreshAllData);
    on<AddSubtask>(_onAddSubtask);
    on<ToggleSubtaskCompletion>(_onToggleSubtaskCompletion);
    on<DeleteSubtask>(_onDeleteSubtask);
    on<UpdateSubtaskTitle>(_onUpdateSubtaskTitle);
    on<ReorderSubtasks>(_onReorderSubtasks);
    on<ClearTasks>(_onClearTasks);
    on<SeedSampleData>(_onSeedSampleData);
    on<ResyncTaskNotifications>(_onResyncTaskNotifications);
    on<BulkRescheduleTasks>(_onBulkRescheduleTasks);

    // Load initial data on BLoC creation
    add(RefreshAllData());
  }

  /// Loads all tasks and emits them as a composite state.
  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await taskRepo.getAllTasks();
      _currentTasks = tasks;
      emit(_buildCompositeState());
    } catch (e) {
      emit(TaskError('Failed to load tasks: $e'));
    }
  }

  /// Adds a new task, schedules notification, and refreshes all data.
  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final taskId = await taskRepo.insertTask(event.task);
      final taskWithId = event.task.copyWith(id: taskId);
      await notificationHelper.scheduleTaskNotifications(taskWithId);
      await _refreshAllData();
      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: 'Task added successfully',
          taskId: taskId,
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to add task: $e'));
    }
  }

  /// Updates an existing task, reschedules its notification, and refreshes data.
  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      await notificationHelper.cancelTaskNotifications(event.task);
      final taskId = await taskRepo.updateTask(event.task);
      if (event.task.id != null) {
        await taskRepo.replaceSubtasksForTask(
          event.task.id!,
          event.task.subtasks,
        );
      }
      await notificationHelper.scheduleTaskNotifications(event.task);
      await _refreshAllData();
      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: 'Task updated successfully',
          taskId: taskId,
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to update task: $e'));
    }
  }

  /// Bulk-reschedules multiple tasks to [event.newDate] and resyncs notifications.
  Future<void> _onBulkRescheduleTasks(
    BulkRescheduleTasks event,
    Emitter<TaskState> emit,
  ) async {
    if (event.taskIds.isEmpty) return;
    emit(TaskLoading());
    try {
      final idSet = event.taskIds.toSet();
      for (final task in _currentTasks) {
        if (task.id != null && idSet.contains(task.id)) {
          await notificationHelper.cancelTaskNotifications(task);
        }
      }
      await taskRepo.rescheduleTasks(event.taskIds, event.newDate);
      await _refreshAllData();
      for (final task in _currentTasks) {
        if (task.id != null && idSet.contains(task.id)) {
          await notificationHelper.scheduleTaskNotifications(task);
        }
      }
      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message:
              '${event.taskIds.length} ${event.taskIds.length == 1 ? 'task' : 'tasks'} rescheduled',
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to reschedule tasks: $e'));
    }
  }

  /// Deletes a task, cancels its notification if present, and refreshes all data.
  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final task = await taskRepo.getTaskById(event.taskId);
      if (task != null) {
        await notificationHelper.cancelTaskNotifications(task);
      }
      await taskRepo.deleteTask(event.taskId);
      await _refreshAllData();
      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: 'Task deleted successfully',
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }

  /// Toggles the completion status of a task smoothly without emitting TaskLoading.
  Future<void> _onToggleTaskCompletion(
    ToggleTaskCompletion event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      TaskModel? task;
      if (taskIndex != -1) {
        task = _currentTasks[taskIndex];
      } else {
        task = await taskRepo.getTaskById(event.taskId);
      }

      if (task == null) {
        emit(TaskError('Task not found'));
        return;
      }

      final newStatus = !task.isCompleted;
      final completedTimestamp = newStatus
          ? DateTime.now().toIso8601String()
          : null;
      // Rule 2 & 3: Completing parent completes non-empty subtasks; reopening leaves subtasks intact.
      final nextSubtasks = newStatus
          ? task.subtasks
                .map(
                  (s) => s.title.trim().isNotEmpty
                      ? s.copyWith(isCompleted: true)
                      : s,
                )
                .toList()
          : task.subtasks;
      final updatedTask = task.copyWith(
        isCompleted: newStatus,
        completedAt: completedTimestamp,
        subtasks: nextSubtasks,
      );

      // Optimistic update so UI reflects immediately without mutating state-held list
      if (taskIndex != -1) {
        final nextTasks = List<TaskModel>.from(_currentTasks);
        nextTasks[taskIndex] = updatedTask;
        _currentTasks = nextTasks;
      }
      emit(_buildCompositeState());

      // Persist to database
      await taskRepo.toggleTaskCompletion(
        event.taskId,
        newStatus,
        date: event.date,
      );

      if (updatedTask.isRecurring) {
        await notificationHelper.cancelTaskNotifications(updatedTask);
        await notificationHelper.scheduleTaskNotifications(updatedTask);
      } else {
        if (newStatus) {
          await notificationHelper.cancelTaskNotifications(updatedTask);
        } else {
          await notificationHelper.scheduleTaskNotifications(updatedTask);
        }
      }

      // Refresh streak & stats in background
      final streak = await taskRepo.getCurrentStreak();
      final stats = await taskRepo.getCurrentWeekCompletionStats();
      _currentStreak = streak;
      _currentWeeklyStats = stats;
      emit(_buildCompositeState());
    } catch (_) {
      emit(
        const TaskError('Could not update task completion. Please try again.'),
      );
    }
  }

  /// Loads task completion statistics for the current week.
  Future<void> _onLoadWeeklyStats(
    LoadWeeklyStats event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final weeklyStats = await taskRepo.getCurrentWeekCompletionStats();
      _currentWeeklyStats = weeklyStats;
      emit(_buildCompositeState());
    } catch (_) {
      emit(const TaskError('Could not load weekly stats. Please try again.'));
    }
  }

  /// Loads the current completion streak.
  Future<void> _onLoadStreak(LoadStreak event, Emitter<TaskState> emit) async {
    try {
      final streak = await taskRepo.getCurrentStreak();
      _currentStreak = streak;
      emit(_buildCompositeState());
    } catch (_) {
      emit(const TaskError('Could not load streak. Please try again.'));
    }
  }

  /// Refreshes all task-related data (tasks, stats, streak) and emits as a combined state.
  Future<void> _onRefreshAllData(
    RefreshAllData event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      await _refreshAllData();
      emit(_buildCompositeState());
    } catch (_) {
      emit(const TaskError('Could not refresh tasks. Please try again.'));
    }
  }

  /// Helper method to load all data sources concurrently with typed futures.
  Future<void> _refreshAllData() async {
    final tasksFuture = taskRepo.getAllTasks();
    final statsFuture = taskRepo.getCurrentWeekCompletionStats();
    final streakFuture = taskRepo.getCurrentStreak();

    _currentTasks = await tasksFuture;
    _currentWeeklyStats = await statsFuture;
    _currentStreak = await streakFuture;
  }

  /// Adds a subtask to an existing parent task and refreshes state.
  Future<void> _onAddSubtask(AddSubtask event, Emitter<TaskState> emit) async {
    try {
      final trimmed = event.title.trim();
      if (trimmed.isEmpty) return;

      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      final currentSubtasks = taskIndex != -1
          ? _currentTasks[taskIndex].subtasks
          : const <SubtaskModel>[];
      final newSubtask = SubtaskModel(
        taskId: event.taskId,
        title: trimmed,
        isCompleted: false,
        sortOrder: currentSubtasks.length,
      );
      final insertedId = await taskRepo.insertSubtask(newSubtask);
      final savedSubtask = newSubtask.copyWith(id: insertedId);

      if (taskIndex != -1) {
        final nextTasks = List<TaskModel>.from(_currentTasks);
        final parent = nextTasks[taskIndex];
        nextTasks[taskIndex] = parent.copyWith(
          subtasks: [...parent.subtasks, savedSubtask],
        );
        _currentTasks = nextTasks;
        emit(_buildCompositeState());
      } else {
        await _refreshAllData();
        emit(_buildCompositeState());
      }
    } catch (_) {
      emit(const TaskError('Could not add subtask. Please try again.'));
    }
  }

  /// Returns `true` when at least one non-empty subtask exists and all
  /// non-empty subtasks are completed.
  static bool shouldAutoCompleteParent(List<SubtaskModel> subtasks) {
    final nonEmpty = subtasks.where((s) => s.title.trim().isNotEmpty).toList();
    return nonEmpty.isNotEmpty && nonEmpty.every((s) => s.isCompleted);
  }

  /// Toggles a subtask's completion status and auto-completes the parent task
  /// when all non-empty subtasks are completed.
  Future<void> _onToggleSubtaskCompletion(
    ToggleSubtaskCompletion event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final newStatus = !event.isCompleted;
      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      var isRecurring = false;
      var autoCompletedParent = false;
      TaskModel? completedParent;

      if (taskIndex != -1) {
        final nextTasks = List<TaskModel>.from(_currentTasks);
        final parent = nextTasks[taskIndex];
        isRecurring = parent.isRecurring;
        final nextSubtasks = parent.subtasks
            .map(
              (s) => s.id == event.subtaskId
                  ? s.copyWith(isCompleted: newStatus)
                  : s,
            )
            .toList();
        autoCompletedParent =
            !parent.isCompleted && shouldAutoCompleteParent(nextSubtasks);
        final updatedParent = autoCompletedParent
            ? parent.copyWith(
                subtasks: nextSubtasks,
                isCompleted: true,
                completedAt: DateTime.now().toIso8601String(),
              )
            : parent.copyWith(subtasks: nextSubtasks);
        if (autoCompletedParent) {
          completedParent = updatedParent;
        }
        nextTasks[taskIndex] = updatedParent;
        _currentTasks = nextTasks;
        emit(_buildCompositeState());
      } else {
        final parent = await taskRepo.getTaskById(
          event.taskId,
          forDate: event.date,
        );
        isRecurring = parent?.isRecurring ?? false;
      }

      await taskRepo.toggleSubtaskCompletion(
        event.subtaskId,
        newStatus,
        date: event.date,
        isRecurring: isRecurring,
      );

      if (autoCompletedParent) {
        await taskRepo.toggleTaskCompletion(
          event.taskId,
          true,
          date: event.date,
        );
        if (completedParent != null) {
          if (completedParent.isRecurring) {
            await notificationHelper.cancelTaskNotifications(completedParent);
            await notificationHelper.scheduleTaskNotifications(completedParent);
          } else {
            await notificationHelper.cancelTaskNotifications(completedParent);
          }
        }
      } else if (taskIndex == -1) {
        final transitioned = await taskRepo.syncParentCompletionFromSubtasks(
          event.taskId,
          date: event.date,
        );
        if (transitioned) {
          await _refreshAllData();
          emit(_buildCompositeState());
        }
      }
    } catch (_) {
      emit(const TaskError('Could not update subtask. Please try again.'));
    }
  }

  /// Deletes a subtask from a parent task and re-evaluates parent completion.
  Future<void> _onDeleteSubtask(
    DeleteSubtask event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      var autoCompletedParent = false;
      TaskModel? completedParent;

      if (taskIndex != -1) {
        final nextTasks = List<TaskModel>.from(_currentTasks);
        final parent = nextTasks[taskIndex];
        final nextSubtasks = parent.subtasks
            .where((s) => s.id != event.subtaskId)
            .toList();
        autoCompletedParent =
            !parent.isCompleted && shouldAutoCompleteParent(nextSubtasks);
        final updatedParent = autoCompletedParent
            ? parent.copyWith(
                subtasks: nextSubtasks,
                isCompleted: true,
                completedAt: DateTime.now().toIso8601String(),
              )
            : parent.copyWith(subtasks: nextSubtasks);
        if (autoCompletedParent) {
          completedParent = updatedParent;
        }
        nextTasks[taskIndex] = updatedParent;
        _currentTasks = nextTasks;
        emit(_buildCompositeState());
      }

      await taskRepo.deleteSubtask(event.subtaskId);

      if (autoCompletedParent) {
        await taskRepo.toggleTaskCompletion(event.taskId, true);
        if (completedParent != null) {
          if (completedParent.isRecurring) {
            await notificationHelper.cancelTaskNotifications(completedParent);
            await notificationHelper.scheduleTaskNotifications(completedParent);
          } else {
            await notificationHelper.cancelTaskNotifications(completedParent);
          }
        }
      }
    } catch (_) {
      emit(const TaskError('Could not delete subtask. Please try again.'));
    }
  }

  /// Renames a subtask and updates state immutably.
  Future<void> _onUpdateSubtaskTitle(
    UpdateSubtaskTitle event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final trimmed = event.title.trim();
      if (trimmed.isEmpty) return;

      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      if (taskIndex != -1) {
        final nextTasks = List<TaskModel>.from(_currentTasks);
        final parent = nextTasks[taskIndex];
        final nextSubtasks = parent.subtasks
            .map(
              (s) => s.id == event.subtaskId ? s.copyWith(title: trimmed) : s,
            )
            .toList();
        nextTasks[taskIndex] = parent.copyWith(subtasks: nextSubtasks);
        _currentTasks = nextTasks;
        emit(_buildCompositeState());
      }
      await taskRepo.updateSubtaskTitle(event.subtaskId, trimmed);
    } catch (_) {
      emit(const TaskError('Could not rename subtask. Please try again.'));
    }
  }

  /// Reorders subtasks within a parent task and persists sortOrder.
  Future<void> _onReorderSubtasks(
    ReorderSubtasks event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final taskIndex = _currentTasks.indexWhere((t) => t.id == event.taskId);
      if (taskIndex == -1) return;

      final nextTasks = List<TaskModel>.from(_currentTasks);
      final parent = nextTasks[taskIndex];
      final reordered = List<SubtaskModel>.from(parent.subtasks);

      final oldIdx = event.oldIndex;
      final newIdx = event.newIndex;
      if (oldIdx < 0 || oldIdx >= reordered.length) {
        return;
      }

      final item = reordered.removeAt(oldIdx);
      final clampedNewIdx = newIdx.clamp(0, reordered.length);
      reordered.insert(clampedNewIdx, item);

      final updatedSubtasks = [
        for (var i = 0; i < reordered.length; i++)
          reordered[i].copyWith(sortOrder: i),
      ];
      nextTasks[taskIndex] = parent.copyWith(subtasks: updatedSubtasks);
      _currentTasks = nextTasks;
      emit(_buildCompositeState());

      final orderedIds = updatedSubtasks
          .map((s) => s.id)
          .whereType<int>()
          .toList();
      if (orderedIds.isNotEmpty) {
        await taskRepo.reorderSubtasks(orderedIds);
      }
    } catch (_) {
      emit(const TaskError('Could not reorder subtasks. Please try again.'));
    }
  }

  /// Clears either completed tasks or all tasks and cancels stale notifications.
  Future<void> _onClearTasks(ClearTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      if (event.completedOnly) {
        final completedTasks = _currentTasks
            .where((t) => t.isCompleted)
            .toList();
        for (final t in completedTasks) {
          await notificationHelper.cancelTaskNotifications(t);
        }
        await taskRepo.clearCompletedTasks();
      } else {
        await NotificationService().cancelAllNotifications();
        await taskRepo.clearAllTasks();
      }
      await _refreshAllData();
      emit(
        TaskSuccess(
          tasks: List<TaskModel>.unmodifiable(_currentTasks),
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: event.completedOnly
              ? 'Completed tasks cleared'
              : 'All tasks cleared',
        ),
      );
    } catch (_) {
      emit(const TaskError('Could not clear tasks. Please try again.'));
    }
  }

  /// Seeds sample tasks & categories and refreshes all state.
  Future<void> _onSeedSampleData(
    SeedSampleData event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      if (event.clearExisting) {
        await NotificationService().cancelAllNotifications(
          keepBackupReminder: true,
        );
      }
      await SampleDataSeeder.seed(
        categoryRepo: CategoryRepository(taskRepo.dbHelper),
        taskRepo: taskRepo,
        notesRepo: NotesRepository(taskRepo.dbHelper),
        checklistsRepo: ChecklistsRepository(taskRepo.dbHelper),
        force: event.force,
        clearExisting: event.clearExisting,
      );
      await _refreshAllData();
      await _resyncPendingTaskNotifications();
      emit(
        TaskSuccess(
          tasks: List<TaskModel>.unmodifiable(_currentTasks),
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: 'Sample data loaded',
        ),
      );
    } catch (_) {
      emit(const TaskError('Could not load sample data. Please try again.'));
    }
  }

  /// Cancels all scheduled notifications and reschedules pending tasks (e.g. after restore).
  Future<void> _onResyncTaskNotifications(
    ResyncTaskNotifications event,
    Emitter<TaskState> emit,
  ) async {
    await _resyncPendingTaskNotifications();
  }

  Future<void> _resyncPendingTaskNotifications() async {
    try {
      await NotificationService().cancelAllNotifications();
      final tasks = await taskRepo.getAllTasks();
      for (final task in tasks) {
        if (!task.isCompleted || task.isRecurring) {
          await notificationHelper.scheduleTaskNotifications(task);
        }
      }
    } catch (_) {
      // Non-fatal; tasks are already stored.
    }
  }

  /// Combines the current tasks, weekly stats, and streak into a single unified state.
  TaskState _buildCompositeState() {
    return TaskDataLoaded(
      tasks: List<TaskModel>.unmodifiable(_currentTasks),
      weeklyStats: _currentWeeklyStats,
      streakDays: _currentStreak,
    );
  }
}
