import 'package:dedo/models/task_model.dart';
import 'package:dedo/services/notification_service.dart';
import 'package:intl/intl.dart';

class TaskNotificationHelper {
  final NotificationService _notificationService;

  TaskNotificationHelper(this._notificationService);

  // Schedule all relevant notifications for a task
  Future<void> scheduleTaskNotifications(TaskModel task) async {
    try {
      final taskDate = DateFormat('dd/MM/yyyy').parse(task.date);
      final startTime = _parseTime(task.startTime, taskDate);
      final endTime = _parseTime(task.endTime, taskDate);

      if (task.remind > 0) {
        final reminderTime = startTime.subtract(Duration(minutes: task.remind));
        print('Scheduling reminder at $reminderTime'); // <-- Add here
        if (reminderTime.isAfter(DateTime.now())) {
          await _notificationService.scheduleNotification(
            id: _generateId(task.id!, 'reminder'),
            title: '🔔 Reminder: ${task.title}',
            body: 'Starts in ${task.remind} minutes',
            scheduledTime: reminderTime,
          );
        }
      }

      print('Scheduling start notification at $startTime'); // <-- Add here
      if (startTime.isAfter(DateTime.now())) {
        await _notificationService.scheduleNotification(
          id: _generateId(task.id!, 'start'),
          title: '⏰ ${task.title}',
          body: 'Task is starting now',
          scheduledTime: startTime,
        );
      }

      print('Scheduling end notification at $endTime'); // <-- Add here
      if (endTime.isAfter(startTime) && endTime.isAfter(DateTime.now())) {
        await _notificationService.scheduleNotification(
          id: _generateId(task.id!, 'end'),
          title: '✅ ${task.title}',
          body: 'Task is ending now',
          scheduledTime: endTime,
        );
      }

      if (task.repeat != 'None') {
        await _scheduleRepeatingTask(task, startTime);
      }
    } catch (e) {
      print('Error scheduling notifications: $e');
    }
    print('Scheduling notifications for task: ${task.title}');
    print(
      'Task date: ${task.date}, startTime: ${task.startTime}, endTime: ${task.endTime}',
    );
    final taskDate = DateFormat('dd/MM/yyyy').parse(task.date);
    final startTime = _parseTime(task.startTime, taskDate);
    print('Parsed startTime: $startTime');
    final endTime = _parseTime(task.endTime, taskDate);
    print('Parsed endTime: $endTime');
  }

  // Cancel all notifications for a task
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
      await _notificationService.cancelNotification(
        _generateId(task.id!, 'repeat'),
      );
    } catch (e) {
      print('Error cancelling notifications: $e');
    }
  }

  // Helper to parse time strings (e.g., "10:30 AM")
  DateTime _parseTime(String timeString, DateTime date) {
    final format = DateFormat('hh:mm a');
    final time = format.parse(timeString);
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // Generate unique ID for each notification type
  int _generateId(int taskId, String type) {
    const typeCodes = {'reminder': 1, 'start': 2, 'end': 3, 'repeat': 4};
    return taskId * 10 + typeCodes[type]!;
  }

  // Schedule repeating task notifications
  Future<void> _scheduleRepeatingTask(
    TaskModel task,
    DateTime firstOccurrence,
  ) async {
    final repeatInterval = _getRepeatInterval(task.repeat);
    if (repeatInterval == null) return;

    await _notificationService.scheduleNotification(
      id: _generateId(task.id!, 'repeat'),
      title: '🔄 ${task.title}',
      body: 'Your repeating task is due',
      scheduledTime: firstOccurrence.add(repeatInterval),
    );
  }

  Duration? _getRepeatInterval(String repeat) {
    switch (repeat) {
      case 'Daily':
        return const Duration(days: 1);
      case 'Weekly':
        return const Duration(days: 7);
      case 'Monthly':
        // Approximate - exact monthly would need more complex logic
        return const Duration(days: 30);
      default:
        return null;
    }
  }
}
