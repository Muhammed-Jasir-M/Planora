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

  // Clear the stored username
  static Future<void> clearUsername() async => await _box.remove('username');

  // App Lock preferences
  static bool get lockEnabled => _box.read('lock_enabled') ?? false;
  static set lockEnabled(bool val) => _box.write('lock_enabled', val);

  static bool get biometricEnabled => _box.read('biometric_enabled') ?? false;
  static set biometricEnabled(bool val) => _box.write('biometric_enabled', val);
}
