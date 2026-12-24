part of 'task_bloc.dart';

/// Base class for all task-related events in the BLoC.
/// Extends [Equatable] to enable value-based equality,
/// which helps in event comparison and prevents unnecessary rebuilds.
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  /// Default props is empty, subclasses override to specify relevant fields.
  @override
  List<Object> get props => [];
}

/// Event to trigger loading of all tasks.
/// Typically dispatched when the app needs to fetch tasks from a repository or database.
class LoadTasks extends TaskEvent {}

/// Event to add a new task.
/// Carries the [TaskModel] to be added.
/// Using immutable data ensures safe state transitions.
class AddTask extends TaskEvent {
  final TaskModel task;

  const AddTask(this.task);

  @override
  List<Object> get props => [task];
}

/// Event to update an existing task.
/// Contains the updated [TaskModel].
/// Allows the BLoC to handle modifications efficiently.
class UpdateTask extends TaskEvent {
  final TaskModel task;

  const UpdateTask(this.task);

  @override
  List<Object> get props => [task];
}

/// Event to delete a task by its unique identifier.
/// Using taskId rather than the whole model minimizes data passed and simplifies handling.
class DeleteTask extends TaskEvent {
  final int taskId;

  const DeleteTask({required this.taskId});

  @override
  List<Object> get props => [taskId];
}

/// Event to toggle the completion status of a task.
/// Carries both taskId and new completion status.
/// Useful for quick UI updates and syncing state.
class ToggleTaskCompletion extends TaskEvent {
  final int taskId;
  final bool isCompleted;
  final String? date;

  const ToggleTaskCompletion(this.taskId, this.isCompleted, {this.date});

  @override
  List<Object> get props => [taskId, isCompleted, ?date];
}

/// Event to load statistics for the current week.
/// Enables the BLoC to fetch and process weekly task-related data.
class LoadWeeklyStats extends TaskEvent {}

/// Event to load the user's current streak.
/// Typically used to show progress or motivate the user.
class LoadStreak extends TaskEvent {}

/// Event to refresh all task-related data.
/// Useful for forcing a full data reload, such as after sync or app restart.
class RefreshAllData extends TaskEvent {}

/// Event to bulk-reschedule multiple one-off tasks to a new [newDate] (`dd/MM/yyyy`).
class BulkRescheduleTasks extends TaskEvent {
  final List<int> taskIds;
  final String newDate;

  const BulkRescheduleTasks({required this.taskIds, required this.newDate});

  @override
  List<Object> get props => [taskIds, newDate];
}

/// Event to add a subtask to an existing parent task.
class AddSubtask extends TaskEvent {
  final int taskId;
  final String title;

  const AddSubtask({required this.taskId, required this.title});

  @override
  List<Object> get props => [taskId, title];
}

/// Event to toggle completion status of a subtask.
class ToggleSubtaskCompletion extends TaskEvent {
  final int taskId;
  final int subtaskId;
  final bool isCompleted;
  final String? date;

  const ToggleSubtaskCompletion({
    required this.taskId,
    required this.subtaskId,
    required this.isCompleted,
    this.date,
  });

  @override
  List<Object> get props => [taskId, subtaskId, isCompleted, ?date];
}

/// Event to delete a subtask from a parent task.
class DeleteSubtask extends TaskEvent {
  final int taskId;
  final int subtaskId;

  const DeleteSubtask({required this.taskId, required this.subtaskId});

  @override
  List<Object> get props => [taskId, subtaskId];
}

/// Event to rename/update the title of a subtask.
class UpdateSubtaskTitle extends TaskEvent {
  final int taskId;
  final int subtaskId;
  final String title;

  const UpdateSubtaskTitle({
    required this.taskId,
    required this.subtaskId,
    required this.title,
  });

  @override
  List<Object> get props => [taskId, subtaskId, title];
}

/// Event to reorder subtasks within a parent task.
class ReorderSubtasks extends TaskEvent {
  final int taskId;
  final int oldIndex;
  final int newIndex;

  const ReorderSubtasks({
    required this.taskId,
    required this.oldIndex,
    required this.newIndex,
  });

  @override
  List<Object> get props => [taskId, oldIndex, newIndex];
}

/// Event to clear either completed tasks or all tasks.
class ClearTasks extends TaskEvent {
  final bool completedOnly;

  const ClearTasks({required this.completedOnly});

  @override
  List<Object> get props => [completedOnly];
}

/// Event to seed sample data via [SampleDataSeeder].
class SeedSampleData extends TaskEvent {
  final bool force;
  final bool clearExisting;

  const SeedSampleData({this.force = false, this.clearExisting = false});

  @override
  List<Object> get props => [force, clearExisting];
}

/// Event to cancel all scheduled notifications and reschedule pending tasks.
class ResyncTaskNotifications extends TaskEvent {}
