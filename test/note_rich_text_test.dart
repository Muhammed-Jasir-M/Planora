import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';

void main() {
  group('NoteRichText (Quill)', () {
    test('decodeToDocument and encodeDocument round-trip Quill Delta JSON', () {
      final deltaJson = jsonEncode([
        {
          'insert': 'Meeting\n',
          'attributes': {'header': 2},
        },
        {
          'insert': 'Action item',
          'attributes': {'bold': true},
        },
        {'insert': '\n'},
      ]);

      final doc = NoteRichText.decodeToDocument(deltaJson);
      expect(doc.toPlainText().trim(), 'Meeting\nAction item');

      final reEncoded = NoteRichText.encodeDocument(doc);
      expect(NoteRichText.plainPreview(reEncoded), 'Meeting\nAction item');
    });

    test('decodeToDocument falls back cleanly for legacy plain text', () {
      const legacy =
          '<!--planora:align=center;size=large-->\nPlain legacy note';
      final doc = NoteRichText.decodeToDocument(legacy);
      expect(doc.toPlainText().trim(), 'Plain legacy note');
      expect(NoteRichText.plainPreview(legacy), 'Plain legacy note');
    });

    test(
      'encodeDocument returns empty string for whitespace-only document',
      () {
        final doc = NoteRichText.decodeToDocument('   \n');
        expect(NoteRichText.encodeDocument(doc), '');
      },
    );

    test('wordCountFromPlain counts words accurately', () {
      expect(NoteRichText.wordCountFromPlain(''), 0);
      expect(NoteRichText.wordCountFromPlain('  One   two\nthree '), 3);
    });
  });
}
