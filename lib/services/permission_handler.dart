import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class AppPermissions {
  static Future<bool> requestNotificationPermissions() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<bool> checkNotificationPermissions() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  static Future<Map<Permission, PermissionStatus>>
  requestAllPermissions() async {
    return await [
      Permission.notification,
      if (defaultTargetPlatform == TargetPlatform.iOS) ...[
        Permission.calendarFullAccess,
        Permission.reminders,
      ],
    ].request();
  }

  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
