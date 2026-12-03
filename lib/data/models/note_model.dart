import 'package:equatable/equatable.dart';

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
  final String createdAt;
  final String updatedAt;

  const NoteModel({
    this.id,
    required this.title,
    required this.body,
    required this.color,
    this.categoryId,
    required this.isPinned,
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
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      color: (map['color'] as int?) ?? defaultColor,
      categoryId: map['categoryId'] as String?,
      isPinned: (map['isPinned'] as int? ?? 0) == 1,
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
    createdAt,
    updatedAt,
  ];

  static const Object _sentinel = Object();
}
