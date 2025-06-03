import 'package:dedo/models/task_model.dart';
import 'package:dedo/repositories/task_repository.dart';
import 'package:dedo/services/notification_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepo;
  final TaskNotificationHelper notificationHelper;

  // Store current data for composite states
  List<TaskModel> _currentTasks = [];
  List<double> _currentWeeklyStats = List.filled(7, 0);
  int _currentStreak = 0;

  TaskBloc(this.taskRepo, this.notificationHelper) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);
    on<LoadWeeklyStats>(_onLoadWeeklyStats);
    on<LoadStreak>(_onLoadStreak);
    on<RefreshAllData>(_onRefreshAllData);

    // Load initial data
    add(RefreshAllData());
  }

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

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());

    try {
      final taskId = await taskRepo.insertTask(event.task);
      final taskWithId = event.task.copyWith(id: taskId);
      await notificationHelper.scheduleTaskNotifications(taskWithId);

      // Refresh all data after adding task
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

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());

    try {
      await notificationHelper.cancelTaskNotifications(event.task);

      final taskId = await taskRepo.updateTask(event.task);
      await notificationHelper.scheduleTaskNotifications(event.task);

      // Refresh all data after updating task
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

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());

    try {
      final task = await taskRepo.getTaskById(event.taskId);

      if (task != null) await notificationHelper.cancelTaskNotifications(task);

      await taskRepo.deleteTask(event.taskId, event.deleteAllRepeatTasks);

      // Refresh all data after deleting task
      await _refreshAllData();

      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message:
              'Task${event.deleteAllRepeatTasks ? 's' : ''} deleted successfully',
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }

  Future<void> _onToggleTaskCompletion(
    ToggleTaskCompletion event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      final task = await taskRepo.getTaskById(event.taskId);

      if (task == null) {
        emit(TaskError('Task not found'));
        return;
      }

      final newStatus = !task.isCompleted;
      await taskRepo.toggleTaskCompletion(event.taskId, newStatus);

      final updatedTask = await taskRepo.getTaskById(event.taskId);

      if (updatedTask != null) {
        if (newStatus) {
          await notificationHelper.cancelTaskNotifications(updatedTask);
        } else {
          await notificationHelper.scheduleTaskNotifications(updatedTask);
        }
      }

      // Refresh all data after toggling completion
      await _refreshAllData();

      emit(
        TaskSuccess(
          tasks: _currentTasks,
          weeklyStats: _currentWeeklyStats,
          streakDays: _currentStreak,
          message: 'Task marked as ${newStatus ? 'completed' : 'pending'}',
          taskId: event.taskId,
        ),
      );
    } catch (e) {
      emit(TaskError('Failed to toggle completion: $e'));
    }
  }

  Future<void> _onLoadWeeklyStats(
    LoadWeeklyStats event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final weeklyStats = await taskRepo.getCurrentWeekCompletionStats();
      _currentWeeklyStats = weeklyStats;
      emit(_buildCompositeState());
    } catch (e) {
      emit(TaskError('Failed to load weekly stats: $e'));
    }
  }

  Future<void> _onLoadStreak(LoadStreak event, Emitter<TaskState> emit) async {
    try {
      final streak = await taskRepo.getCurrentStreak();
      _currentStreak = streak;
      emit(_buildCompositeState());
    } catch (e) {
      emit(TaskError('Failed to load streak: $e'));
    }
  }

  Future<void> _onRefreshAllData(
    RefreshAllData event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());

    try {
      await _refreshAllData();
      emit(_buildCompositeState());
    } catch (e) {
      emit(TaskError('Failed to refresh data: $e'));
    }
  }

  Future<void> _refreshAllData() async {
    // Load all data concurrently for better performance
    final futures = await Future.wait([
      taskRepo.getAllTasks(),
      taskRepo.getCurrentWeekCompletionStats(),
      taskRepo.getCurrentStreak(),
    ]);

    _currentTasks = futures[0] as List<TaskModel>;
    _currentWeeklyStats = futures[1] as List<double>;
    _currentStreak = futures[2] as int;
  }

  TaskState _buildCompositeState() {
    return TaskDataLoaded(
      tasks: _currentTasks,
      weeklyStats: _currentWeeklyStats,
      streakDays: _currentStreak,
    );
  }
}
