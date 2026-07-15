import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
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

    // Query categories and tasks entries
    final categories = await db.query('categories');
    final tasks = await db.query('tasks');

    final payload = {
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'categories': categories,
      'tasks': tasks,
    };

    final jsonBytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(payload));

    final archive = Archive();
    archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes.isEmpty) {
      throw BackupException('Could not create backup ZIP archive.');
    }

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').replaceAll('.', '-');
    final file = File(p.join(tempDir.path, 'dedo_backup_$timestamp.zip'));
    await file.writeAsBytes(zipBytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/zip')],
      subject: 'Dedo Offline Backup',
      text: 'Dedo offline backup ZIP archive file',
    );
  }

  /// Restores SQLite tables from a provided backup ZIP archive.
  Future<void> restoreFromBackupFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Backup file not found.');
    }

    final bytes = await file.readAsBytes();
    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw BackupException('Invalid ZIP archive backup file.');
    }

    final dataFile = archive.findFile('data.json');
    if (dataFile == null) {
      throw BackupException('Backup ZIP is missing data.json.');
    }

    final decoded = jsonDecode(utf8.decode(dataFile.content));
    if (decoded is! Map<String, dynamic>) {
      throw BackupException('Invalid backup payload format.');
    }

    final version = decoded['version'];
    if (version is! int || version > backupVersion) {
      throw BackupException('Unsupported backup version.');
    }

    final categoriesJson = decoded['categories'];
    final tasksJson = decoded['tasks'];

    if (categoriesJson is! List || tasksJson is! List) {
      throw BackupException('Backup file is missing required database tables.');
    }

    final db = await DBHelper.instance.database;

    // Run restoration in a single transaction block for atomic operations
    await db.transaction((txn) async {
      await txn.delete('tasks');
      await txn.delete('categories');

      for (final item in categoriesJson) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          await txn.insert('categories', map);
        }
      }

      for (final item in tasksJson) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          await txn.insert('tasks', map);
        }
      }
    });
  }
}
