import 'package:get_storage/get_storage.dart';

class UserService {
  static final _box = GetStorage();

  static String get username => _box.read('username') ?? 'Guest';

  static set username(String name) => _box.write('username', name);

  static bool get hasUsername => _box.hasData('username');

  static Future<void> clearUsername() async => await _box.remove('username');
}
