import 'package:flutter_test/flutter_test.dart';
import 'package:planora/core/services/secret_vault_service.dart';

void main() {
  group('SecretVaultService', () {
    test('encodeNotes and decodeNotes round-trip secret notes with categoryId and pin', () {
      const notes = [
        SecretNote(
          id: '1',
          title: 'Wi-Fi',
          body: 'Home-5G: secret123',
          updatedAt: '2026-12-08T10:00:00Z',
          categoryId: 'personal',
          isPinned: false,
        ),
        SecretNote(
          id: '2',
          title: 'Recovery',
          body: 'ABCD-1234',
          updatedAt: '2026-12-08T11:00:00Z',
          categoryId: 'work',
          isPinned: true,
        ),
      ];

      final encoded = SecretVaultService.encodeNotes(notes);
      final decoded = SecretVaultService.decodeNotes(encoded);

      expect(decoded.length, 2);
      // Pinned note should sort first
      expect(decoded[0].id, '2');
      expect(decoded[0].categoryId, 'work');
      expect(decoded[0].isPinned, isTrue);
      expect(decoded[1].id, '1');
      expect(decoded[1].categoryId, 'personal');
      expect(decoded[1].isPinned, isFalse);
    });

    test('decodeNotes defaults categoryId to null and isPinned to false for legacy entries', () {
      final decoded = SecretVaultService.decodeNotes(
        '[{"id":"","title":"Bad","body":"x","updatedAt":""},{"id":"9","title":"Legacy","body":"y","updatedAt":"2026-12-08T09:00:00Z"}]',
      );
      expect(decoded.length, 1);
      expect(decoded.first.id, '9');
      expect(decoded.first.categoryId, isNull);
      expect(decoded.first.isPinned, isFalse);
    });
  });
}
