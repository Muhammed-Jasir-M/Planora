import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

class AppPermissions {
  // Request notification permission from the user
  static Future<bool> requestNotificationPermissions() async {
    final status = await ph.Permission.notification.request();
    return status.isGranted; // Returns true if granted
  }

  // Check current status of notification permission
  static Future<bool> checkNotificationPermissions() async {
    final status = await ph.Permission.notification.status;
    return status.isGranted; // Returns true if already granted
  }

  // Request all relevant permissions (platform-specific)
  static Future<Map<ph.Permission, ph.PermissionStatus>>
  requestAllPermissions() async {
    return await [
      ph.Permission.notification,
      if (defaultTargetPlatform == TargetPlatform.iOS) ...[
        ph.Permission.calendarFullAccess, // For iOS calendar
        ph.Permission.reminders, // For iOS reminders
      ],
    ].request(); // Requests permissions and returns their statuses
  }

  static Future<void> openAppSettings() async {
    await ph.openAppSettings();
  }
}
