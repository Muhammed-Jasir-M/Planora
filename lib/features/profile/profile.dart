import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/services/backup_service.dart';
import 'package:dedo/core/services/lock_service.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/core/theme/bloc/theme_bloc.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/features/profile/widgets/about_section.dart';
import 'package:dedo/features/profile/widgets/lock_screen.dart';
import 'package:dedo/features/profile/widgets/profile_header.dart';
import 'package:dedo/features/profile/widgets/settings_section.dart';
import 'package:dedo/shared/widgets/settings_section_card.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/username/username.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/confirm_dialog.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final LockService _lockService = LockService();
  late final BackupService _backupService = BackupService();

  late ThemeMode _selectedThemeMode;
  late bool _lockEnabled;
  late bool _biometricEnabled;
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _selectedThemeMode = context.read<ThemeBloc>().state;
    _lockEnabled = UserService.lockEnabled;
    _biometricEnabled = UserService.biometricEnabled;
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    final supported = await _lockService.canUseBiometrics();
    if (mounted) {
      setState(() => _canUseBiometrics = supported);
    }
  }

  void _setupPinCode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => LockScreen(
              lockService: _lockService,
              isSettingPin: true,
              onBiometricAuthStateChanged: (_) {},
              onUnlocked: () {
                Navigator.pop(context);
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
              },
            ),
      ),
    ).then((_) {
      _checkPinStatus();
    });
  }

  Future<void> _checkPinStatus() async {
    final hasPin = await _lockService.hasPin();
    if (mounted) {
      setState(() {
        _lockEnabled = hasPin && UserService.lockEnabled;
        if (!_lockEnabled) {
          UserService.lockEnabled = false;
          _biometricEnabled = false;
          UserService.biometricEnabled = false;
        }
      });
    }
  }

  Future<void> _disablePinCode() async {
    await _lockService.clearPin();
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
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (result == null || result.files.single.path == null) return;

      final filePath = result.files.single.path!;

      if (!mounted) return;
      final confirm = await DConfirmDialog.show(
        context: context,
        title: 'Restore Database Backup?',
        message:
            'This will replace all current tasks and categories with the backup data.',
        confirmLabel: 'Restore Database',
        isDestructive: true,
        icon: Icons.restore_page_rounded,
      );

      if (confirm != true) return;

      await _backupService.restoreFromBackupFile(filePath);

      if (mounted) {
        context.read<TaskBloc>().add(LoadTasks());
        context.read<CategoryBloc>().add(LoadCategories());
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

  Future<void> _clearCompletedTasks() async {
    final taskBloc = context.read<TaskBloc>();
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Clear Completed Tasks?',
      message:
          'All completed tasks will be permanently deleted from the database.',
      confirmLabel: 'Clear Completed',
      isDestructive: true,
      icon: Icons.done_all_rounded,
    );

    if (confirm != true) return;

    try {
      await taskBloc.taskRepo.clearCompletedTasks();
      if (!mounted) return;
      taskBloc.add(LoadTasks());
      DHelperFunctions.showSnackBar(
        title: 'Tasks Cleared',
        message: 'All completed tasks have been removed.',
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

  Future<void> _clearTasks() async {
    final taskBloc = context.read<TaskBloc>();
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Clear All Tasks?',
      message:
          'This will permanently delete every task. This action cannot be undone.',
      confirmLabel: 'Clear All Tasks',
      isDestructive: true,
      icon: Icons.delete_sweep_rounded,
    );

    if (confirm != true) return;

    try {
      await taskBloc.taskRepo.clearAllTasks();
      if (!mounted) return;
      taskBloc.add(LoadTasks());
      DHelperFunctions.showSnackBar(
        title: 'Tasks Cleared',
        message: 'All tasks have been successfully removed.',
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

  Future<void> _clearCategories() async {
    final categoryBloc = context.read<CategoryBloc>();
    final taskBloc = context.read<TaskBloc>();
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Clear All Categories?',
      message:
          'This will permanently delete all categories and unassign associated tasks.',
      confirmLabel: 'Clear All Categories',
      isDestructive: true,
      icon: Icons.folder_off_rounded,
    );

    if (confirm != true) return;

    try {
      await categoryBloc.categoryRepo.clearAllCategories();
      if (!mounted) return;
      categoryBloc.add(LoadCategories());
      taskBloc.add(LoadTasks());
      DHelperFunctions.showSnackBar(
        title: 'Categories Cleared',
        message: 'All custom categories have been removed.',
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

  Future<void> _resetAllData() async {
    final taskBloc = context.read<TaskBloc>();
    final categoryBloc = context.read<CategoryBloc>();
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Factory Reset All Data?',
      message:
          'This will erase all tasks, categories, app lock PIN, and onboarding settings. The app will return to initial state.',
      confirmLabel: 'Factory Reset',
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );

    if (confirm != true) return;

    try {
      await taskBloc.taskRepo.clearAllTasks();
      await categoryBloc.categoryRepo.clearAllCategories();
      await _lockService.clearPin();
      final box = GetStorage();
      await box.erase();

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const UsernameScreen()),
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

  Future<void> _openDataManagement() async {
    final isDark = DHelperFunctions.isDarkMode(context);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              0,
              DSizes.defaultSpace,
              DSizes.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Data Management',
                    style: Theme.of(sheetContext).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: DSizes.md),
                DSettingsTile(
                  icon: Icons.done_all_rounded,
                  title: 'Clear completed tasks',
                  subtitle: 'Remove all finished task entries',
                  iconColor: DColors.warmAmber,
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _clearCompletedTasks();
                  },
                ),
                const DSettingsDivider(),
                DSettingsTile(
                  icon: Icons.delete_sweep_outlined,
                  title: 'Clear all tasks',
                  subtitle: 'Permanently remove every task',
                  iconColor: DColors.terracotta,
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _clearTasks();
                  },
                ),
                const DSettingsDivider(),
                DSettingsTile(
                  icon: Icons.folder_off_outlined,
                  title: 'Clear all categories',
                  subtitle: 'Permanently delete all custom categories',
                  iconColor: DColors.terracotta,
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _clearCategories();
                  },
                ),
                const DSettingsDivider(),
                DSettingsTile(
                  icon: Icons.delete_forever_outlined,
                  title: 'Reset all data',
                  subtitle: 'Delete everything and restore app defaults',
                  iconColor: DColors.terracotta,
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _resetAllData();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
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
                  _setupPinCode();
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
              onChangePin: _setupPinCode,
              onOpenCategories:
                  () => DHelperFunctions.navigateToScreen(
                    context,
                    const CategoryScreen(),
                  ),
              onExportBackup: _exportBackup,
              onExportCsv: _exportCsv,
              onImportBackup: _importBackup,
              onOpenDataManagement: _openDataManagement,
            ),
            const SizedBox(height: DSizes.md),

            // About Planora
            const AboutSection(),
          ],
        ),
      ),
    );
  }
}
