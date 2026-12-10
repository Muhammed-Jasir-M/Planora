import 'package:get_storage/get_storage.dart';

/// How often Planora should nudge the user to export a local backup.
enum BackupReminderFrequency {
  off,
  weekly,
  monthly;

  String get label => switch (this) {
    BackupReminderFrequency.off => 'Off',
    BackupReminderFrequency.weekly => 'Weekly',
    BackupReminderFrequency.monthly => 'Monthly',
  };
}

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

  // App Lock & Vault Lock preferences
  static bool get lockEnabled => _box.read('lock_enabled') ?? false;
  static set lockEnabled(bool val) => _box.write('lock_enabled', val);

  static bool get vaultLockEnabled => _box.read('vault_lock_enabled') ?? false;
  static set vaultLockEnabled(bool val) =>
      _box.write('vault_lock_enabled', val);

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
  static set remindersEnabled(bool val) => _box.write('reminders_enabled', val);

  /// Frequency of the local backup reminder. Off unless the user opts in.
  static BackupReminderFrequency get backupReminderFrequency {
    final stored = _box.read<String>('backup_reminder_frequency');
    return BackupReminderFrequency.values.firstWhere(
      (frequency) => frequency.name == stored,
      orElse: () => BackupReminderFrequency.off,
    );
  }

  static set backupReminderFrequency(BackupReminderFrequency value) =>
      _box.write('backup_reminder_frequency', value.name);

  /// When the last backup export completed, stored as a UTC ISO-8601 string.
  static DateTime? get lastBackupAt {
    final stored = _box.read<String>('last_backup_at');
    return stored == null ? null : DateTime.tryParse(stored);
  }

  static set lastBackupAt(DateTime? value) {
    if (value == null) {
      _box.remove('last_backup_at');
    } else {
      _box.write('last_backup_at', value.toUtc().toIso8601String());
    }
  }

  /// True when the backup reminder is enabled and no recent backup exists.
  static bool get isBackupDue {
    final frequency = backupReminderFrequency;
    if (frequency == BackupReminderFrequency.off) return false;
    final last = lastBackupAt;
    if (last == null) return true;
    final daysSince = DateTime.now().difference(last).inDays;
    return frequency == BackupReminderFrequency.weekly
        ? daysSince >= 7
        : daysSince >= 30;
  }
}
