class TaskModel {
  int? id;
  final String title;
  final String note;
  final String date;
  final String startTime;
  final String endTime;
  final int color;
  final int remind;
  final String repeat;
  bool isCompleted;
  final String? categoryId;
  String? completedAt;
  String? updatedAt;
  String? createdAt;

  TaskModel({
    this.id,
    required this.title,
    required this.note,
    this.date = '',
    this.startTime = '',
    this.endTime = '',
    required this.color,
    this.remind = 0,
    this.repeat = '',
    this.isCompleted = false,
    this.categoryId,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    String? note,
    String? date,
    String? startTime,
    String? endTime,
    int? color,
    int? remind,
    String? repeat,
    bool? isCompleted,
    String? categoryId,
    String? completedAt,
    String? createdAt,
    String? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      color: color ?? this.color,
      remind: remind ?? this.remind,
      repeat: repeat ?? this.repeat,
      isCompleted: isCompleted ?? this.isCompleted,
      categoryId: categoryId ?? this.categoryId,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'note': note,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'color': color,
      'remind': remind,
      'repeat': repeat,
      'isCompleted': isCompleted ? 1 : 0,
      'categoryId': categoryId,
      'completedAt': completedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      note: map['note'],
      date: map['date'],
      startTime: map['startTime'],
      endTime: map['endTime'],
      color: map['color'],
      remind: map['remind'],
      repeat: map['repeat'],
      isCompleted: map['isCompleted'] == 1,
      categoryId: map['categoryId'],
      completedAt: map['completedAt'] ?? '',
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }
}
