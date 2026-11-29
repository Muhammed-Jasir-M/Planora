import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/shared/widgets/settings_section_card.dart';
import 'package:flutter/material.dart';

/// Settings sections following Finora's grouped editorial cards.
class DSettingsSection extends StatelessWidget {
  const DSettingsSection({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.lockEnabled,
    required this.onLockChanged,
    required this.biometricEnabled,
    required this.onBiometricChanged,
    required this.canUseBiometrics,
    required this.onChangePin,
    required this.onOpenCategories,
    required this.onOpenInsights,
    required this.onExportBackup,
    required this.onExportCsv,
    required this.onImportBackup,
    required this.onClearCompleted,
    required this.onClearTasks,
    required this.onClearCategories,
    required this.onResetAllData,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool lockEnabled;
  final ValueChanged<bool> onLockChanged;
  final bool biometricEnabled;
  final ValueChanged<bool> onBiometricChanged;
  final bool canUseBiometrics;
  final VoidCallback onChangePin;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenInsights;
  final VoidCallback onExportBackup;
  final VoidCallback onExportCsv;
  final VoidCallback onImportBackup;
  final VoidCallback onClearCompleted;
  final VoidCallback onClearTasks;
  final VoidCallback onClearCategories;
  final VoidCallback onResetAllData;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. APPEARANCE
        DSettingsSectionCard(
          title: 'Appearance',
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Theme',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color:
                      Theme.of(context).brightness == Brightness.dark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
            ),
            const SizedBox(height: DSizes.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded, size: 16),
                    label: Text('System'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded, size: 16),
                    label: Text('Light'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded, size: 16),
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) {
                  onThemeModeChanged(selection.first);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 2. MANAGE
        DSettingsSectionCard(
          title: 'Manage',
          children: [
            DSettingsTile(
              icon: Icons.category_outlined,
              title: 'Categories',
              subtitle: 'Add, edit, or delete task categories',
              iconColor: DColors.warmAmber,
              onTap: onOpenCategories,
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 3. TOOLS
        DSettingsSectionCard(
          title: 'Tools',
          children: [
            DSettingsTile(
              icon: Icons.insights_outlined,
              title: 'Productivity insights',
              subtitle: 'Completion rates, weekly trends and streaks',
              onTap: onOpenInsights,
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 4. SECURITY
        DSettingsSectionCard(
          title: 'Security',
          children: [
            DSettingsSwitchTile(
              icon: Icons.lock_outline_rounded,
              title: 'App lock',
              iconColor: const Color(0xFF6366F1),
              subtitle:
                  lockEnabled
                      ? 'Require PIN when opening the app'
                      : 'Protect the app with a 4-digit PIN',
              value: lockEnabled,
              onChanged: onLockChanged,
            ),
            if (lockEnabled) ...[
              const DSettingsDivider(),
              if (canUseBiometrics)
                DSettingsSwitchTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric unlock',
                  iconColor: const Color(0xFF6366F1),
                  subtitle: 'Use fingerprint or face unlock',
                  value: biometricEnabled,
                  onChanged: onBiometricChanged,
                ),
              if (canUseBiometrics) const DSettingsDivider(),
              DSettingsTile(
                icon: Icons.pin_outlined,
                title: 'Change PIN',
                iconColor: const Color(0xFF6366F1),
                subtitle: 'Update your 4-digit unlock PIN',
                onTap: onChangePin,
              ),
            ],
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 5. BACKUP & RESTORE
        DSettingsSectionCard(
          title: 'Backup & restore',
          children: [
            DSettingsTile(
              icon: Icons.backup_outlined,
              title: 'Export backup',
              iconColor: DColors.forestSage,
              subtitle: 'Create a complete database archive',
              onTap: onExportBackup,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.restore_outlined,
              title: 'Restore backup',
              iconColor: DColors.forestSage,
              subtitle: 'Replace current data from a backup file',
              onTap: onImportBackup,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.table_chart_outlined,
              title: 'Export tasks (CSV)',
              iconColor: DColors.forestSage,
              subtitle: 'Full spreadsheet export for Excel or Sheets',
              onTap: onExportCsv,
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 6. CLEAR & RESET
        DSettingsSectionCard(
          title: 'Clear & reset',
          children: [
            DSettingsTile(
              icon: Icons.done_all_rounded,
              title: 'Clear completed tasks',
              subtitle: 'Remove all finished task entries',
              onTap: onClearCompleted,
              destructive: true,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.delete_sweep_outlined,
              title: 'Clear all tasks',
              subtitle: 'Permanently remove every task',
              onTap: onClearTasks,
              destructive: true,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.folder_off_outlined,
              title: 'Clear all categories',
              subtitle: 'Permanently delete all custom categories',
              onTap: onClearCategories,
              destructive: true,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.delete_forever_outlined,
              title: 'Reset all data',
              subtitle: 'Delete everything and restore app defaults',
              onTap: onResetAllData,
              destructive: true,
            ),
          ],
        ),
      ],
    );
  }
}
