/// A data model representing a category, typically used for organizing tasks or items.
/// Stores an [id], a [name], and a [color] (stored as an int).
class CategoryModel {
  final String id; // Unique identifier for the category.
  final String name; // Display name of the category.
  final int
  color; // Color code associated with the category (stored as ARGB int).
  final int iconIndex; // Index of the selected icon in a predefined list.

  /// Creates a [CategoryModel] with required [id], [name], [color] and optional [iconIndex].
  const CategoryModel({
    required this.id,
    required this.name,
    required this.color,
    this.iconIndex = 0,
  });

  /// Converts the [CategoryModel] into a map, typically used for storing in databases or serialization.
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'color': color, 'iconIndex': iconIndex};
  }

  /// Creates a [CategoryModel] instance from a map, useful when reading from databases or APIs.
  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      iconIndex: map['iconIndex'] ?? 0,
    );
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    int? color,
    int? iconIndex,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      iconIndex: iconIndex ?? this.iconIndex,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          color == other.color &&
          iconIndex == other.iconIndex;

  @override
  int get hashCode => Object.hash(id, name, color, iconIndex);
}
