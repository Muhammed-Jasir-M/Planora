import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:dedo/data/datasources/local/db_helper.dart';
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

  /// Exports SQLite database categories and tasks tables as a data.json file inside a ZIP archive.
  Future<void> exportAndShareBackup() async {
    final db = await DBHelper.instance.database;

    final categories = await db.query('categories');
    final tasks = await db.query('tasks');

    final payload = {
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'categories': categories,
      'tasks': tasks,
    };

    final jsonBytes = utf8.encode(
      const JsonEncoder.withIndent('  ').convert(payload),
    );

    final archive = Archive();
    archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes.isEmpty) {
      throw BackupException('Could not create backup ZIP archive.');
    }

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File(p.join(tempDir.path, 'planora_backup_$timestamp.zip'));
    await file.writeAsBytes(zipBytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/zip')],
      subject: 'Planora Offline Backup',
      text: 'Planora offline backup ZIP archive file',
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

  /// Restores SQLite tables from a provided backup ZIP archive.
  Future<void> restoreFromBackupFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Selected backup file not found.');
    }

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
      throw BackupException('Invalid backup archive. Missing data.json file.');
    }

    final rawJson = utf8.decode(dataFile.content as List<int>);
    final Map<String, dynamic> data =
        jsonDecode(rawJson) as Map<String, dynamic>;

    final categories =
        (data['categories'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        [];
    final tasks =
        (data['tasks'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];

    final db = await DBHelper.instance.database;

    await db.transaction((txn) async {
      await txn.delete('tasks');
      await txn.delete('categories');

      for (final cat in categories) {
        await txn.insert('categories', cat);
      }

      for (final task in tasks) {
        await txn.insert('tasks', task);
      }
    });
  }
}
