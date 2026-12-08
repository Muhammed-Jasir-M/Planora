import 'package:flutter_test/flutter_test.dart';
import 'package:planora/core/services/secret_vault_service.dart';

void main() {
  group('SecretVaultService', () {
    test(
      'encodeNotes and decodeNotes round-trip secret notes with tags and pin',
      () {
        const notes = [
          SecretNote(
            id: '1',
            title: 'Wi-Fi',
            body: 'Home-5G: secret123',
            updatedAt: '2026-12-08T10:00:00Z',
            tag: 'Login',
            isPinned: false,
          ),
          SecretNote(
            id: '2',
            title: 'Recovery',
            body: 'ABCD-1234',
            updatedAt: '2026-12-08T11:00:00Z',
            tag: 'Recovery',
            isPinned: true,
          ),
        ];

        final encoded = SecretVaultService.encodeNotes(notes);
        final decoded = SecretVaultService.decodeNotes(encoded);

        expect(decoded.length, 2);
        // Pinned note should sort first
        expect(decoded[0].id, '2');
        expect(decoded[0].tag, 'Recovery');
        expect(decoded[0].isPinned, isTrue);
        expect(decoded[1].id, '1');
        expect(decoded[1].tag, 'Login');
        expect(decoded[1].isPinned, isFalse);
      },
    );

    test('decodeNotes defaults tag and isPinned for legacy entries and skips empty ids', () {
      final decoded = SecretVaultService.decodeNotes(
        '[{"id":"","title":"Bad","body":"x","updatedAt":""},{"id":"9","title":"Legacy","body":"y","updatedAt":"2026-12-08T09:00:00Z"}]',
      );
      expect(decoded.length, 1);
      expect(decoded.first.id, '9');
      expect(decoded.first.tag, 'Personal');
      expect(decoded.first.isPinned, isFalse);
    });
  });
}
