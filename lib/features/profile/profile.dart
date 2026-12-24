import 'package:flutter/foundation.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/backup_service.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/onboarding/onboarding_screen.dart';
import 'package:planora/features/profile/widgets/about_section.dart';
import 'package:planora/features/profile/widgets/app_updates_section.dart';
import 'package:planora/features/profile/widgets/auto_lock_delay_sheet.dart';
import 'package:planora/features/profile/widgets/backup_reminder_sheet.dart';
import 'package:planora/features/profile/widgets/pin_entry_sheet.dart';
import 'package:planora/features/profile/widgets/profile_header.dart';
import 'package:planora/features/profile/widgets/settings_section.dart';
import 'package:planora/core/services/permission_handler.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onRefreshNotes,
    required this.onClearNotes,
    required this.onRefreshChecklists,
    required this.onClearChecklists,
  });

  final VoidCallback onRefreshNotes;
  final VoidCallback onClearNotes;
  final VoidCallback onRefreshChecklists;
  final VoidCallback onClearChecklists;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final LockService _lockService = LockService();
  late final BackupService _backupService = BackupService();

  late ThemeMode _selectedThemeMode;
  late bool _lockEnabled;
  late bool _vaultLockEnabled;
  late bool _biometricEnabled;
  late int _autoLockDelaySeconds;
  late bool _remindersEnabled;
  late BackupReminderFrequency _backupReminderFrequency;
  late bool _isBackupDue;
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _selectedThemeMode = context.read<ThemeBloc>().state;
    _lockEnabled = UserService.lockEnabled;
    _vaultLockEnabled = UserService.vaultLockEnabled;
    _biometricEnabled = UserService.biometricEnabled;
    _autoLockDelaySeconds = UserService.autoLockDelaySeconds;
    _remindersEnabled = UserService.remindersEnabled;
    _backupReminderFrequency = UserService.backupReminderFrequency;
    _isBackupDue = UserService.isBackupDue;
    _canUseBiometrics = _lockService.cachedCanUseBiometrics ?? false;
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final supported = await _lockService.canUseBiometrics();
    if (mounted && supported != _canUseBiometrics) {
      setState(() => _canUseBiometrics = supported);
    }
  }

  Future<void> _pickAutoLockDelay() async {
    if (!_lockEnabled) return;
    final seconds = await showAutoLockDelaySheet(
      context,
      currentSeconds: _autoLockDelaySeconds,
    );
    if (seconds == null || !mounted) return;
    setState(() {
      _autoLockDelaySeconds = seconds;
      UserService.autoLockDelaySeconds = seconds;
    });
  }

  Future<void> _toggleReminders(bool enabled) async {
    setState(() => _remindersEnabled = enabled);
    UserService.remindersEnabled = enabled;

    if (enabled) {
      // Re-enabling reschedules every pending task under the new preference.
      context.read<TaskBloc>().add(ResyncTaskNotifications());
      return;
    }

    await NotificationService().cancelAllNotifications();
    if (!mounted) return;
    DHelperFunctions.showSnackBar(
      title: 'Reminders Off',
      message: 'Scheduled task notifications were cancelled.',
      icon: Icons.notifications_off_outlined,
      context: context,
      bgColor: DColors.warmAmber,
    );
  }

  Future<void> _pickBackupReminder() async {
    final frequency = await showBackupReminderSheet(
      context,
      currentFrequency: _backupReminderFrequency,
    );
    if (frequency == null || !mounted) return;

    UserService.backupReminderFrequency = frequency;
    if (frequency != BackupReminderFrequency.off) {
      await AppPermissions.requestNotificationPermissions();
    }
    await NotificationService().scheduleBackupReminder();
    if (!mounted) return;

    setState(() {
      _backupReminderFrequency = frequency;
      _isBackupDue = UserService.isBackupDue;
    });
  }

  Future<void> _backupNow() async {
    await _exportBackup();
    if (mounted) {
      setState(() => _isBackupDue = UserService.isBackupDue);
    }
  }

  Future<void> _sendTestNotification() async {
    final granted = await AppPermissions.requestNotificationPermissions();
    if (!granted) {
      if (!mounted) return;
      DHelperFunctions.showSnackBar(
        title: 'Permission Needed',
        message: 'Enable notification permission in system settings.',
        icon: Icons.notifications_off_outlined,
        context: context,
        bgColor: DColors.terracotta,
      );
      return;
    }
    await NotificationService().showImmediateNotification(
      id: 999901,
      title: 'Planora Test Notification',
      body: 'Notifications are working on this device.',
    );
  }

  Future<void> _createPinCode() async {
    final hasPin = await _lockService.hasPin();
    if (!mounted) return;
    if (!hasPin) {
      final created = await DPinEntrySheet.show(
        context,
        mode: DPinEntryMode.setup,
        onCompleted: (pin) => _lockService.setPin(pin),
      );
      if (created != true || !mounted) return;
    }

    setState(() {
      _lockEnabled = true;
      UserService.lockEnabled = true;
    });
    DHelperFunctions.showSnackBar(
      title: 'App Lock Enabled',
      message: hasPin
          ? 'App lock enabled using your existing PIN.'
          : 'PIN passcode set up successfully.',
      icon: Icons.check_circle,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  Future<void> _enableVaultLock() async {
    final hasPin = await _lockService.hasPin();
    if (!mounted) return;
    if (!hasPin) {
      final created = await DPinEntrySheet.show(
        context,
        mode: DPinEntryMode.setup,
        onCompleted: (pin) => _lockService.setPin(pin),
      );
      if (created != true || !mounted) return;
    }

    setState(() {
      _vaultLockEnabled = true;
      UserService.vaultLockEnabled = true;
    });
    DHelperFunctions.showSnackBar(
      title: 'Vault Lock Enabled',
      message: hasPin
          ? 'Secret Vault lock enabled using your existing PIN.'
          : 'PIN passcode set up for Secret Vault.',
      icon: Icons.check_circle,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  Future<void> _disableVaultLock() async {
    final verified = await DPinEntrySheet.show(
      context,
      mode: DPinEntryMode.verify,
      verifyPin: _lockService.verifyPin,
      verifyTitle: 'Enter PIN to disable vault lock',
      verifySubtitle: 'Your PIN is required to turn off Secret Vault lock',
    );
    if (verified != true || !mounted) return;

    if (!_lockEnabled) {
      try {
        await _lockService.clearPin();
      } on LockException catch (e) {
        if (!mounted) return;
        DHelperFunctions.showSnackBar(
          title: 'Could not disable vault lock',
          message: e.message,
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
        return;
      }
    }
    if (!mounted) return;

    setState(() {
      _vaultLockEnabled = false;
      UserService.vaultLockEnabled = false;
      if (!_lockEnabled) {
        _biometricEnabled = false;
        UserService.biometricEnabled = false;
      }
    });
    DHelperFunctions.showSnackBar(
      title: 'Vault Lock Disabled',
      message: 'Secret Vault lock has been turned off.',
      icon: Icons.info_outline,
      context: context,
      bgColor: DColors.warmAmber,
    );
  }

  Future<void> _changePinCode() async {
    if (!_lockEnabled && !_vaultLockEnabled) return;

    final verified = await DPinEntrySheet.show(
      context,
      mode: DPinEntryMode.verify,
      verifyPin: _lockService.verifyPin,
      verifyTitle: 'Enter current PIN',
      verifySubtitle: 'Verify your identity before changing your PIN',
    );
    if (verified != true || !mounted) return;

    final changed = await DPinEntrySheet.show(
      context,
      mode: DPinEntryMode.setup,
      onCompleted: (pin) => _lockService.setPin(pin),
    );
    if (changed != true || !mounted) return;

    DHelperFunctions.showSnackBar(
      title: 'PIN Updated',
      message: 'Your unlock PIN has been changed.',
      icon: Icons.check_circle,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  Future<void> _disablePinCode() async {
    final verified = await DPinEntrySheet.show(
      context,
      mode: DPinEntryMode.verify,
      verifyPin: _lockService.verifyPin,
      verifyTitle: 'Enter PIN to disable lock',
      verifySubtitle: 'Your PIN is required to turn off app lock',
    );
    if (verified != true || !mounted) return;

    if (!_vaultLockEnabled) {
      try {
        await _lockService.clearPin();
      } on LockException catch (e) {
        if (!mounted) return;
        DHelperFunctions.showSnackBar(
          title: 'Could not disable lock',
          message: e.message,
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
        return;
      }
    }
    if (!mounted) return;

    setState(() {
      _lockEnabled = false;
      UserService.lockEnabled = false;
      if (!_vaultLockEnabled) {
        _biometricEnabled = false;
        UserService.biometricEnabled = false;
      }
    });
    DHelperFunctions.showSnackBar(
      title: 'App Lock Disabled',
      message: _vaultLockEnabled
          ? 'App lock disabled. Secret Vault lock remains active.'
          : 'Passcode lock has been removed.',
      icon: Icons.info_outline,
      context: context,
      bgColor: DColors.warmAmber,
    );
  }

  Future<String?> _promptVaultBackupPassphrase({
    required bool isRestore,
  }) async {
    final hasPin = await _lockService.hasPin();
    if (!mounted) return null;

    final result = await showAppSheet<String?>(
      context: context,
      builder: (_) =>
          _VaultBackupPassphraseSheet(isRestore: isRestore, hasPin: hasPin),
    );

    if (result == null || !mounted) return null;
    if (result == '__USE_APP_PIN__') {
      String? verifiedPin;
      final ok = await DPinEntrySheet.show(
        context,
        mode: DPinEntryMode.verify,
        verifyPin: (pin) async {
          final valid = await _lockService.verifyPin(pin);
          if (valid) verifiedPin = pin;
          return valid;
        },
        verifyTitle: 'Confirm App PIN',
        verifySubtitle: 'Used to encrypt Secret Vault items in your backup',
      );
      if (ok == true && verifiedPin != null) return verifiedPin;
      return null;
    }
    return result;
  }

  Future<String?> _resolveExportVaultPassphrase() async {
    final vaultNotes = await SecretVaultService().getNotes();
    if (vaultNotes.isEmpty) return '';
    return _promptVaultBackupPassphrase(isRestore: false);
  }

  Future<void> _exportBackup() async {
    try {
      final passphrase = await _resolveExportVaultPassphrase();
      if (passphrase == null) return;
      await _backupService.exportAndShareBackup(
        vaultPassphrase: passphrase.isEmpty ? null : passphrase,
      );
      if (mounted) {
        setState(() => _isBackupDue = UserService.isBackupDue);
      }
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Backup Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  Future<void> _exportBackupToFile() async {
    try {
      final passphrase = await _resolveExportVaultPassphrase();
      if (passphrase == null) return;
      final saved = await _backupService.exportBackupToFile(
        vaultPassphrase: passphrase.isEmpty ? null : passphrase,
      );
      if (saved == null || !mounted) return;
      setState(() => _isBackupDue = UserService.isBackupDue);
      DHelperFunctions.showSnackBar(
        title: 'Backup Saved',
        message: 'Your backup file was written to the selected location.',
        icon: Icons.check_circle_outline,
        context: context,
        bgColor: DColors.forestSage,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Backup Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  Future<void> _exportCsv() async {
    try {
      await _backupService.exportTasksToCsv();
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Export Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  Future<void> _importBackup() async {
    try {
      final result = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json', 'zip'],
      );
      if (result == null || result.path == null) return;

      final filePath = result.path!;
      final data = await _backupService.readBackupFile(filePath);
      BackupService.validateBackupPayload(data);

      if (!mounted) return;
      final confirm = await DConfirmDialog.show(
        context: context,
        title: 'Restore Database Backup?',
        message: BackupService.hasEncryptedVault(data)
            ? 'This will replace all current tasks, categories, notes, quick lists, and Secret Vault items with the backup data.'
            : 'This will replace all current tasks, categories, notes, and quick lists with the backup data.',
        confirmLabel: 'Restore',
        isDestructive: true,
        icon: Icons.restore_page_rounded,
      );

      if (confirm != true) return;

      String? vaultPassphrase;
      if (BackupService.hasEncryptedVault(data)) {
        vaultPassphrase = await _promptVaultBackupPassphrase(isRestore: true);
        if (vaultPassphrase == null) return;
      }

      await _backupService.restoreFromBackupData(
        data,
        vaultPassphrase: vaultPassphrase,
      );

      if (mounted) {
        final taskBloc = context.read<TaskBloc>();
        taskBloc.add(RefreshAllData());
        taskBloc.add(ResyncTaskNotifications());
        context.read<CategoryBloc>().add(LoadCategories());
        widget.onRefreshNotes();
        widget.onRefreshChecklists();
        final restoredTheme = GetStorage().read('themeMode');
        if (restoredTheme is String) {
          final mode = restoredTheme == 'light'
              ? ThemeMode.light
              : restoredTheme == 'dark'
              ? ThemeMode.dark
              : ThemeMode.system;
          context.read<ThemeBloc>().add(ThemeChangedEvent(mode));
        }
        setState(() {
          _remindersEnabled = UserService.remindersEnabled;
          _backupReminderFrequency = UserService.backupReminderFrequency;
          _isBackupDue = UserService.isBackupDue;
        });
        await NotificationService().scheduleBackupReminder();
        if (!mounted) return;
        DHelperFunctions.showSnackBar(
          title: 'Restore Complete',
          message: 'Database has been restored successfully.',
          icon: Icons.check_circle,
          context: context,
          bgColor: DColors.forestSage,
        );
      }
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Restore Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  Future<void> _resetAllData() async {
    final taskBloc = context.read<TaskBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final themeBloc = context.read<ThemeBloc>();
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Reset All Data?',
      message: 'This will erase all tasks, categories, notes, quick lists, app lock PIN, and onboarding settings. The app will return to initial state.',
      confirmLabel: 'Reset',
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );

    if (confirm != true) return;

    try {
      taskBloc.add(const ClearTasks(completedOnly: false));
      categoryBloc.add(ClearAllCategories());
      widget.onClearNotes();
      widget.onClearChecklists();
      themeBloc.add(const ThemeChangedEvent(ThemeMode.system));
      await _lockService.clearPin();
      await SecretVaultService().clearVault();
      final box = GetStorage();
      await box.erase();
      await NotificationService().cancelAllNotifications(
        keepBackupReminder: false,
      );

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Reset Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  Future<void> _openClearDataDialog() async {
    final taskState = context.read<TaskBloc>().state;
    final tasks = taskState is TaskDataLoaded
        ? taskState.tasks
        : taskState is TaskSuccess
        ? taskState.tasks
        : const [];
    final totalTasksCount = tasks.length;
    final completedTasksCount = tasks.where((t) => t.isCompleted).length;

    final catState = context.read<CategoryBloc>().state;
    final categoriesCount = catState is CategoryLoaded
        ? catState.categories.length
        : catState is CategorySuccess
        ? catState.categories.length
        : 0;

    final notesState = context.read<NotesBloc>().state;
    final notesCount = notesState is NotesLoaded
        ? notesState.notes.length
        : notesState is NotesSuccess
        ? notesState.notes.length
        : 0;

    final checklistsState = context.read<ChecklistsBloc>().state;
    final checklistsCount = checklistsState is ChecklistsLoaded
        ? checklistsState.checklists.length
        : checklistsState is ChecklistsSuccess
        ? checklistsState.checklists.length
        : 0;

    bool clearCompleted = false;
    bool clearAllTasks = false;
    bool clearCategories = false;
    bool clearNotes = false;
    bool clearChecklists = false;

    await showAppSheet<void>(
      context: context,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasSelection =
                clearCompleted ||
                clearAllTasks ||
                clearCategories ||
                clearNotes ||
                clearChecklists;

            return DSheetBody(
              title: 'Clear Data',
              subtitle: 'Select the specific areas of data you wish to delete',
              icon: Icons.delete_sweep_outlined,
              accentColor: DColors.terracotta,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ClearDataOptionTile(
                    icon: Icons.task_alt_rounded,
                    iconColor: DColors.terracotta,
                    title: 'Completed tasks',
                    subtitle: '$completedTasksCount completed tasks',
                    value: clearCompleted,
                    enabled: !clearAllTasks,
                    onChanged: (val) =>
                        setModalState(() => clearCompleted = val ?? false),
                  ),
                  _ClearDataOptionTile(
                    icon: Icons.checklist_rtl_rounded,
                    iconColor: DColors.warmAmber,
                    title: 'All tasks',
                    subtitle: '$totalTasksCount tasks recorded',
                    value: clearAllTasks,
                    onChanged: (val) {
                      setModalState(() {
                        clearAllTasks = val ?? false;
                        if (clearAllTasks) clearCompleted = true;
                      });
                    },
                  ),
                  _ClearDataOptionTile(
                    icon: Icons.category_outlined,
                    iconColor: DColors.indigoAccent,
                    title: 'Custom categories',
                    subtitle: '$categoriesCount custom categories',
                    value: clearCategories,
                    onChanged: (val) =>
                        setModalState(() => clearCategories = val ?? false),
                  ),
                  _ClearDataOptionTile(
                    icon: Icons.notes_rounded,
                    iconColor: DColors.primary,
                    title: 'Notes',
                    subtitle: '$notesCount notes saved',
                    value: clearNotes,
                    onChanged: (val) =>
                        setModalState(() => clearNotes = val ?? false),
                  ),
                  _ClearDataOptionTile(
                    icon: Icons.fact_check_outlined,
                    iconColor: DColors.forestSage,
                    title: 'Quick lists',
                    subtitle: '$checklistsCount quick lists',
                    value: clearChecklists,
                    onChanged: (val) =>
                        setModalState(() => clearChecklists = val ?? false),
                  ),
                  const SizedBox(height: DSizes.md),
                  Row(
                    children: [
                      Expanded(
                        child: DButton(
                          width: double.infinity,
                          btnTitle: 'Cancel',
                          btnColor: DHelperFunctions.isDarkMode(context)
                              ? DColors.darkSurfaceSubtle
                              : DColors.lightSurfaceSubtle,
                          textColor: DColors.primary,
                          showBorder: true,
                          onTap: () => Navigator.pop(sheetContext),
                        ),
                      ),
                      const SizedBox(width: DSizes.sm),
                      Expanded(
                        child: DButton(
                          width: double.infinity,
                          btnTitle: 'Clear Selected',
                          btnColor: hasSelection ? DColors.terracotta : null,
                          enabled: hasSelection,
                          onTap: () async {
                            Navigator.pop(sheetContext);
                            await _executeClearData(
                              clearAllTasks: clearAllTasks,
                              clearCompleted: clearCompleted,
                              clearCategories: clearCategories,
                              clearNotes: clearNotes,
                              clearChecklists: clearChecklists,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _executeClearData({
    required bool clearAllTasks,
    required bool clearCompleted,
    required bool clearCategories,
    required bool clearNotes,
    required bool clearChecklists,
  }) async {
    final taskBloc = context.read<TaskBloc>();
    final categoryBloc = context.read<CategoryBloc>();

    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Confirm Deletion',
      message: 'Are you sure you want to permanently delete the selected data? This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_sweep_rounded,
    );

    if (confirm != true) return;

    try {
      if (clearAllTasks || clearCompleted) {
        taskBloc.add(ClearTasks(completedOnly: !clearAllTasks));
      }

      if (clearCategories) {
        categoryBloc.add(ClearAllCategories());
      }

      if (clearNotes) {
        widget.onClearNotes();
      }

      if (clearChecklists) {
        widget.onClearChecklists();
      }

      if (!mounted) return;

      DHelperFunctions.showSnackBar(
        title: 'Data Cleared',
        message: 'Selected data has been removed.',
        icon: Icons.check_circle,
        context: context,
        bgColor: DColors.forestSage,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Clear Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  bool _isWorkspaceEmpty() {
    final taskState = context.watch<TaskBloc>().state;
    final hasTasks = taskState is TaskDataLoaded && taskState.tasks.isNotEmpty;
    final notesState = context.watch<NotesBloc>().state;
    final hasNotes = notesState is NotesLoaded
        ? notesState.notes.isNotEmpty
        : notesState is NotesSuccess && notesState.notes.isNotEmpty;
    final listsState = context.watch<ChecklistsBloc>().state;
    final hasLists = listsState is ChecklistsLoaded
        ? listsState.checklists.isNotEmpty
        : listsState is ChecklistsSuccess && listsState.checklists.isNotEmpty;
    return !hasTasks && !hasNotes && !hasLists;
  }

  Future<void> _loadSampleData() async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Load Sample Data?',
      message: 'This will populate demo tasks, categories, notes, and quick lists into your workspace.',
      confirmLabel: 'Load',
      icon: Icons.science_outlined,
    );
    if (confirm != true || !mounted) return;

    try {
      final taskBloc = context.read<TaskBloc>();
      final categoryBloc = context.read<CategoryBloc>();
      taskBloc.add(const SeedSampleData(force: false));
      await taskBloc.stream.firstWhere(
        (state) => state is TaskSuccess || state is TaskError,
      );
      categoryBloc.add(LoadCategories());
      widget.onRefreshNotes();
      widget.onRefreshChecklists();

      if (!mounted) return;
      DHelperFunctions.showSnackBar(
        title: 'Sample Data Loaded',
        message: 'Demo tasks, categories, notes, and quick lists populated.',
        icon: Icons.science_outlined,
        context: context,
        bgColor: DColors.primary,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Load Failed',
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const DAppBar(title: Text('Settings'), showBackArrow: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.sm,
          DSizes.defaultSpace,
          DSizes.lg,
        ),
        child: Column(
          children: [
            // Profile card with editable name
            const DProfileHeader(),
            const SizedBox(height: DSizes.md),

            // Grouped settings sections
            DSettingsSection(
              themeMode: _selectedThemeMode,
              onThemeModeChanged: (mode) {
                setState(() => _selectedThemeMode = mode);
                context.read<ThemeBloc>().add(ThemeChangedEvent(mode));
              },
              lockEnabled: _lockEnabled,
              onLockChanged: (enabled) {
                if (enabled) {
                  _createPinCode();
                } else {
                  _disablePinCode();
                }
              },
              vaultLockEnabled: _vaultLockEnabled,
              onVaultLockChanged: (enabled) {
                if (enabled) {
                  _enableVaultLock();
                } else {
                  _disableVaultLock();
                }
              },
              biometricEnabled: _biometricEnabled,
              onBiometricChanged: (enabled) {
                setState(() => _biometricEnabled = enabled);
                UserService.biometricEnabled = enabled;
              },
              canUseBiometrics: _canUseBiometrics,
              onChangePin: _changePinCode,
              autoLockDelaySeconds: _autoLockDelaySeconds,
              onAutoLockDelayTap: _pickAutoLockDelay,
              remindersEnabled: _remindersEnabled,
              onRemindersEnabledChanged: _toggleReminders,
              backupReminderFrequency: _backupReminderFrequency,
              isBackupDue: _isBackupDue,
              onBackupReminderTap: _pickBackupReminder,
              onBackupNow: _backupNow,
              onSendTestNotification: kDebugMode ? _sendTestNotification : null,
              onExportBackup: _exportBackup,
              onExportBackupFile: _exportBackupToFile,
              onExportCsv: _exportCsv,
              onImportBackup: _importBackup,
              onClearData: _openClearDataDialog,
              onResetAllData: _resetAllData,
              onLoadSampleData: _loadSampleData,
              showLoadSampleData: _isWorkspaceEmpty(),
            ),
            const SizedBox(height: DSizes.md),

            // App Updates
            const AppUpdatesSection(),
            const SizedBox(height: DSizes.md),

            // About Planora
            const AboutSection(),
          ],
        ),
      ),
    );
  }
}

class _VaultBackupPassphraseSheet extends StatefulWidget {
  const _VaultBackupPassphraseSheet({
    required this.isRestore,
    required this.hasPin,
  });

  final bool isRestore;
  final bool hasPin;

  @override
  State<_VaultBackupPassphraseSheet> createState() =>
      _VaultBackupPassphraseSheetState();
}

class _VaultBackupPassphraseSheetState
    extends State<_VaultBackupPassphraseSheet> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      if (!widget.isRestore && widget.hasPin) {
        Navigator.pop(context, '__USE_APP_PIN__');
        return;
      }
      setState(() => _errorText = 'Please enter a passphrase');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return DSheetBody(
      title: widget.isRestore ? 'Decrypt Secret Vault' : 'Encrypt Secret Vault',
      subtitle: widget.isRestore
          ? 'Enter the backup passphrase or app PIN used when creating this backup.'
          : widget.hasPin
          ? 'Protect your Secret Vault notes with a passphrase, or use your app PIN.'
          : 'Enter a passphrase to encrypt your Secret Vault notes in this backup.',
      icon: Icons.enhanced_encryption_outlined,
      accentColor: DColors.primary,
      scrollable: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            obscureText: _obscure,
            autofocus: true,
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: widget.isRestore
                  ? 'Passphrase or PIN'
                  : 'Backup passphrase',
              hintText: !widget.isRestore && widget.hasPin
                  ? 'Optional if using app PIN'
                  : 'Enter passphrase',
              errorText: _errorText,
              filled: true,
              fillColor: isDark ? DColors.cardDark : DColors.cardLight,
              prefixIcon: const Icon(Icons.key_rounded, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
                borderSide: BorderSide(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: DSizes.hairlineBorder,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DSizes.inputFieldRadius),
                borderSide: BorderSide(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: DSizes.hairlineBorder,
                ),
              ),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show' : 'Hide',
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          if (!widget.isRestore && widget.hasPin) ...[
            const SizedBox(height: DSizes.sm),
            Text(
              'Tip: Leave blank and tap Continue, or tap "Use my App PIN" below.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: secondaryInk),
            ),
          ],
          const SizedBox(height: DSizes.lg),
          DButton(
            btnTitle: widget.isRestore ? 'Decrypt & Restore' : 'Continue',
            icon: widget.isRestore
                ? Icons.lock_open_rounded
                : Icons.shield_outlined,
            width: double.infinity,
            onTap: _submit,
          ),
          if (!widget.isRestore && widget.hasPin) ...[
            const SizedBox(height: DSizes.sm),
            SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.pin_outlined, size: 18),
                label: const Text('Use my App PIN'),
                onPressed: () => Navigator.pop(context, '__USE_APP_PIN__'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ClearDataOptionTile extends StatelessWidget {
  const _ClearDataOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
      onTap: enabled ? () => onChanged(!value) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: isDark ? 0.16 : 0.12),
                borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: enabled ? null : secondaryInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: secondaryInk),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: value,
              activeColor: DColors.terracotta,
              onChanged: enabled ? onChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}
