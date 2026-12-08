import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Immutable model for an encrypted note stored in [SecretVaultService].
class SecretNote {
  const SecretNote({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.tag = 'Personal',
    this.isPinned = false,
  });

  static const List<String> vaultTags = [
    'Login',
    'Finance',
    'Recovery',
    'Personal',
    'Other',
  ];

  final String id;
  final String title;
  final String body;
  final String updatedAt;
  final String tag;
  final bool isPinned;

  SecretNote copyWith({
    String? id,
    String? title,
    String? body,
    String? updatedAt,
    String? tag,
    bool? isPinned,
  }) {
    return SecretNote(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      tag: tag ?? this.tag,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt,
    'tag': tag,
    'isPinned': isPinned,
  };

  factory SecretNote.fromMap(Map<String, dynamic> map) {
    final rawTag = (map['tag'] as String? ?? '').trim();
    return SecretNote(
      id: (map['id'] as String? ?? '').trim(),
      title: (map['title'] as String? ?? '').trim(),
      body: (map['body'] as String? ?? '').trim(),
      updatedAt: (map['updatedAt'] as String? ?? '').trim(),
      tag: rawTag.isEmpty ? 'Personal' : rawTag,
      isPinned: map['isPinned'] as bool? ?? false,
    );
  }
}

/// Stores sensitive notes encrypted via [FlutterSecureStorage] (Android Keystore).
///
/// Secret notes are intentionally excluded from plain JSON backups.
class SecretVaultService {
  static final SecretVaultService _instance = SecretVaultService._internal();
  factory SecretVaultService() => _instance;
  SecretVaultService._internal();

  static const String _vaultKey = 'planora_secret_vault_v1';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<SecretNote>> getNotes() async {
    final raw = await _storage.read(key: _vaultKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    return decodeNotes(raw);
  }

  Future<void> saveNote(SecretNote note) async {
    final current = List<SecretNote>.from(await getNotes());
    final index = current.indexWhere((n) => n.id == note.id);
    if (index == -1) {
      current.insert(0, note);
    } else {
      current[index] = note;
    }
    await _storage.write(
      key: _vaultKey,
      value: encodeNotes(sortNotes(current)),
    );
  }

  Future<void> deleteNote(String id) async {
    final current = List<SecretNote>.from(await getNotes());
    current.removeWhere((n) => n.id == id);
    await _storage.write(key: _vaultKey, value: encodeNotes(current));
  }

  Future<void> clearVault() async {
    await _storage.delete(key: _vaultKey);
  }

  static List<SecretNote> sortNotes(List<SecretNote> notes) {
    final sorted = List<SecretNote>.from(notes);
    sorted.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return sorted;
  }

  static String encodeNotes(List<SecretNote> notes) {
    return jsonEncode(notes.map((n) => n.toMap()).toList());
  }

  static List<SecretNote> decodeNotes(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    final list = decoded
        .whereType<Map>()
        .map((m) => SecretNote.fromMap(Map<String, dynamic>.from(m)))
        .where((n) => n.id.isNotEmpty)
        .toList();
    return sortNotes(list);
  }
}
