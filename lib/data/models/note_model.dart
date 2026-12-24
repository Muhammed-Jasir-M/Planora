import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Supported media attachment types for a [NoteModel].
enum NoteAttachmentType {
  image('image'),
  drawing('drawing'),
  audio('audio');

  const NoteAttachmentType(this.value);
  final String value;

  static NoteAttachmentType fromValue(String raw) {
    return NoteAttachmentType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => NoteAttachmentType.image,
    );
  }
}

/// Local file attachment (image, drawing PNG, or audio clip) linked to a note.
class NoteAttachment extends Equatable {
  const NoteAttachment({
    required this.id,
    required this.type,
    required this.path,
    required this.createdAt,
    this.durationMs,
  });

  final String id;
  final NoteAttachmentType type;
  final String path;
  final String createdAt;
  final int? durationMs;

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.value,
    'path': path,
    'createdAt': createdAt,
    if (durationMs != null) 'durationMs': durationMs,
  };

  factory NoteAttachment.fromMap(Map<String, dynamic> map) {
    return NoteAttachment(
      id: (map['id'] as String?) ?? '',
      type: NoteAttachmentType.fromValue((map['type'] as String?) ?? 'image'),
      path: (map['path'] as String?) ?? '',
      createdAt: (map['createdAt'] as String?) ?? '',
      durationMs: map['durationMs'] as int?,
    );
  }

  static List<NoteAttachment> decodeList(dynamic raw) {
    if (raw == null) return const [];
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => NoteAttachment.fromMap(Map<String, dynamic>.from(e)))
          .where((a) => a.path.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<NoteAttachment> items) {
    return jsonEncode(items.map((e) => e.toMap()).toList());
  }

  @override
  List<Object?> get props => [id, type, path, createdAt, durationMs];
}

/// A data model representing a user note.
///
/// Notes are local-first records stored in SQLite. [categoryId] is an optional
/// reference to an existing task category used as a tag.
class NoteModel extends Equatable {
  /// Default cyan accent used when a backup omits a note color.
  static const int defaultColor = 0xFF00B2E7;

  final int? id;
  final String title;
  final String body;
  final int color;
  final String? categoryId;
  final bool isPinned;
  final List<NoteAttachment> attachments;
  final String? dailyDate;
  final String createdAt;
  final String updatedAt;

  const NoteModel({
    this.id,
    required this.title,
    required this.body,
    required this.color,
    this.categoryId,
    required this.isPinned,
    this.attachments = const [],
    this.dailyDate,
    required this.createdAt,
    required this.updatedAt,
  });

  NoteModel copyWith({
    Object? id = _sentinel,
    String? title,
    String? body,
    int? color,
    Object? categoryId = _sentinel,
    bool? isPinned,
    List<NoteAttachment>? attachments,
    Object? dailyDate = _sentinel,
    String? createdAt,
    String? updatedAt,
  }) {
    return NoteModel(
      id: id == _sentinel ? this.id : id as int?,
      title: title ?? this.title,
      body: body ?? this.body,
      color: color ?? this.color,
      categoryId: categoryId == _sentinel
          ? this.categoryId
          : categoryId as String?,
      isPinned: isPinned ?? this.isPinned,
      attachments: attachments ?? this.attachments,
      dailyDate: dailyDate == _sentinel ? this.dailyDate : dailyDate as String?,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'color': color,
      'categoryId': categoryId,
      'isPinned': isPinned ? 1 : 0,
      'attachments': NoteAttachment.encodeList(attachments),
      'dailyDate': dailyDate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    final rawDaily = (map['dailyDate'] as String?)?.trim();
    return NoteModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      color: (map['color'] as int?) ?? defaultColor,
      categoryId: map['categoryId'] as String?,
      isPinned: (map['isPinned'] as int? ?? 0) == 1,
      attachments: NoteAttachment.decodeList(map['attachments']),
      dailyDate: (rawDaily == null || rawDaily.isEmpty) ? null : rawDaily,
      createdAt: (map['createdAt'] as String?) ?? '',
      updatedAt: (map['updatedAt'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    color,
    categoryId,
    isPinned,
    attachments,
    dailyDate,
    createdAt,
    updatedAt,
  ];

  static const Object _sentinel = Object();
}
