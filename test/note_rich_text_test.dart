import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:planora/features/notes/utils/note_rich_text.dart';

void main() {
  test('formattedPlainText preserves bullets, ordered lists, checkboxes, and headings', () {
    final deltaJson = jsonEncode([
      {'insert': 'Meeting Notes'},
      {
        'insert': '\n',
        'attributes': {'header': 1},
      },
      {'insert': 'First bullet'},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
      {'insert': 'Second bullet'},
      {
        'insert': '\n',
        'attributes': {'list': 'bullet'},
      },
      {'insert': 'Step one'},
      {
        'insert': '\n',
        'attributes': {'list': 'ordered'},
      },
      {'insert': 'Step two'},
      {
        'insert': '\n',
        'attributes': {'list': 'ordered'},
      },
      {'insert': 'Done item'},
      {
        'insert': '\n',
        'attributes': {'list': 'checked'},
      },
      {'insert': 'Open item'},
      {
        'insert': '\n',
        'attributes': {'list': 'unchecked'},
      },
      {'insert': 'Quote line'},
      {
        'insert': '\n',
        'attributes': {'blockquote': true},
      },
    ]);

    final doc = NoteRichText.decodeToDocument(deltaJson);
    final formatted = NoteRichText.formattedPlainText(doc);

    expect(
      formatted,
      '# Meeting Notes\n'
      '• First bullet\n'
      '• Second bullet\n'
      '1. Step one\n'
      '2. Step two\n'
      '[x] Done item\n'
      '[ ] Open item\n'
      '> Quote line',
    );
  });
}
