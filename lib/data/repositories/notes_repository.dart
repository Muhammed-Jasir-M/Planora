import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/note_model.dart';

/// Repository for managing notes in SQLite.
///
/// This is the only layer that should access the `notes` table.
class NotesRepository {
  final DBHelper dbHelper;

  NotesRepository(this.dbHelper);

  Future<List<NoteModel>> getAllNotes() async {
    final db = await dbHelper.database;
    final results = await db.query(
      'notes',
      orderBy: 'isPinned DESC, updatedAt DESC, id DESC',
    );
    return results.map(NoteModel.fromMap).toList();
  }

  Future<int> insertNote(NoteModel note) async {
    final db = await dbHelper.database;
    final map = note.toMap()..remove('id');
    return db.insert('notes', map);
  }

  Future<int> updateNote(NoteModel note) async {
    if (note.id == null) {
      throw ArgumentError('Cannot update a note without an id.');
    }
    final db = await dbHelper.database;
    return db.update(
      'notes',
      note.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await dbHelper.database;
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearAllNotes() async {
    final db = await dbHelper.database;
    return db.delete('notes');
  }
}
