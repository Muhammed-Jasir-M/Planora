import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';

class InMemorySecureStorage implements FlutterSecureStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _store[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _store.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DummyLocalAuth implements LocalAuthentication {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Model Equality & copyWith (KI-15, KI-16)', () {
    test('TaskModel value equality detects completion and title changes', () {
      final a = TaskModel(id: 1, title: 'A', note: '', color: 0xFF00B2E7);
      final b = TaskModel(id: 1, title: 'A', note: '', color: 0xFF00B2E7);
      final c = a.copyWith(isCompleted: true);

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test(
      'CategoryModel equality detects name/color changes and copyWith works',
      () {
        const a = CategoryModel(id: 'work', name: 'Work', color: 0xFF4B68FF);
        final b = a.copyWith(name: 'Office');

        expect(a, isNot(equals(b)));
        expect(b.id, 'work');
        expect(b.name, 'Office');
      },
    );

    test('ThemeChangedEvent supports Equatable value equality (KI-21)', () {
      expect(
        const ThemeChangedEvent(ThemeMode.dark),
        equals(const ThemeChangedEvent(ThemeMode.dark)),
      );
      expect(
        const ThemeChangedEvent(ThemeMode.dark),
        isNot(equals(const ThemeChangedEvent(ThemeMode.light))),
      );
    });
  });

  group('LockService salted PIN & legacy migration (KI-25)', () {
    test('setPin stores v2 salted hash and verifyPin validates it', () async {
      final storage = InMemorySecureStorage();
      final lockService = LockService(
        secureStorage: storage,
        localAuth: DummyLocalAuth(),
      );

      await lockService.setPin('1234');
      final stored = await storage.read(key: 'planora_app_pin_hash');

      expect(stored, isNotNull);
      expect(stored!.startsWith('v2:'), isTrue);
      expect(await lockService.verifyPin('1234'), isTrue);
      expect(await lockService.verifyPin('9999'), isFalse);
    });

    test(
      'verifyPin transparently upgrades legacy unsalted SHA-256 hash',
      () async {
        final storage = InMemorySecureStorage();
        final legacyHash = sha256.convert(utf8.encode('4321')).toString();
        await storage.write(key: 'planora_app_pin_hash', value: legacyHash);

        final lockService = LockService(
          secureStorage: storage,
          localAuth: DummyLocalAuth(),
        );

        expect(await lockService.verifyPin('4321'), isTrue);
        final upgraded = await storage.read(key: 'planora_app_pin_hash');
        expect(upgraded, isNotNull);
        expect(upgraded!.startsWith('v2:'), isTrue);
        expect(await lockService.verifyPin('4321'), isTrue);
      },
    );
  });
}
