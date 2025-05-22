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
