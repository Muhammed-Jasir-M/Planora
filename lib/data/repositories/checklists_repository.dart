import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/checklist_item_model.dart';
import 'package:planora/data/models/checklist_model.dart';

/// Repository for reusable quick lists and their items.
///
/// This is the only layer that should access the `checklists` and
/// `checklist_items` tables.
class ChecklistsRepository {
  final DBHelper dbHelper;

  ChecklistsRepository(this.dbHelper);

  /// Loads every list with its items. Unchecked items come first so checked
  /// items sink to the bottom of each list.
  Future<List<ChecklistModel>> getAllChecklists() async {
    final db = await dbHelper.database;
    final listRows = await db.query(
      'checklists',
      orderBy: 'isPinned DESC, updatedAt DESC, id DESC',
    );
    if (listRows.isEmpty) return const [];

    final itemRows = await db.query(
      'checklist_items',
      orderBy: 'isChecked ASC, position ASC, id ASC',
    );
    final itemsByList = <int, List<ChecklistItemModel>>{};
    for (final row in itemRows) {
      final item = ChecklistItemModel.fromMap(row);
      final listId = item.checklistId;
      if (listId == null) continue;
      itemsByList.putIfAbsent(listId, () => <ChecklistItemModel>[]).add(item);
    }

    return listRows
        .map((row) {
          final checklist = ChecklistModel.fromMap(row);
          return checklist.copyWith(
            items: List<ChecklistItemModel>.unmodifiable(
              itemsByList[checklist.id] ?? const [],
            ),
          );
        })
        .toList(growable: false);
  }

  Future<int> insertChecklist(ChecklistModel checklist) async {
    final db = await dbHelper.database;
    final map = checklist.toMap()..remove('id');
    return db.insert('checklists', map);
  }

  Future<int> updateChecklist(ChecklistModel checklist) async {
    if (checklist.id == null) {
      throw ArgumentError('Cannot update a checklist without an id.');
    }
    final db = await dbHelper.database;
    return db.update(
      'checklists',
      checklist.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [checklist.id],
    );
  }

  /// Deletes a list and its items in one transaction.
  Future<void> deleteChecklist(int id) async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        'checklist_items',
        where: 'checklistId = ?',
        whereArgs: [id],
      );
      await txn.delete('checklists', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Removes every list and item in one transaction.
  Future<void> clearAllChecklists() async {
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete('checklist_items');
      await txn.delete('checklists');
    });
  }

  Future<int> insertItem(ChecklistItemModel item) async {
    if (item.checklistId == null) {
      throw ArgumentError('Cannot insert an item without a checklistId.');
    }
    final db = await dbHelper.database;
    final map = item.toMap()..remove('id');
    return db.insert('checklist_items', map);
  }

  Future<int> updateItem(ChecklistItemModel item) async {
    if (item.id == null) {
      throw ArgumentError('Cannot update an item without an id.');
    }
    final db = await dbHelper.database;
    return db.update(
      'checklist_items',
      item.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await dbHelper.database;
    return db.delete('checklist_items', where: 'id = ?', whereArgs: [id]);
  }

  /// Removes only the checked items so a list can be reused.
  Future<int> clearCheckedItems(int checklistId) async {
    final db = await dbHelper.database;
    return db.delete(
      'checklist_items',
      where: 'checklistId = ? AND isChecked = 1',
      whereArgs: [checklistId],
    );
  }

  /// Marks every item in a list as unchecked for the next use.
  Future<int> uncheckAllItems(int checklistId) async {
    final db = await dbHelper.database;
    return db.update(
      'checklist_items',
      {'isChecked': 0, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'checklistId = ?',
      whereArgs: [checklistId],
    );
  }

  /// Persists the reordered item positions inside a transaction.
  Future<void> reorderItems(List<int> orderedItemIds) async {
    if (orderedItemIds.isEmpty) return;
    final db = await dbHelper.database;
    await db.transaction((txn) async {
      for (var i = 0; i < orderedItemIds.length; i++) {
        await txn.update(
          'checklist_items',
          {'position': i},
          where: 'id = ?',
          whereArgs: [orderedItemIds[i]],
        );
      }
    });
  }
}
