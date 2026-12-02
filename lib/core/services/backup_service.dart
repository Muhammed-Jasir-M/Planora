import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupException implements Exception {
  final String message;
  BackupException(this.message);

  @override
  String toString() => message;
}

class BackupService {
  static const int backupVersion = 1;

  /// Exports SQLite database categories and tasks tables as a formatted JSON file and shares it.
  Future<void> exportAndShareBackup() async {
    final db = await DBHelper.instance.database;

    final categories = await db.query('categories');
    final tasks = await db.query('tasks');
    final taskCompletions = await db.query('task_completions');
    final subtasks = await db.query('subtasks');
    final subtaskCompletions = await db.query('subtask_completions');

    final payload = {
      'appName': 'Planora',
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'categories': categories,
      'tasks': tasks,
      'task_completions': taskCompletions,
      'subtasks': subtasks,
      'subtask_completions': subtaskCompletions,
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File(p.join(tempDir.path, 'planora_backup_$timestamp.json'));
    await file.writeAsString(jsonString, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Planora Offline Backup (JSON)',
      text: 'Planora offline backup JSON file',
    );
  }

  /// Exports all tasks into a CSV file and shares it.
  Future<void> exportTasksToCsv() async {
    final db = await DBHelper.instance.database;
    final tasks = await db.query('tasks');
    final categories = await db.query('categories');
    final catMap = {
      for (var c in categories) c['id'] as String: c['name'] as String,
    };

    final List<List<dynamic>> rows = [
      [
        'ID',
        'Title',
        'Note',
        'Date',
        'Start Time',
        'End Time',
        'Category',
        'Completed',
        'Completed At',
        'Recurrence',
        'Recurrence Days',
      ],
    ];

    for (final t in tasks) {
      final catId = t['categoryId'] as String?;
      rows.add([
        t['id'],
        t['title'],
        t['note'],
        t['date'],
        t['startTime'],
        t['endTime'],
        catMap[catId] ?? 'Uncategorized',
        t['isCompleted'] == 1 ? 'Yes' : 'No',
        t['completedAt'] ?? '',
        t['recurrenceType'] ?? 'none',
        t['recurrenceDays'] ?? '',
      ]);
    }

    final csvString = const ListToCsvConverter().convert(rows);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File(p.join(tempDir.path, 'planora_tasks_$timestamp.csv'));
    await file.writeAsString(csvString, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Planora Tasks Export',
      text: 'Planora tasks CSV export file',
    );
  }

  /// Restores SQLite tables from a provided backup JSON file or legacy ZIP archive.
  Future<void> restoreFromBackupFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Selected backup file not found.');
    }

    Map<String, dynamic> data;

    if (filePath.toLowerCase().endsWith('.json')) {
      final rawJson = await file.readAsString();
      data = jsonDecode(rawJson) as Map<String, dynamic>;
    } else {
      final bytes = await file.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      ArchiveFile? dataFile;
      for (final f in archive) {
        if (f.name == 'data.json') {
          dataFile = f;
          break;
        }
      }

      if (dataFile == null) {
        throw BackupException(
          'Invalid backup archive. Missing data.json file.',
        );
      }

      final rawJson = utf8.decode(dataFile.content as List<int>);
      data = jsonDecode(rawJson) as Map<String, dynamic>;
    }

    final categories =
        (data['categories'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        [];
    final tasks =
        (data['tasks'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final taskCompletions =
        (data['task_completions'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        [];
    final subtasks =
        (data['subtasks'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        [];
    final subtaskCompletions =
        (data['subtask_completions'] as List<dynamic>?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    final db = await DBHelper.instance.database;

    await db.transaction((txn) async {
      await txn.delete('subtask_completions');
      await txn.delete('subtasks');
      await txn.delete('task_completions');
      await txn.delete('tasks');
      await txn.delete('categories');

      for (final cat in categories) {
        await txn.insert('categories', cat);
      }

      for (final task in tasks) {
        final cleanTask = Map<String, dynamic>.from(task);
        cleanTask.putIfAbsent('recurrenceType', () => 'none');
        await txn.insert('tasks', cleanTask);
      }

      for (final comp in taskCompletions) {
        await txn.insert('task_completions', comp);
      }

      for (final sub in subtasks) {
        await txn.insert('subtasks', sub);
      }

      for (final subComp in subtaskCompletions) {
        await txn.insert('subtask_completions', subComp);
      }
    });
  }
}
