import 'package:get_storage/get_storage.dart';

class UserService {
  // Internal storage instance using GetStorage
  static final _box = GetStorage();

  // Get the stored username, return 'Guest' if none found
  static String get username => _box.read('username') ?? 'Guest';

  // Set the username in storage
  static set username(String name) => _box.write('username', name);

  // Check if a username is already stored
  static bool get hasUsername => _box.hasData('username');

  // Onboarding completion flag
  static bool get onboardingCompleted =>
      _box.read<bool>('onboarding_completed') ?? false;
  static set onboardingCompleted(bool val) =>
      _box.write('onboarding_completed', val);

  // Clear the stored username
  static Future<void> clearUsername() async => await _box.remove('username');

  // App Lock preferences
  static bool get lockEnabled => _box.read('lock_enabled') ?? false;
  static set lockEnabled(bool val) => _box.write('lock_enabled', val);

  static bool get biometricEnabled => _box.read('biometric_enabled') ?? false;
  static set biometricEnabled(bool val) => _box.write('biometric_enabled', val);

  /// Grace period before the app re-locks after being backgrounded.
  /// 0 means lock immediately. This is a preference, never a secret.
  static int get autoLockDelaySeconds =>
      _box.read('auto_lock_delay_seconds') ?? 0;
  static set autoLockDelaySeconds(int seconds) =>
      _box.write('auto_lock_delay_seconds', seconds);

  // Task reminder preferences. Reminders are on by default so existing
  // behavior is preserved for users who never open Settings.
  static bool get remindersEnabled =>
      _box.read<bool>('reminders_enabled') ?? true;
  static set remindersEnabled(bool val) =>
      _box.write('reminders_enabled', val);

  /// Lead time pre-selected for a new task's reminder, in minutes.
  /// 0 means "no reminder".
  static int get defaultReminderMinutes =>
      _box.read('default_reminder_minutes') ?? 5;
  static set defaultReminderMinutes(int minutes) =>
      _box.write('default_reminder_minutes', minutes);
}
