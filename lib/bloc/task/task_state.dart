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

  const TaskLoaded({required this.tasks});

  @override
  List<Object> get props => [tasks];
}

class TaskSuccess extends TaskState {
  final List<TaskModel> tasks;
  final List<double> weeklyStats;
  final int streakDays;
  final String message;
  final int? taskId;

  const TaskSuccess({
    required this.tasks,
    required this.weeklyStats,
    required this.streakDays,
    required this.message,
    this.taskId,
  });

  @override
  List<Object> get props => [
    tasks,
    weeklyStats,
    streakDays,
    message,
    taskId ?? 0,
  ];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object> get props => [message];
}

class TaskDataLoaded extends TaskState {
  final List<TaskModel> tasks;
  final List<double> weeklyStats;
  final int streakDays;

  const TaskDataLoaded({
    required this.tasks,
    required this.weeklyStats,
    required this.streakDays,
  });

  @override
  List<Object> get props => [tasks, weeklyStats, streakDays];
}

class WeeklyStatsLoaded extends TaskState {
  final List<double> weeklyStats;

  const WeeklyStatsLoaded(this.weeklyStats);

  @override
  List<Object> get props => [weeklyStats];
}

class StreakLoaded extends TaskState {
  final int streakDays;

  const StreakLoaded(this.streakDays);

  @override
  List<Object> get props => [streakDays];
}
