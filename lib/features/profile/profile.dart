import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/backup_service.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category.dart';
import 'package:planora/features/focus/widgets/focus_timer_sheet.dart';
import 'package:planora/features/onboarding/onboarding_screen.dart';
import 'package:planora/features/profile/widgets/about_section.dart';
import 'package:planora/features/profile/widgets/app_updates_section.dart';
import 'package:planora/features/profile/widgets/auto_lock_delay_sheet.dart';
import 'package:planora/features/profile/widgets/backup_reminder_sheet.dart';
import 'package:planora/features/profile/widgets/pin_entry_sheet.dart';
import 'package:planora/features/profile/widgets/profile_header.dart';
import 'package:planora/features/profile/widgets/settings_section.dart';
import 'package:planora/core/services/permission_handler.dart';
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
    required this.onOpenCalendar,
    required this.onOpenNotes,
    required this.onOpenChecklists,
    required this.onRefreshNotes,
    required this.onClearNotes,
    required this.onRefreshChecklists,
    required this.onClearChecklists,
  });

  final VoidCallback onOpenCalendar;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenChecklists;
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
    _biometricEnabled = UserService.biometricEnabled;
    _autoLockDelaySeconds = UserService.autoLockDelaySeconds;
    _remindersEnabled = UserService.remindersEnabled;
    _backupReminderFrequency = UserService.backupReminderFrequency;
    _isBackupDue = UserService.isBackupDue;
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final supported = await _lockService.canUseBiometrics();
    if (mounted) {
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

  Future<void> _createPinCode() async {
    final created = await DPinEntrySheet.show(
      context,
      mode: DPinEntryMode.setup,
      onCompleted: (pin) => _lockService.setPin(pin),
    );
    if (created != true || !mounted) return;

    setState(() {
      _lockEnabled = true;
      UserService.lockEnabled = true;
    });
    DHelperFunctions.showSnackBar(
      title: 'Security Lock Enabled',
      message: 'PIN passcode set up successfully.',
      icon: Icons.check_circle,
      context: context,
      bgColor: DColors.forestSage,
    );
  }

  Future<void> _changePinCode() async {
    if (!_lockEnabled) return;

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
    if (!mounted) return;

    setState(() {
      _lockEnabled = false;
      UserService.lockEnabled = false;
      _biometricEnabled = false;
      UserService.biometricEnabled = false;
    });
    DHelperFunctions.showSnackBar(
      title: 'Security Lock Disabled',
      message: 'Passcode lock has been removed.',
      icon: Icons.info_outline,
      context: context,
      bgColor: DColors.warmAmber,
    );
  }

  Future<void> _exportBackup() async {
    try {
      await _backupService.exportAndShareBackup();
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
      final saved = await _backupService.exportBackupToFile();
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

      if (!mounted) return;
      final confirm = await DConfirmDialog.show(
        context: context,
        title: 'Restore Database Backup?',
        message: 'This will replace all current tasks, categories, notes, and quick lists with the backup data.',
        confirmLabel: 'Restore',
        isDestructive: true,
        icon: Icons.restore_page_rounded,
      );

      if (confirm != true) return;

      await _backupService.restoreFromBackupFile(filePath);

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
      await _lockService.clearPin();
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
              subtitle: 'Select the items you want to permanently delete.',
              icon: Icons.delete_sweep_outlined,
              accentColor: DColors.terracotta,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CheckboxListTile(
                    value: clearCompleted,
                    contentPadding: EdgeInsets.zero,
                    activeColor: DColors.terracotta,
                    title: const Text('Completed tasks'),
                    subtitle: const Text(
                      'Delete all tasks marked as completed',
                    ),
                    onChanged: clearAllTasks
                        ? null
                        : (val) {
                            setModalState(() => clearCompleted = val ?? false);
                          },
                  ),
                  CheckboxListTile(
                    value: clearAllTasks,
                    contentPadding: EdgeInsets.zero,
                    activeColor: DColors.terracotta,
                    title: const Text('All tasks'),
                    subtitle: const Text(
                      'Delete both pending and completed tasks',
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        clearAllTasks = val ?? false;
                        if (clearAllTasks) clearCompleted = true;
                      });
                    },
                  ),
                  CheckboxListTile(
                    value: clearCategories,
                    contentPadding: EdgeInsets.zero,
                    activeColor: DColors.terracotta,
                    title: const Text('Custom categories'),
                    subtitle: const Text('Delete all custom categories'),
                    onChanged: (val) {
                      setModalState(() => clearCategories = val ?? false);
                    },
                  ),
                  CheckboxListTile(
                    value: clearNotes,
                    contentPadding: EdgeInsets.zero,
                    activeColor: DColors.terracotta,
                    title: const Text('Notes'),
                    subtitle: const Text('Delete all saved notes'),
                    onChanged: (val) {
                      setModalState(() => clearNotes = val ?? false);
                    },
                  ),
                  CheckboxListTile(
                    value: clearChecklists,
                    contentPadding: EdgeInsets.zero,
                    activeColor: DColors.terracotta,
                    title: const Text('Quick lists'),
                    subtitle: const Text(
                      'Delete all shopping and checklist lists',
                    ),
                    onChanged: (val) {
                      setModalState(() => clearChecklists = val ?? false);
                    },
                  ),
                  const SizedBox(height: DSizes.md),
                  DButton(
                    width: double.infinity,
                    btnTitle: 'Clear Selected Data',
                    btnColor: hasSelection ? DColors.terracotta : null,
                    icon: Icons.delete_outline_rounded,
                    onTap: !hasSelection
                        ? null
                        : () async {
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
      confirmLabel: 'Delete Selected',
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

  Future<void> _loadSampleData() async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Load Sample Data?',
      message:
          'This will populate demo tasks and categories into your workspace.',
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
      appBar: tabScreenAppBar(context, title: 'Settings'),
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
              onOpenCalendar: widget.onOpenCalendar,
              onOpenNotes: widget.onOpenNotes,
              onOpenChecklists: widget.onOpenChecklists,
              onOpenCategories: () => DHelperFunctions.navigateToScreen(
                context,
                const CategoryScreen(),
              ),
              onOpenFocusTimer: () => showFocusTimerSheet(context),
              onExportBackup: _exportBackup,
              onExportBackupFile: _exportBackupToFile,
              onExportCsv: _exportCsv,
              onImportBackup: _importBackup,
              onClearData: _openClearDataDialog,
              onResetAllData: _resetAllData,
              onLoadSampleData: _loadSampleData,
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
