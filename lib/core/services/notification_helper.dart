import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/data/models/task_model.dart';

class TaskNotificationHelper {
  final NotificationService _notificationService;

  // Constructor receives a NotificationService instance
  TaskNotificationHelper(this._notificationService);

  /// Resolves the relevant target date for scheduling notifications.
  /// For one-off tasks, returns the scheduled date.
  /// For recurring tasks/habits, finds the next occurrence whose start time is in the future.
  DateTime _resolveNextTargetDate(TaskModel task) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (!task.isRecurring) {
      if (task.date.isEmpty) return today;
      try {
        return DateFormat('dd/MM/yyyy').parse(task.date);
      } catch (_) {
        return today;
      }
    }

    // For recurring tasks, find the nearest occurrence whose start time is in the future
    for (int i = 0; i <= 14; i++) {
      final date = today.add(Duration(days: i));
      if (task.matchesDate(date)) {
        try {
          final startTime = _parseTime(task.startTime, date);
          if (startTime.isAfter(now)) {
            return date;
          }
        } catch (_) {}
      }
    }

    return today;
  }

  // Schedule all relevant notifications for a given task.
  // Does nothing while the global reminder toggle in Settings is off.
  Future<void> scheduleTaskNotifications(TaskModel task) async {
    if (!UserService.remindersEnabled) return;
    if (task.id == null || task.startTime.isEmpty) return;
    if (!task.isRecurring && task.date.isEmpty) return;

    try {
      final taskDate = _resolveNextTargetDate(task);

      // Parse the start and end times into DateTime objects combined with taskDate
      final startTime = _parseTime(task.startTime, taskDate);
      final endTime = task.endTime.isNotEmpty
          ? _parseTime(task.endTime, taskDate)
          : null;

      final repeatDaily =
          task.recurrenceType == 'daily' &&
          (task.recurrenceEndDate == null || task.recurrenceEndDate!.isEmpty);
      final matchComponents = repeatDaily ? DateTimeComponents.time : null;

      // Schedule reminder notification if remind time is greater than 0
      if (task.remind > 0) {
        final reminderTime = startTime.subtract(Duration(minutes: task.remind));
        debugPrint('Scheduling reminder at $reminderTime');

        if (reminderTime.isAfter(DateTime.now())) {
          await _notificationService.scheduleNotification(
            id: _generateId(task.id!, 'reminder'),
            title: '🔔 Reminder: ${task.title}',
            body: 'Starts in ${task.remind} minutes',
            scheduledTime: reminderTime,
            payload: '${task.id}',
            includeTaskActions: true,
            matchDateTimeComponents: matchComponents,
          );
        }
      }

      debugPrint('Scheduling start notification at $startTime');
      if (startTime.isAfter(DateTime.now())) {
        await _notificationService.scheduleNotification(
          id: _generateId(task.id!, 'start'),
          title: '⏰ ${task.title}',
          body: task.isRecurring
              ? 'Habit time: ${task.title}'
              : 'Task is starting now',
          scheduledTime: startTime,
          payload: '${task.id}',
          includeTaskActions: true,
          matchDateTimeComponents: matchComponents,
        );
      }

      if (endTime != null) {
        debugPrint('Scheduling end notification at $endTime');
        if (endTime.isAfter(startTime) && endTime.isAfter(DateTime.now())) {
          await _notificationService.scheduleNotification(
            id: _generateId(task.id!, 'end'),
            title: '✅ ${task.title}',
            body: 'Task is ending now',
            scheduledTime: endTime,
            matchDateTimeComponents: matchComponents,
          );
        }
      }
    } catch (e) {
      debugPrint('Error scheduling notifications: $e');
    }
  }

  // Cancel all notifications related to a task (reminder, start, end)
  Future<void> cancelTaskNotifications(TaskModel task) async {
    try {
      await _notificationService.cancelNotification(
        _generateId(task.id!, 'reminder'),
      );
      await _notificationService.cancelNotification(
        _generateId(task.id!, 'start'),
      );
      await _notificationService.cancelNotification(
        _generateId(task.id!, 'end'),
      );
    } catch (e) {
      debugPrint('Error cancelling notifications: $e');
    }
  }

  // Helper method to parse time string (e.g., "10:30 AM" or "14:30") into DateTime combined with given date
  DateTime _parseTime(String timeString, DateTime date) {
    final trimmed = timeString.trim();
    DateTime time;
    try {
      time = DateFormat('hh:mm a').parse(trimmed);
    } catch (_) {
      time = DateFormat('HH:mm').parse(trimmed);
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // Generate unique notification ID based on task ID and notification type
  int _generateId(int taskId, String type) {
    const typeCodes = {'reminder': 1, 'start': 2, 'end': 3};
    return taskId * 10 + typeCodes[type]!;
  }
}
