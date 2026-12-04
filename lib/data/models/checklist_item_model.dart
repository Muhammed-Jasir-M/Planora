import 'package:equatable/equatable.dart';

/// A single item inside a reusable [ChecklistModel] list.
///
/// Items are local-first records stored in SQLite. Checked state is persisted
/// so a list can be reused later with "Clear checked" or "Uncheck all".
class ChecklistItemModel extends Equatable {
  static const List<String> commonUnits = [
    '',
    'pcs',
    'kg',
    'g',
    'L',
    'ml',
    'pkt',
    'box',
    'dozen',
  ];

  static const List<String> commonGroups = [
    'Vegetables',
    'Fruits',
    'Dairy',
    'Snacks',
    'Bakery',
    'Pantry',
  ];

  final int? id;
  final int? checklistId;
  final String title;
  final double quantity;
  final String unit;
  final String groupName;
  final String? categoryId;
  final bool isChecked;
  final int position;
  final String createdAt;
  final String updatedAt;

  const ChecklistItemModel({
    this.id,
    required this.checklistId,
    required this.title,
    this.quantity = 1.0,
    this.unit = '',
    this.groupName = '',
    this.categoryId,
    this.isChecked = false,
    this.position = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Clean display string for quantity and unit (e.g. `1.5 kg`, `2 L`, `×3`, or `''`).
  String get formattedQuantity {
    final cleanQty = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    if (unit.trim().isNotEmpty) {
      return '$cleanQty ${unit.trim()}';
    }
    if (quantity != 1.0) {
      return '×$cleanQty';
    }
    return '';
  }

  ChecklistItemModel copyWith({
    Object? id = _sentinel,
    Object? checklistId = _sentinel,
    String? title,
    double? quantity,
    String? unit,
    String? groupName,
    Object? categoryId = _sentinel,
    bool? isChecked,
    int? position,
    String? createdAt,
    String? updatedAt,
  }) {
    return ChecklistItemModel(
      id: id == _sentinel ? this.id : id as int?,
      checklistId: checklistId == _sentinel
          ? this.checklistId
          : checklistId as int?,
      title: title ?? this.title,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      groupName: groupName ?? this.groupName,
      categoryId: categoryId == _sentinel
          ? this.categoryId
          : categoryId as String?,
      isChecked: isChecked ?? this.isChecked,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'checklistId': checklistId,
      'title': title,
      'quantity': quantity,
      'unit': unit,
      'groupName': groupName,
      'categoryId': categoryId,
      'isChecked': isChecked ? 1 : 0,
      'position': position,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory ChecklistItemModel.fromMap(Map<String, dynamic> map) {
    return ChecklistItemModel(
      id: map['id'] as int?,
      checklistId: map['checklistId'] as int?,
      title: (map['title'] as String?) ?? '',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: (map['unit'] as String?) ?? '',
      groupName: (map['groupName'] as String?) ?? '',
      categoryId: map['categoryId'] as String?,
      isChecked: (map['isChecked'] as int? ?? 0) == 1,
      position: (map['position'] as int?) ?? 0,
      createdAt: (map['createdAt'] as String?) ?? '',
      updatedAt: (map['updatedAt'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => [
    id,
    checklistId,
    title,
    quantity,
    unit,
    groupName,
    categoryId,
    isChecked,
    position,
    createdAt,
    updatedAt,
  ];

  static const Object _sentinel = Object();
}
