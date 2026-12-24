import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_storage/get_storage.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';

/// Action IDs for Planora interactive task notifications.
class NotificationActionIds {
  NotificationActionIds._();

  static const String markDone = 'mark_done';
  static const String snooze15 = 'snooze_15';
  static const String snooze60 = 'snooze_60';
}

/// Top-level background notification action entrypoint required by Android.
@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.handleNotificationActionResponse(response);
}

class NotificationService {
  // Singleton pattern for global access
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Fixed ID reserved for the recurring backup reminder so task resyncs can
  /// cancel every other pending notification without dropping it.
  static const int backupReminderNotificationId = 3000;

  bool _isInitialized = false;

  /// Callback invoked in the foreground isolate when a notification action
  /// updates SQLite so active BLoCs can refresh immediately.
  static VoidCallback? onForegroundTaskMutated;

  /// Handles `Mark Done`, `Snooze 15m`, and `Snooze 1h` notification actions
  /// in either the foreground or background isolate without opening the app.
  static Future<void> handleNotificationActionResponse(
    NotificationResponse response,
  ) async {
    final actionId = response.actionId;
    if (actionId == null || actionId.isEmpty) return;

    final taskId = int.tryParse(response.payload ?? '');
    if (taskId == null) return;

    await GetStorage.init();
    final repo = TaskRepository(DBHelper.instance);

    if (actionId == NotificationActionIds.markDone) {
      final task = await repo.getTaskById(taskId);
      if (task != null && !task.isCompleted) {
        await repo.toggleTaskCompletion(taskId, true);
      }
      final service = NotificationService();
      await service.init();
      await service.cancelNotification(taskId * 10 + 1);
      await service.cancelNotification(taskId * 10 + 2);
      await service.cancelNotification(taskId * 10 + 3);
      await GetStorage().write('needsTaskRefresh', true);
      onForegroundTaskMutated?.call();
      return;
    }

    if (actionId == NotificationActionIds.snooze15 ||
        actionId == NotificationActionIds.snooze60) {
      // Respect the global reminder toggle: a snooze must not resurrect a
      // notification the user has turned off.
      if (!UserService.remindersEnabled) return;
      final minutes = actionId == NotificationActionIds.snooze15 ? 15 : 60;
      final task = await repo.getTaskById(taskId);
      final title = task?.title ?? 'Task Reminder';
      final service = NotificationService();
      await service.init();
      await service.scheduleNotification(
        id: taskId * 10 + 4,
        title: '🔔 Snoozed: $title',
        body: 'Snoozed for ${minutes == 60 ? '1 hour' : '15 minutes'}',
        scheduledTime: DateTime.now().add(Duration(minutes: minutes)),
        payload: '$taskId',
        includeTaskActions: true,
      );
    }
  }

  // Initialize the notification service
  Future<void> init() async {
    if (_isInitialized) return;

    // Set up timezone data
    await _setupTimeZone();

    // Android-specific initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS-specific initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
        );

    // Combined platform settings
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Initialize plugin with settings and action handlers
    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: handleNotificationActionResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Explicitly create notification channel for Android
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'task_channel',
        'Task Reminders',
        description: 'Notifications for task reminders',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'backup_channel',
        'Backup Reminders',
        description: 'Reminders to export a local Planora backup',
        importance: Importance.defaultImportance,
      ),
    );

    // Request notification & exact alarm permissions on Android 13+/14+ when needed
    final canExact = await androidPlugin?.canScheduleExactNotifications();
    if (canExact == false) {
      await androidPlugin?.requestExactAlarmsPermission();
    }

    _isInitialized = true;
  }

  // Set up timezone configuration using device's current timezone
  Future<void> _setupTimeZone() async {
    tz_data.initializeTimeZones(); // Load timezone data
    try {
      final timeZone =
          await FlutterTimezone.getLocalTimezone(); // Get current timezone
      final timeZoneId = timeZone.identifier;
      debugPrint('Local timezone detected: $timeZoneId');
      tz.setLocalLocation(tz.getLocation(timeZoneId)); // Set local timezone
      debugPrint('Timezone set to: ${tz.local.name}');
    } catch (e) {
      debugPrint('Timezone detection failed, falling back to UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }
  }

  // Define notification appearance and behavior
  NotificationDetails _notificationDetails({bool includeTaskActions = false}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'task_channel', // channel ID
        'Task Reminders', // channel name
        channelDescription: 'Notifications for task reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
        actions: includeTaskActions
            ? const <AndroidNotificationAction>[
                AndroidNotificationAction(
                  NotificationActionIds.markDone,
                  'Mark Done',
                  showsUserInterface: false,
                  cancelNotification: true,
                ),
                AndroidNotificationAction(
                  NotificationActionIds.snooze15,
                  'Snooze 15m',
                  showsUserInterface: false,
                  cancelNotification: true,
                ),
                AndroidNotificationAction(
                  NotificationActionIds.snooze60,
                  'Snooze 1h',
                  showsUserInterface: false,
                  cancelNotification: true,
                ),
              ]
            : null,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  NotificationDetails _backupNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'backup_channel',
        'Backup Reminders',
        channelDescription: 'Reminders to export a local Planora backup',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Schedules the recurring backup reminder at 10:00 local time, or cancels
  /// it when the preference is [BackupReminderFrequency.off].
  Future<void> scheduleBackupReminder() async {
    final frequency = UserService.backupReminderFrequency;
    if (frequency == BackupReminderFrequency.off) {
      await cancelNotification(backupReminderNotificationId);
      return;
    }

    await init();

    final now = DateTime.now();
    final nextReminder = DateTime(
      now.year,
      now.month,
      now.day,
      10,
    ).add(const Duration(days: 7));
    final match = frequency == BackupReminderFrequency.weekly
        ? DateTimeComponents.dayOfWeekAndTime
        : DateTimeComponents.dayOfMonthAndTime;

    try {
      await _notifications.zonedSchedule(
        id: backupReminderNotificationId,
        title: 'Time to back up Planora',
        body: 'Export a backup in Settings to keep your tasks safe.',
        scheduledDate: tz.TZDateTime.from(nextReminder, tz.local),
        notificationDetails: _backupNotificationDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: match,
      );
    } catch (e) {
      debugPrint('Backup reminder scheduling failed: $e');
    }
  }

  /// Displays an immediate notification (used by Focus Timer completion).
  Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();
    await _notifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _notificationDetails(),
    );
  }

  // Schedule a notification for a specific DateTime
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
    bool includeTaskActions = false,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    await init();
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    // Avoid scheduling past notifications
    if (tzTime.isBefore(tz.TZDateTime.now(tz.local))) return;

    final details = _notificationDetails(
      includeTaskActions: includeTaskActions,
    );

    try {
      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (e) {
      debugPrint('Exact alarm scheduling failed, falling back to inexact: $e');
      await _notifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    }
  }

  // Cancel a single notification using its ID
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id: id);
  }

  // Cancel all notifications at once. Task resyncs keep the recurring backup
  // reminder; a full reset cancels everything.
  Future<void> cancelAllNotifications({bool keepBackupReminder = true}) async {
    if (!keepBackupReminder) {
      await _notifications.cancelAll();
      return;
    }

    final pending = await _notifications.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id != backupReminderNotificationId) {
        await _notifications.cancel(id: request.id);
      }
    }
  }
}
