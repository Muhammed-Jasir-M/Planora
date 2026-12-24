import 'package:flutter_test/flutter_test.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/services/vault_backup_crypto.dart';

void main() {
  group('VaultBackupCrypto', () {
    test('encrypts and decrypts SecretNote payload', () {
      final items = [
        const SecretNote(
          id: 'n1',
          title: 'Private Idea',
          body: 'Encrypted body',
          updatedAt: '2026-12-24T12:00:00Z',
        ),
        const SecretNote(
          id: 'n2',
          title: 'GitHub Recovery',
          body: 'User: dev@planora.app\nBackup code: 1234-5678',
          updatedAt: '2026-12-24T12:05:00Z',
          isPinned: true,
        ),
      ];

      final encoded = SecretVaultService.encodeNotes(items);
      final envelope = VaultBackupCrypto.encryptPayload(encoded, 'my-pass-42');
      final decrypted = VaultBackupCrypto.decryptPayload(
        envelope,
        'my-pass-42',
      );
      final decoded = SecretVaultService.decodeNotes(decrypted);

      expect(decoded.length, 2);
      expect(decoded[0].id, 'n2');
      expect(decoded[0].isPinned, isTrue);
      expect(decoded[1].id, 'n1');
      expect(decoded[1].body, 'Encrypted body');
    });

    test('rejects wrong passphrase', () {
      final envelope = VaultBackupCrypto.encryptPayload(
        '[{"id":"1","title":"t","body":"b","updatedAt":"2026-12-24"}]',
        'correct-pass',
      );

      expect(
        () => VaultBackupCrypto.decryptPayload(envelope, 'wrong-pass'),
        throwsFormatException,
      );
    });
  });
}
