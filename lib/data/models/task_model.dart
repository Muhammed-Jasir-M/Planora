import 'package:flutter/foundation.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/data/models/subtask_model.dart';

/// A data model representing a task item in the to-do application.
/// Includes title, note, time details, color coding, reminder settings,
/// completion status, and timestamps for tracking.
class TaskModel {
  int?
  id; // Optional database ID for the task (nullable for tasks not yet stored).
  final String title; // The main title of the task.
  final String note; // Additional notes or details about the task.
  final String date; // The scheduled date for the task (as a string).
  final String startTime; // Start time of the task.
  final String endTime; // End time of the task.
  final int color; // Color code to visually represent or categorize the task.
  final int remind; // Reminder time in minutes before task start.
  bool isCompleted; // Whether the task has been marked as completed.
  final String?
  categoryId; // Optional reference to a category ID (if the task is categorized).
  String? completedAt; // Timestamp when task was marked completed.
  String? updatedAt; // Timestamp of the last update.
  String? createdAt; // Timestamp when the task was created.
  final String
  recurrenceType; // 'none', 'daily', 'weekdays', 'weekends', 'custom'
  final String? recurrenceDays; // e.g. '1,3,5' for Mon, Wed, Fri
  final String? recurrenceEndDate; // Optional dd/MM/yyyy end date
  final int priority; // 0 = Low, 1 = Medium, 2 = High, 3 = Urgent
  final List<SubtaskModel> subtasks;

  /// Constructs a [TaskModel] with required and optional task properties.
  /// Defaults like empty strings and `isCompleted = false` are used to simplify task creation.
  TaskModel({
    this.id,
    required this.title,
    required this.note,
    this.date = '',
    this.startTime = '',
    this.endTime = '',
    required this.color,
    this.remind = 0,
    this.isCompleted = false,
    this.categoryId,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
    this.recurrenceType = 'none',
    this.recurrenceDays,
    this.recurrenceEndDate,
    this.priority = 1,
    this.subtasks = const [],
  });

  /// Strongly-typed priority level for this task.
  TaskPriority get priorityLevel => TaskPriority.fromValue(priority);

  /// Whether this task repeats on a schedule or habit routine.
  bool get isRecurring => recurrenceType != 'none';

  /// Whether this task has any nested checklist subtasks.
  bool get hasSubtasks => subtasks.isNotEmpty;

  /// Number of completed subtasks in this task.
  int get completedSubtasksCount => subtasks.where((s) => s.isCompleted).length;

  /// Completion ratio of subtasks in `0.0..1.0`.
  double get subtaskProgress =>
      subtasks.isEmpty ? 0.0 : completedSubtasksCount / subtasks.length;

  /// Checks whether this task should appear on a given calendar [targetDate].
  bool matchesDate(DateTime targetDate) {
    if (!isRecurring) {
      if (date.isEmpty) return false;
      try {
        final parts = date.split('/');
        if (parts.length == 3) {
          final d = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          return d.year == targetDate.year &&
              d.month == targetDate.month &&
              d.day == targetDate.day;
        }
      } catch (_) {
        return false;
      }
      return false;
    }

    // For recurring tasks, ensure targetDate is not before the initial start date
    if (date.isNotEmpty) {
      try {
        final parts = date.split('/');
        if (parts.length == 3) {
          final startDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          final dayStart = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
          );
          final taskDayStart = DateTime(
            startDate.year,
            startDate.month,
            startDate.day,
          );
          if (dayStart.isBefore(taskDayStart)) {
            return false;
          }
        }
      } catch (_) {}
    }

    // Ensure targetDate is not after the optional recurrence end date
    if (recurrenceEndDate != null && recurrenceEndDate!.isNotEmpty) {
      try {
        final parts = recurrenceEndDate!.split('/');
        if (parts.length == 3) {
          final endDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          final dayStart = DateTime(
            targetDate.year,
            targetDate.month,
            targetDate.day,
          );
          final endDayStart = DateTime(
            endDate.year,
            endDate.month,
            endDate.day,
          );
          if (dayStart.isAfter(endDayStart)) {
            return false;
          }
        }
      } catch (_) {}
    }

    final weekday = targetDate.weekday; // 1 = Monday, 7 = Sunday
    switch (recurrenceType) {
      case 'daily':
        return true;
      case 'weekdays':
        return weekday >= DateTime.monday && weekday <= DateTime.friday;
      case 'weekends':
        return weekday == DateTime.saturday || weekday == DateTime.sunday;
      case 'custom':
        if (recurrenceDays == null || recurrenceDays!.isEmpty) return false;
        final days =
            recurrenceDays!
                .split(',')
                .map((s) => int.tryParse(s.trim()))
                .whereType<int>()
                .toSet();
        return days.contains(weekday);
      default:
        return false;
    }
  }

  /// Returns a clean human-readable recurrence label (e.g. 'Daily', 'Weekdays', 'Mon, Wed, Fri')
  String get recurrenceLabel {
    switch (recurrenceType) {
      case 'daily':
        return 'Daily';
      case 'weekdays':
        return 'Weekdays';
      case 'weekends':
        return 'Weekends';
      case 'custom':
        if (recurrenceDays == null || recurrenceDays!.isEmpty) return 'Custom';
        const dayNames = {
          1: 'Mon',
          2: 'Tue',
          3: 'Wed',
          4: 'Thu',
          5: 'Fri',
          6: 'Sat',
          7: 'Sun',
        };
        final days =
            recurrenceDays!
                .split(',')
                .map((s) => int.tryParse(s.trim()))
                .whereType<int>()
                .toList()
              ..sort();
        return days
            .map((d) => dayNames[d] ?? '')
            .where((s) => s.isNotEmpty)
            .join(', ');
      default:
        return '';
    }
  }

  /// Returns a new [TaskModel] with updated fields.
  /// Useful for state updates where only some properties change.
  TaskModel copyWith({
    int? id,
    String? title,
    String? note,
    String? date,
    String? startTime,
    String? endTime,
    int? color,
    int? remind,
    bool? isCompleted,
    String? categoryId,
    String? completedAt,
    String? createdAt,
    String? updatedAt,
    String? recurrenceType,
    String? recurrenceDays,
    String? recurrenceEndDate,
    bool clearRecurrenceEndDate = false,
    int? priority,
    List<SubtaskModel>? subtasks,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      remind: remind ?? this.remind,
      isCompleted: isCompleted ?? this.isCompleted,
      categoryId: categoryId ?? this.categoryId,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceDays: recurrenceDays ?? this.recurrenceDays,
      recurrenceEndDate:
          clearRecurrenceEndDate
              ? null
              : (recurrenceEndDate ?? this.recurrenceEndDate),
      priority: priority ?? this.priority,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  /// Converts the task object into a map, useful for database operations.
  /// The boolean [isCompleted] is stored as `1` or `0` for database compatibility.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'color': color,
      'remind': remind,
      'isCompleted': isCompleted ? 1 : 0,
      'categoryId': categoryId,
      'completedAt': completedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'recurrenceType': recurrenceType,
      'recurrenceDays': recurrenceDays,
      'recurrenceEndDate': recurrenceEndDate,
      'priority': priority,
    };
  }

  /// Creates a [TaskModel] instance from a map, typically retrieved from a database.
  /// Converts `isCompleted` from `1`/`0` back to `true`/`false`.
  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      note: map['note'],
      date: map['date'],
      startTime: map['startTime'],
      endTime: map['endTime'],
      color: map['color'],
      remind: map['remind'],
      isCompleted: map['isCompleted'] == 1,
      categoryId: map['categoryId'],
      completedAt: map['completedAt'] ?? '',
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      recurrenceType: map['recurrenceType'] ?? 'none',
      recurrenceDays: map['recurrenceDays'],
      recurrenceEndDate: map['recurrenceEndDate'],
      priority: (map['priority'] as int?) ?? 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          note == other.note &&
          date == other.date &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          color == other.color &&
          remind == other.remind &&
          isCompleted == other.isCompleted &&
          categoryId == other.categoryId &&
          completedAt == other.completedAt &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt &&
          recurrenceType == other.recurrenceType &&
          recurrenceDays == other.recurrenceDays &&
          recurrenceEndDate == other.recurrenceEndDate &&
          priority == other.priority &&
          listEquals(subtasks, other.subtasks);

  @override
  int get hashCode => Object.hash(
    id,
    title,
    note,
    date,
    startTime,
    endTime,
    color,
    remind,
    isCompleted,
    categoryId,
    completedAt,
    createdAt,
    updatedAt,
    recurrenceType,
    recurrenceDays,
    recurrenceEndDate,
    priority,
    Object.hashAll(subtasks),
  );
}
