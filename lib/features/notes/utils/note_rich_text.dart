import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart' as quill;

/// Backwards-compatible Quill Delta serialization and plain-text preview helper.
///
/// Stores Quill Delta JSON inside existing `notes.body` and `SecretNote.body`
/// text fields while seamlessly loading legacy plain-text notes and backups.
class NoteRichText {
  NoteRichText._();

  static final RegExp _legacyHeaderPattern = RegExp(
    r'^<!--planora:align=(left|center|right);size=(small|normal|large)-->\n?',
  );

  /// Decodes raw note body (Quill Delta JSON or legacy plain text) into a [quill.Document].
  static quill.Document decodeToDocument(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return quill.Document();
    }

    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return quill.Document.fromJson(decoded);
        }
      } catch (_) {
        // Fall through to plain-text document when not valid Delta JSON.
      }
    }

    final plain = raw.replaceFirst(_legacyHeaderPattern, '');
    return quill.Document()..insert(0, plain);
  }

  /// Encodes a [quill.Document] as Delta JSON, or `''` when empty.
  static String encodeDocument(quill.Document doc) {
    if (doc.toPlainText().trim().isEmpty) {
      return '';
    }
    return jsonEncode(doc.toDelta().toJson());
  }

  /// Extracts clean human-readable plain text for card previews, search, and sharing.
  static String plainPreview(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return quill.Document.fromJson(decoded).toPlainText().trim();
        }
      } catch (_) {
        // Fall through to legacy plain-text stripping.
      }
    }

    return raw.replaceFirst(_legacyHeaderPattern, '').trim();
  }

  /// Counts words in plain visible document text.
  static int wordCountFromPlain(String plainText) {
    final trimmed = plainText.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  /// Exports a [quill.Document] as clean formatted plain text preserving
  /// bullets (`• `), numbered lists (`1. `), checkboxes (`[x]` / `[ ]`),
  /// blockquotes (`> `), and headings (`# `).
  static String formattedPlainText(quill.Document doc) {
    final ops = doc.toDelta().toJson();
    final lines = <String>[];
    final currentLine = StringBuffer();
    var orderedIndex = 0;

    void flushLine(Map<String, dynamic>? attrs) {
      final text = currentLine.toString();
      currentLine.clear();

      final listType = attrs?['list'] as String?;
      final header = attrs?['header'];
      final isQuote = attrs?['blockquote'] == true;
      final indent = (attrs?['indent'] as num?)?.toInt() ?? 0;
      final pad = indent > 0 ? '  ' * indent : '';

      if (listType == 'ordered') {
        orderedIndex += 1;
        lines.add('$pad$orderedIndex. $text');
      } else {
        orderedIndex = 0;
        if (listType == 'bullet') {
          lines.add('$pad• $text');
        } else if (listType == 'checked') {
          lines.add('$pad[x] $text');
        } else if (listType == 'unchecked') {
          lines.add('$pad[ ] $text');
        } else if (isQuote) {
          lines.add('$pad> $text');
        } else if (header is int && header > 0) {
          lines.add('${'#' * header.clamp(1, 3)} $text');
        } else {
          lines.add(text);
        }
      }
    }

    for (final rawOp in ops) {
      if (rawOp is! Map) continue;
      final insert = rawOp['insert'];
      final attrs = rawOp['attributes'] is Map
          ? Map<String, dynamic>.from(rawOp['attributes'] as Map)
          : null;

      if (insert is! String) continue;

      final parts = insert.split('\n');
      for (var i = 0; i < parts.length; i++) {
        currentLine.write(parts[i]);
        if (i < parts.length - 1) {
          flushLine(attrs);
        }
      }
    }

    if (currentLine.isNotEmpty) {
      flushLine(null);
    }

    while (lines.isNotEmpty && lines.last.trim().isEmpty) {
      lines.removeLast();
    }
    return lines.join('\n').trimRight();
  }
}
