import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/focus_session_model.dart';

/// Repository for recording and querying completed Pomodoro / focus sessions.
class FocusRepository {
  FocusRepository(this.dbHelper);

  final DBHelper dbHelper;

  Future<int> insertSession(FocusSessionModel session) async {
    final db = await dbHelper.database;
    return await db.insert('focus_sessions', session.toMap());
  }

  Future<List<FocusSessionModel>> getFocusSessions({DateTime? since}) async {
    final db = await dbHelper.database;
    final rows =
        since == null
            ? await db.query(
              'focus_sessions',
              where: "sessionType = 'focus'",
              orderBy: 'completedAt DESC',
            )
            : await db.query(
              'focus_sessions',
              where: "sessionType = 'focus' AND completedAt >= ?",
              whereArgs: [since.toIso8601String()],
              orderBy: 'completedAt DESC',
            );
    return rows.map(FocusSessionModel.fromMap).toList();
  }
}
