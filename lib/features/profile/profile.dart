import 'package:dedo/core/theme/bloc/theme_bloc.dart';
import 'package:dedo/core/services/backup_service.dart';
import 'package:dedo/core/services/lock_service.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/features/profile/widgets/lock_screen.dart';
import 'package:dedo/features/profile/widgets/about_section.dart';
import 'package:dedo/features/profile/widgets/profile_header.dart';
import 'package:dedo/features/profile/widgets/settings_section.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/data/datasources/local/db_helper.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/username/username.dart';
import 'package:get_storage/get_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  // Setup/Define PIN code workflow
  void _setupPinCode() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LockScreen(
          lockService: _lockService,
          isSettingPin: true,
          onBiometricAuthStateChanged: (_) {},
          onUnlocked: () {
            Navigator.pop(context); // Close LockScreen
            setState(() {
              _lockEnabled = true;
              UserService.lockEnabled = true;
            });
            DHelperFunctions.showSnackBar(
              title: "Security Lock Enabled",
              message: "PIN passcode set up successfully.",
              icon: Icons.check_circle,
              context: context,
              bgColor: Colors.green,
            );
          },
        ),
      ),
    ).then((_) {
      // Re-evaluate if closed without setting
      _checkPinStatus();
    });
  }

  // Double check if PIN is actually stored to match state flags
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

  // Turn off App Lock PIN passcode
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
      title: "Security Lock Disabled",
      message: "Passcode lock has been removed.",
      icon: Icons.info_outline,
      context: context,
      bgColor: Colors.orange,
    );
  }

  // ZIP database backup handler
  Future<void> _exportBackup() async {
    try {
      await _backupService.exportAndShareBackup();
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Backup Failed",
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: Colors.red,
        );
      }
    }
  }

  // ZIP database restore handler
  Future<void> _importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
      );
      if (result == null || result.files.single.path == null) return;
      
      final filePath = result.files.single.path!;

      if (!mounted) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Confirm Restore"),
          content: const Text(
            "This will overwrite all your current tasks and categories. This action cannot be undone. Do you want to proceed?",
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context, false),
            ),
            TextButton(
              child: const Text("Restore", style: TextStyle(color: Colors.red)),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      await _backupService.restoreFromBackupFile(filePath);

      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Restore Successful",
          message: "Your database has been restored from backup file.",
          icon: Icons.check_circle,
          context: context,
          bgColor: Colors.green,
        );
      }
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Restore Failed",
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: Colors.red,
        );
      }
    }
  }

  Future<void> _clearTasks() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear all tasks?"),
        content: const Text(
          "This will permanently delete all your tasks. This action cannot be undone.",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final db = await DBHelper.instance.database;
      await db.delete('tasks');
      if (!mounted) return;
      context.read<TaskBloc>().add(LoadTasks());
      DHelperFunctions.showSnackBar(
        title: "Tasks Cleared",
        message: "All tasks have been successfully removed.",
        icon: Icons.check_circle,
        context: context,
        bgColor: Colors.green,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Clear Failed",
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: Colors.red,
        );
      }
    }
  }

  Future<void> _clearCategories() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear all categories?"),
        content: const Text(
          "This will permanently delete all categories. This action cannot be undone.",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final db = await DBHelper.instance.database;
      await db.delete('categories');
      // Set categoryId of all tasks to null
      await db.update('tasks', {'categoryId': null});
      if (!mounted) return;
      context.read<CategoryBloc>().add(LoadCategories());
      context.read<TaskBloc>().add(LoadTasks());
      DHelperFunctions.showSnackBar(
        title: "Categories Cleared",
        message: "All categories have been successfully removed.",
        icon: Icons.check_circle,
        context: context,
        bgColor: Colors.green,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Clear Failed",
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: Colors.red,
        );
      }
    }
  }

  Future<void> _resetAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset All Data?"),
        content: const Text(
          "This will permanently delete all tasks, categories, settings, and lock options, and return to onboarding. This cannot be undone.",
        ),
        actions: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Reset Everything", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // 1. Wipe DB tables
      final db = await DBHelper.instance.database;
      await db.delete('tasks');
      await db.delete('categories');

      // 2. Clear PIN configuration
      await _lockService.clearPin();

      // 3. Clear Local preferences using GetStorage
      final box = GetStorage();
      await box.erase(); // Erase all stored values

      // Reset static variables
      UserService.username = '';
      UserService.lockEnabled = false;
      UserService.biometricEnabled = false;

      // 4. Force reload ThemeBloc back to system mode
      if (!mounted) return;
      context.read<ThemeBloc>().add(ThemeChangedEvent(ThemeMode.system));

      // 5. Navigate back to onboarding screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const UsernameScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        DHelperFunctions.showSnackBar(
          title: "Reset Failed",
          message: e.toString(),
          icon: Icons.error_outline,
          context: context,
          bgColor: Colors.red,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar(
        title: Text(
          "Profile",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DSizes.md),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Profile header widget (user info, avatar etc.)
          DProfileHeader(),

          const SizedBox(height: DSizes.md),

          // Settings toggles for notifications and dark mode
          DSettingsSection(
            themeMode: _selectedThemeMode,
            onThemeModeChanged: (value) {
              setState(() => _selectedThemeMode = value);
              context.read<ThemeBloc>().add(ThemeChangedEvent(value));
            },
            lockEnabled: _lockEnabled,
            onLockChanged: (value) {
              if (value) {
                _setupPinCode();
              } else {
                _disablePinCode();
              }
            },
            biometricEnabled: _biometricEnabled,
            onBiometricChanged: (value) {
              setState(() {
                _biometricEnabled = value;
                UserService.biometricEnabled = value;
              });
            },
            canUseBiometrics: _canUseBiometrics,
            onExportBackup: _exportBackup,
            onImportBackup: _importBackup,
            onClearTasks: _clearTasks,
            onClearCategories: _clearCategories,
            onResetAllData: _resetAllData,
          ),

          const SizedBox(height: DSizes.md),

          // About section with app info, version etc.
          const AboutSection(),
        ],
      ),
    );
  }
}
