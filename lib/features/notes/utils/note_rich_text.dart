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
}
