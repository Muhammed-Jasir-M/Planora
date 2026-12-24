import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class LockException implements Exception {
  final String message;
  LockException(this.message);

  @override
  String toString() => message;
}

class LockService {
  static final LockService _instance = LockService._internal(
    const FlutterSecureStorage(),
    LocalAuthentication(),
  );

  factory LockService({
    FlutterSecureStorage? secureStorage,
    LocalAuthentication? localAuth,
  }) {
    if (secureStorage == null && localAuth == null) {
      return _instance;
    }
    return LockService._internal(
      secureStorage ?? const FlutterSecureStorage(),
      localAuth ?? LocalAuthentication(),
    );
  }

  LockService._internal(this._secureStorage, this._localAuth);

  static const pinLength = 4;
  static const _pinHashKey = 'planora_app_pin_hash';

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuth;
  bool? _cachedCanUseBiometrics;

  /// Most recent cached result of [canUseBiometrics], if already checked.
  bool? get cachedCanUseBiometrics => _cachedCanUseBiometrics;

  /// Checks if a PIN passcode is set in the secure storage.
  Future<bool> hasPin() async {
    final hash = await _readPinHash();
    return hash != null && hash.isNotEmpty;
  }

  /// Sets a new PIN passcode in secure storage using a per-PIN random salt.
  Future<void> setPin(String pin) async {
    _validatePinFormat(pin);
    await _writePinHash(_hashPinSalted(pin));
  }

  /// Verifies if a given PIN matches the stored passcode.
  /// Legacy unsalted SHA-256 hashes are verified and transparently upgraded to salted `v2` format.
  Future<bool> verifyPin(String pin) async {
    _validatePinFormat(pin);
    final stored = await _readPinHash();
    if (stored == null || stored.isEmpty) return false;

    if (stored.startsWith('v2:')) {
      final parts = stored.split(':');
      if (parts.length != 3) return false;
      final salt = parts[1];
      final expectedHash = parts[2];
      return _sha256WithSalt(salt, pin) == expectedHash;
    }

    // Legacy unsalted SHA-256 verification + transparent upgrade
    if (stored == _hashPinLegacy(pin)) {
      await _writePinHash(_hashPinSalted(pin));
      return true;
    }
    return false;
  }

  /// Deletes the stored passcode PIN.
  Future<void> clearPin() async {
    await _deletePinHash();
  }

  /// Checks if biometrics are supported and set up on this device.
  Future<bool> canUseBiometrics() async {
    bool result = false;
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      if (isSupported) {
        final canCheck = await _localAuth.canCheckBiometrics;
        if (canCheck) {
          final available = await _localAuth.getAvailableBiometrics();
          result = available.isNotEmpty || canCheck;
        }
      }
    } on MissingPluginException {
      result = false;
    } on PlatformException {
      result = false;
    }
    _cachedCanUseBiometrics = result;
    return result;
  }

  /// Triggers biometric authentication (fingerprint/face ID unlock).
  Future<bool> authenticateWithBiometrics({String? reason}) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason ?? 'Unlock Planora',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on MissingPluginException {
      throw LockException(
        'Biometrics plugin is not ready. Fully stop the app, then run flutter run again.',
      );
    } on PlatformException catch (e) {
      if (e.code == 'NotAvailable' ||
          e.code == 'NotEnrolled' ||
          e.code == 'PasscodeNotSet') {
        throw LockException(
          'Set up biometric unlock in your device settings first.',
        );
      }
      return false;
    }
  }

  Future<String?> _readPinHash() {
    return _guardStorage(() => _secureStorage.read(key: _pinHashKey));
  }

  Future<void> _writePinHash(String hash) {
    return _guardStorage(
      () => _secureStorage.write(key: _pinHashKey, value: hash),
    );
  }

  Future<void> _deletePinHash() {
    return _guardStorage(() => _secureStorage.delete(key: _pinHashKey));
  }

  Future<T> _guardStorage<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on MissingPluginException {
      throw LockException(
        'Secure storage is not ready. Fully stop the app, then run flutter run again.',
      );
    } on PlatformException catch (e) {
      throw LockException(e.message ?? 'Could not access secure storage.');
    }
  }

  void _validatePinFormat(String pin) {
    if (pin.length != pinLength || int.tryParse(pin) == null) {
      throw LockException('PIN must be $pinLength digits');
    }
  }

  String _hashPinSalted(String pin) {
    final rng = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => rng.nextInt(256));
    final saltHex = saltBytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    final digest = _sha256WithSalt(saltHex, pin);
    return 'v2:$saltHex:$digest';
  }

  String _sha256WithSalt(String saltHex, String pin) {
    return sha256.convert(utf8.encode('$saltHex:$pin')).toString();
  }

  String _hashPinLegacy(String pin) {
    return sha256.convert(utf8.encode(pin)).toString();
  }
}
