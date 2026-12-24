import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;

/// Encrypts and decrypts Secret Vault backup payloads using PBKDF2-HMAC-SHA256
/// key derivation + AES-256-CBC + HMAC-SHA256 (Encrypt-then-MAC).
class VaultBackupCrypto {
  VaultBackupCrypto._();

  static const int _version = 1;
  static const int _iterations = 100000;
  static const int _saltLength = 16;
  static const int _ivLength = 16;

  static Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  /// Derives 64 bytes via PBKDF2-HMAC-SHA256 (32-byte AES key + 32-byte MAC key).
  static Uint8List _deriveKeyMaterial(
    String passphrase,
    Uint8List salt, {
    int iterations = _iterations,
  }) {
    final passwordBytes = utf8.encode(passphrase);
    final hmac = Hmac(sha256, passwordBytes);
    final output = BytesBuilder();
    const blockCount = 2; // 2 * 32 = 64 bytes

    for (var block = 1; block <= blockCount; block++) {
      final blockInput = Uint8List(salt.length + 4)
        ..setRange(0, salt.length, salt)
        ..[salt.length] = (block >> 24) & 0xff
        ..[salt.length + 1] = (block >> 16) & 0xff
        ..[salt.length + 2] = (block >> 8) & 0xff
        ..[salt.length + 3] = block & 0xff;

      var u = Uint8List.fromList(hmac.convert(blockInput).bytes);
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.add(t);
    }

    return output.toBytes();
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Map<String, dynamic> encryptPayload(
    String plaintext,
    String passphrase,
  ) {
    if (passphrase.isEmpty) {
      throw ArgumentError('Passphrase cannot be empty.');
    }
    final salt = _randomBytes(_saltLength);
    final ivBytes = _randomBytes(_ivLength);
    final keyMaterial = _deriveKeyMaterial(passphrase, salt);
    final aesKey = enc.Key(Uint8List.sublistView(keyMaterial, 0, 32));
    final macKey = Uint8List.sublistView(keyMaterial, 32, 64);

    final iv = enc.IV(ivBytes);
    final encrypter = enc.Encrypter(enc.AES(aesKey, mode: enc.AESMode.cbc));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);

    final macInput = BytesBuilder()
      ..add(salt)
      ..add(ivBytes)
      ..add(encrypted.bytes);
    final mac = Hmac(sha256, macKey).convert(macInput.toBytes()).bytes;

    return {
      'version': _version,
      'iterations': _iterations,
      'salt': base64Encode(salt),
      'iv': base64Encode(ivBytes),
      'ciphertext': encrypted.base64,
      'mac': base64Encode(mac),
    };
  }

  static String decryptPayload(
    Map<String, dynamic> envelope,
    String passphrase,
  ) {
    if (passphrase.isEmpty) {
      throw const FormatException('Passphrase is required.');
    }
    final version = envelope['version'];
    if (version != _version) {
      throw const FormatException('Unsupported encrypted vault format.');
    }
    final iterations = (envelope['iterations'] as int?) ?? _iterations;
    final salt = base64Decode(envelope['salt'] as String);
    final ivBytes = base64Decode(envelope['iv'] as String);
    final cipherBytes = base64Decode(envelope['ciphertext'] as String);
    final expectedMac = base64Decode(envelope['mac'] as String);

    final keyMaterial = _deriveKeyMaterial(
      passphrase,
      salt,
      iterations: iterations,
    );
    final aesKey = enc.Key(Uint8List.sublistView(keyMaterial, 0, 32));
    final macKey = Uint8List.sublistView(keyMaterial, 32, 64);

    final macInput = BytesBuilder()
      ..add(salt)
      ..add(ivBytes)
      ..add(cipherBytes);
    final actualMac = Hmac(sha256, macKey).convert(macInput.toBytes()).bytes;

    if (!_constantTimeEquals(actualMac, expectedMac)) {
      throw const FormatException('Incorrect passphrase or corrupted vault.');
    }

    final encrypter = enc.Encrypter(enc.AES(aesKey, mode: enc.AESMode.cbc));
    return encrypter.decrypt(enc.Encrypted(cipherBytes), iv: enc.IV(ivBytes));
  }
}
