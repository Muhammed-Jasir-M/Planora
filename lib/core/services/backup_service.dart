import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/services/vault_backup_crypto.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/repositories/task_repository.dart';
import 'package:share_plus/share_plus.dart';

class BackupException implements Exception {
  final String message;
  BackupException(this.message);

  @override
  String toString() => message;
}

class BackupService {
  static final BackupService _instance = BackupService._internal(
    TaskRepository(DBHelper.instance),
  );

  factory BackupService({TaskRepository? taskRepository}) {
    if (taskRepository == null) return _instance;
    return BackupService._internal(taskRepository);
  }

  BackupService._internal(this._taskRepository);

  final TaskRepository _taskRepository;
  static const int backupVersion = 4;

  static bool hasEncryptedVault(Map<String, dynamic> data) =>
      data['secret_vault_encrypted'] is Map;

  /// Validates the decoded JSON backup payload before any destructive database operation.
  static Map<String, List<Map<String, dynamic>>> validateBackupPayload(
    Map<String, dynamic> data,
  ) {
    if (data['appName'] != 'Planora') {
      throw BackupException(
        'Invalid backup file: unrecognized application format.',
      );
    }
    final rawCategories = data['categories'];
    final rawTasks = data['tasks'];
    if (rawCategories is! List || rawTasks is! List) {
      throw BackupException(
        'Invalid backup file: missing categories or tasks data.',
      );
    }

    List<Map<String, dynamic>> toMapList(dynamic raw, String field) {
      if (raw == null) return const [];
      if (raw is! List) {
        throw BackupException('Invalid backup file: malformed "$field" list.');
      }
      return raw.map((item) {
        if (item is! Map) {
          throw BackupException(
            'Invalid backup file: malformed entry in "$field".',
          );
        }
        return Map<String, dynamic>.from(item);
      }).toList();
    }

    return {
      'categories': toMapList(rawCategories, 'categories'),
      'tasks': toMapList(rawTasks, 'tasks'),
      'task_completions': toMapList(
        data['task_completions'],
        'task_completions',
      ),
      'subtasks': toMapList(data['subtasks'], 'subtasks'),
      'subtask_completions': toMapList(
        data['subtask_completions'],
        'subtask_completions',
      ),
      'focus_sessions': toMapList(data['focus_sessions'], 'focus_sessions'),
      'notes': toMapList(data['notes'], 'notes'),
      'checklists': toMapList(data['checklists'], 'checklists'),
      'checklist_items': toMapList(data['checklist_items'], 'checklist_items'),
    };
  }

  /// Serializes the current SQLite tables and non-sensitive user preferences
  /// as an indented JSON string. Shared by the share and save-to-file exports.
  Future<String> _buildBackupJson({String? vaultPassphrase}) async {
    final snapshot = await _taskRepository.exportBackupSnapshot();
    final box = GetStorage();
    final vaultNotes = await SecretVaultService().getNotes();
    Map<String, dynamic>? encryptedVault;
    if (vaultNotes.isNotEmpty &&
        vaultPassphrase != null &&
        vaultPassphrase.isNotEmpty) {
      encryptedVault = VaultBackupCrypto.encryptPayload(
        SecretVaultService.encodeNotes(vaultNotes),
        vaultPassphrase,
      );
    }

    final payload = {
      'appName': 'Planora',
      'version': backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'preferences': {
        if (UserService.hasUsername) 'username': UserService.username,
        'themeMode': box.read('themeMode') ?? 'system',
        'autoLockDelaySeconds': UserService.autoLockDelaySeconds,
        'onboardingCompleted': UserService.onboardingCompleted,
        'remindersEnabled': UserService.remindersEnabled,
        'backupReminderFrequency': UserService.backupReminderFrequency.name,
        if (UserService.lastBackupAt != null)
          'lastBackupAt': UserService.lastBackupAt!.toUtc().toIso8601String(),
      },
      'categories': snapshot['categories'],
      'tasks': snapshot['tasks'],
      'task_completions': snapshot['task_completions'],
      'subtasks': snapshot['subtasks'],
      'subtask_completions': snapshot['subtask_completions'],
      'focus_sessions': snapshot['focus_sessions'],
      'notes': snapshot['notes'],
      'checklists': snapshot['checklists'],
      'checklist_items': snapshot['checklist_items'],
      'secret_vault_encrypted': ?encryptedVault,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String _backupFileName() {
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    return 'planora_backup_$timestamp.json';
  }

  /// Exports SQLite database tables and non-sensitive user preferences as JSON
  /// through the system share sheet.
  Future<void> exportAndShareBackup({String? vaultPassphrase}) async {
    final jsonString = await _buildBackupJson(vaultPassphrase: vaultPassphrase);
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, _backupFileName()));
    await file.writeAsString(jsonString, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Planora Offline Backup (JSON)',
        text: 'Planora offline backup JSON file',
      ),
    );

    UserService.lastBackupAt = DateTime.now();
  }

  /// Opens the system save dialog and writes the JSON backup to the location
  /// the user picks. Returns the saved URI, or `null` when the user cancels.
  Future<Uri?> exportBackupToFile({String? vaultPassphrase}) async {
    final jsonString = await _buildBackupJson(vaultPassphrase: vaultPassphrase);
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Save Planora backup',
      fileName: _backupFileName(),
      bytes: Uint8List.fromList(utf8.encode(jsonString)),
      mimeType: 'application/json',
    );
    if (saved != null) {
      UserService.lastBackupAt = DateTime.now();
    }
    return saved;
  }

  /// Exports all tasks into a CSV file and shares it.
  Future<void> exportTasksToCsv() async {
    final snapshot = await _taskRepository.exportBackupSnapshot();
    final tasks = snapshot['tasks'] ?? const [];
    final categories = snapshot['categories'] ?? const [];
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
        'Recurrence Type',
        'Recurrence Days',
        'Recurrence End Date',
        'Priority',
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
        t['recurrenceEndDate'] ?? '',
        t['priority'] ?? 1,
      ]);
    }

    final csvString = Csv().encode(rows);
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .replaceAll('.', '-');
    final file = File(p.join(tempDir.path, 'planora_tasks_$timestamp.csv'));
    await file.writeAsString(csvString, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Planora Tasks Export',
        text: 'Planora tasks CSV export file',
      ),
    );
  }

  /// Reads and decodes a backup `.json` or legacy `.zip` file.
  Future<Map<String, dynamic>> readBackupFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Selected backup file not found.');
    }

    try {
      if (filePath.toLowerCase().endsWith('.json')) {
        final rawJson = await file.readAsString();
        final decoded = jsonDecode(rawJson);
        if (decoded is! Map<String, dynamic>) {
          throw BackupException('Invalid backup file: expected JSON object.');
        }
        return decoded;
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
        final decoded = jsonDecode(rawJson);
        if (decoded is! Map<String, dynamic>) {
          throw BackupException('Invalid backup file: expected JSON object.');
        }
        return decoded;
      }
    } on BackupException {
      rethrow;
    } catch (_) {
      throw BackupException('Could not parse the selected backup file.');
    }
  }

  /// Restores SQLite tables from a provided backup JSON file or legacy ZIP archive.
  Future<void> restoreFromBackupFile(
    String filePath, {
    String? vaultPassphrase,
  }) async {
    final data = await readBackupFile(filePath);
    await restoreFromBackupData(data, vaultPassphrase: vaultPassphrase);
  }

  /// Restores SQLite tables, preferences, and optional encrypted Secret Vault
  /// from an already-decoded backup map.
  Future<void> restoreFromBackupData(
    Map<String, dynamic> data, {
    String? vaultPassphrase,
  }) async {
    final validated = validateBackupPayload(data);

    List<SecretNote>? decryptedVaultNotes;
    final rawEncryptedVault = data['secret_vault_encrypted'];
    if (rawEncryptedVault != null) {
      if (rawEncryptedVault is! Map) {
        throw BackupException(
          'Invalid backup file: malformed encrypted Secret Vault data.',
        );
      }
      if (vaultPassphrase == null || vaultPassphrase.isEmpty) {
        throw BackupException(
          'A passphrase or PIN is required to decrypt Secret Vault notes.',
        );
      }
      try {
        final decryptedJson = VaultBackupCrypto.decryptPayload(
          Map<String, dynamic>.from(rawEncryptedVault),
          vaultPassphrase,
        );
        decryptedVaultNotes = SecretVaultService.decodeNotes(decryptedJson);
      } catch (_) {
        throw BackupException(
          'Incorrect passphrase or PIN for Secret Vault backup.',
        );
      }
    }

    await _taskRepository.restoreBackupSnapshot(
      categories: validated['categories']!,
      tasks: validated['tasks']!,
      taskCompletions: validated['task_completions']!,
      subtasks: validated['subtasks']!,
      subtaskCompletions: validated['subtask_completions']!,
      focusSessions: validated['focus_sessions'] ?? const [],
      notes: validated['notes'] ?? const [],
      checklists: validated['checklists'] ?? const [],
      checklistItems: validated['checklist_items'] ?? const [],
    );

    if (decryptedVaultNotes != null) {
      await SecretVaultService().replaceAllNotes(decryptedVaultNotes);
    }

    final rawPrefs = data['preferences'];
    if (rawPrefs is Map) {
      final box = GetStorage();
      final username = rawPrefs['username'];
      if (username is String && username.trim().isNotEmpty) {
        UserService.username = username.trim();
      }
      final themeMode = rawPrefs['themeMode'];
      if (themeMode is String &&
          (themeMode == 'light' ||
              themeMode == 'dark' ||
              themeMode == 'system')) {
        await box.write('themeMode', themeMode);
      }
      final delay = rawPrefs['autoLockDelaySeconds'];
      if (delay is int) {
        UserService.autoLockDelaySeconds = delay;
      }
      final onboarding = rawPrefs['onboardingCompleted'];
      if (onboarding is bool) {
        UserService.onboardingCompleted = onboarding;
      }
      final reminders = rawPrefs['remindersEnabled'];
      if (reminders is bool) {
        UserService.remindersEnabled = reminders;
      }
      final backupFrequency = rawPrefs['backupReminderFrequency'];
      if (backupFrequency is String) {
        UserService.backupReminderFrequency = BackupReminderFrequency.values
            .firstWhere(
              (value) => value.name == backupFrequency,
              orElse: () => UserService.backupReminderFrequency,
            );
      }
      final lastBackup = rawPrefs['lastBackupAt'];
      if (lastBackup is String) {
        final parsed = DateTime.tryParse(lastBackup);
        if (parsed != null) {
          UserService.lastBackupAt = parsed;
        }
      }
    }
  }
}
