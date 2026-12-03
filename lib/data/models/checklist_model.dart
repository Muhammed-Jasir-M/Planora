import 'package:equatable/equatable.dart';
import 'package:planora/data/models/checklist_item_model.dart';

/// A reusable shopping / quick checklist.
///
/// [items] is a transient, read-only projection loaded by the repository; it is
/// never written by [toMap]. The `checklists` table stores only list metadata.
class ChecklistModel extends Equatable {
  /// Default cyan accent used when a list has no chosen color.
  static const int defaultColor = 0xFF00B2E7;

  final int? id;
  final String title;
  final String note;
  final int color;
  final String? categoryId;
  final bool isPinned;
  final String createdAt;
  final String updatedAt;
  final List<ChecklistItemModel> items;

  const ChecklistModel({
    this.id,
    required this.title,
    this.note = '',
    required this.color,
    this.categoryId,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  int get totalCount => items.length;

  int get checkedCount => items.where((item) => item.isChecked).length;

  bool get isComplete => items.isNotEmpty && checkedCount == totalCount;

  double get progress => items.isEmpty ? 0 : checkedCount / totalCount;

  ChecklistModel copyWith({
    Object? id = _sentinel,
    String? title,
    String? note,
    int? color,
    Object? categoryId = _sentinel,
    bool? isPinned,
    String? createdAt,
    String? updatedAt,
    List<ChecklistItemModel>? items,
  }) {
    return ChecklistModel(
      id: id == _sentinel ? this.id : id as int?,
      title: title ?? this.title,
      note: note ?? this.note,
      color: color ?? this.color,
      categoryId: categoryId == _sentinel
          ? this.categoryId
          : categoryId as String?,
      isPinned: isPinned ?? this.isPinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'color': color,
      'categoryId': categoryId,
      'isPinned': isPinned ? 1 : 0,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory ChecklistModel.fromMap(Map<String, dynamic> map) {
    return ChecklistModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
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
    note,
    color,
    categoryId,
    isPinned,
    createdAt,
    updatedAt,
    items,
  ];

  static const Object _sentinel = Object();
}
