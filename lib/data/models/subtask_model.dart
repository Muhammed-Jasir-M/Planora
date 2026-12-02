/// A data model representing a nested subtask / checklist item belonging to a parent task.
class SubtaskModel {
  final int? id;
  final int? taskId;
  final String title;
  final bool isCompleted;
  final int sortOrder;

  const SubtaskModel({
    this.id,
    this.taskId,
    required this.title,
    this.isCompleted = false,
    this.sortOrder = 0,
  });

  SubtaskModel copyWith({
    int? id,
    int? taskId,
    String? title,
    bool? isCompleted,
    int? sortOrder,
  }) {
    return SubtaskModel(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'title': title,
      'isCompleted': isCompleted ? 1 : 0,
      'sortOrder': sortOrder,
    };
  }

  factory SubtaskModel.fromMap(Map<String, dynamic> map) {
    return SubtaskModel(
      id: map['id'] as int?,
      taskId: map['taskId'] as int?,
      title: (map['title'] ?? '') as String,
      isCompleted: map['isCompleted'] == 1,
      sortOrder: (map['sortOrder'] as int?) ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtaskModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          taskId == other.taskId &&
          title == other.title &&
          isCompleted == other.isCompleted &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => Object.hash(id, taskId, title, isCompleted, sortOrder);
}
