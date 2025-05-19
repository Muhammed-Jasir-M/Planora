part of 'task_bloc.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final List<double> weeklyStats;

  const TaskLoaded(this.tasks, {this.weeklyStats = const []});

  @override
  List<Object> get props => [tasks, weeklyStats];
}

class TaskSuccess extends TaskState {
  final List<TaskModel> tasks;
  final String message;
  final int? taskId;
  final List<double> weeklyStats;

  const TaskSuccess({
    required this.tasks,
    required this.message,
    this.taskId,
    this.weeklyStats = const [],
  });

  @override
  List<Object> get props => [tasks, message, taskId ?? 0, weeklyStats];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object> get props => [message];
}

class TaskStatsLoaded extends TaskState {
  final List<double> weeklyStats;

  const TaskStatsLoaded(this.weeklyStats);

  @override
  List<Object> get props => [weeklyStats];
}
