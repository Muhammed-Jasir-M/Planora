/// A completed Pomodoro / focus timer session persisted in SQLite.
class FocusSessionModel {
  const FocusSessionModel({
    this.id,
    this.taskId,
    required this.durationMinutes,
    this.sessionType = 'focus',
    required this.completedAt,
  });

  final int? id;
  final int? taskId;
  final int durationMinutes;
  final String sessionType; // 'focus', 'short_break', 'long_break'
  final String completedAt; // ISO-8601 timestamp

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'taskId': taskId,
      'durationMinutes': durationMinutes,
      'sessionType': sessionType,
      'completedAt': completedAt,
    };
  }

  factory FocusSessionModel.fromMap(Map<String, dynamic> map) {
    return FocusSessionModel(
      id: map['id'] as int?,
      taskId: map['taskId'] as int?,
      durationMinutes: (map['durationMinutes'] as int?) ?? 25,
      sessionType: (map['sessionType'] as String?) ?? 'focus',
      completedAt: (map['completedAt'] as String?) ?? '',
    );
  }
}
