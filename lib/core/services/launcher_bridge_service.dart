import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:planora/data/models/task_model.dart';

/// Bridges Android launcher App Shortcuts and the Today Home Screen Widget.
class LauncherBridgeService {
  LauncherBridgeService._();

  static const MethodChannel _channel = MethodChannel(
    'com.example.planora/launcher',
  );

  /// Registers a listener for shortcut/widget taps while the app is running
  /// and delivers any cold-start action.
  static Future<void> init({required ValueChanged<String> onAction}) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onLauncherAction' && call.arguments is String) {
        onAction(call.arguments as String);
      }
    });

    try {
      final initial = await _channel.invokeMethod<String>('getInitialAction');
      if (initial != null && initial.trim().isNotEmpty) {
        onAction(initial.trim());
      }
    } on MissingPluginException {
      // Ignored on non-Android platforms and in widget tests.
    } catch (e) {
      debugPrint('LauncherBridgeService.init failed: $e');
    }
  }

  /// Pushes today's completion summary and up to 4 pending tasks to the widget.
  static Future<void> updateTodayWidget(List<TaskModel> allTasks) async {
    final now = DateTime.now();
    final todayTasks = allTasks.where((t) => t.matchesDate(now)).toList();
    final completed = todayTasks.where((t) => t.isCompleted).length;
    final pending = todayTasks
        .where((t) => !t.isCompleted)
        .take(4)
        .map((t) => {'title': t.title, 'time': t.startTime})
        .toList();

    final payload = jsonEncode({
      'completed': completed,
      'total': todayTasks.length,
      'tasks': pending,
    });

    try {
      await _channel.invokeMethod<bool>('updateTodayWidget', {
        'payload': payload,
      });
    } on MissingPluginException {
      // Ignored on non-Android platforms and in widget tests.
    } catch (e) {
      debugPrint('LauncherBridgeService.updateTodayWidget failed: $e');
    }
  }
}
