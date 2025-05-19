import 'package:dedo/models/task_model.dart';
import 'package:dedo/repositories/task_repository.dart';
import 'package:dedo/services/notification_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final NotificationHelper notificationHelper;
  final TaskRepository taskRepo;

  TaskBloc(this.taskRepo, this.notificationHelper) : super(TaskInitial()) {
    on<LoadWeeklyStats>(_onLoadWeeklyStats);
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<ToggleTaskCompletion>(_onToggleTaskCompletion);

    notificationHelper.init().then((_) {
      add(LoadTasks());
    });
  }
  Future<void> _onLoadWeeklyStats(
    LoadWeeklyStats event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());

    try {
      final allTasks = await taskRepo.getAllTasks();

      final Map<String, int> completedPerDay = {
        'Mon': 0,
        'Tue': 0,
        'Wed': 0,
        'Thu': 0,
        'Fri': 0,
        'Sat': 0,
        'Sun': 0,
      };

      for (var task in allTasks) {
        if (task.isCompleted && task.date != null) {
          final weekday = DateTime.parse(task.date!).weekday;
          final dayLabel =
              ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][weekday - 1];
          completedPerDay[dayLabel] = completedPerDay[dayLabel]! + 1;
        }
      }

      // Convert to list in order: Mon -> Sun
      final weeklyStats =
          [
            'Mon',
            'Tue',
            'Wed',
            'Thu',
            'Fri',
            'Sat',
            'Sun',
          ].map((day) => completedPerDay[day]!.toDouble()).toList();

      emit(TaskStatsLoaded(weeklyStats));
    } catch (e) {
      emit(TaskError('Failed to load weekly stats: $e'));
    }
  }

  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await taskRepo.getAllTasks();
      final weeklyStats = await taskRepo.getWeeklyCompletionStats(); // Add this
      emit(TaskLoaded(tasks, weeklyStats: weeklyStats)); // Modify here
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final taskId = await taskRepo.insertTask(event.task);
      await notificationHelper.scheduleTaskNotifications(event.task);
      final tasks = await taskRepo.getAllTasks();
      final weeklyStats = await taskRepo.getWeeklyCompletionStats();
      emit(
        TaskSuccess(
          tasks: tasks,
          message: 'Task added successfully',
          taskId: taskId,
          weeklyStats: weeklyStats,
        ),
      );
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final taskId = await taskRepo.updateTask(event.task);
      await notificationHelper.updateTaskNotifications(event.task);
      final tasks = await taskRepo.getAllTasks();
      final weeklyStats = await taskRepo.getWeeklyCompletionStats();
      emit(
        TaskSuccess(
          tasks: tasks,
          message: 'Task updated successfully',
          taskId: taskId,
          weeklyStats: weeklyStats,
        ),
      );
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final task = await taskRepo.getTaskById(event.taskId);
      if (task != null) {
        await notificationHelper.handleTaskDeletion(task);
      }
      await taskRepo.deleteTask(event.taskId);
      final tasks = await taskRepo.getAllTasks();
      final weeklyStats = await taskRepo.getWeeklyCompletionStats();
      emit(
        TaskSuccess(
          tasks: tasks,
          message: 'Task deleted successfully',
          weeklyStats: weeklyStats,
        ),
      );
    } catch (e) {
      emit(TaskError(e.toString()));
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

      final updatedTask = await taskRepo.getTaskById(task.id!);

      await notificationHelper.handleTaskCompletionToggle(
        updatedTask!,
        newStatus,
      );

      final tasks = await taskRepo.getAllTasks();
      final weeklyStats = await taskRepo.getWeeklyCompletionStats();

      emit(
        TaskSuccess(
          tasks: tasks,
          message: 'Task marked as ${newStatus ? 'completed' : 'pending'}',
          taskId: event.taskId,
          weeklyStats: weeklyStats,
        ),
      );
    } catch (e) {
      emit(TaskError(e.toString()));
    }
  }
}
