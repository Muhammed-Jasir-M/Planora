import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// Redesigned settings sections following Finora's grouped editorial cards.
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
        // 1. APPEARANCE CARD
        _buildSectionCard(
          context,
          title: 'Appearance',
          children: [
            Text('Theme Mode', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: Icon(Icons.settings_suggest_outlined),
                    label: Text('System'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: Icon(Icons.wb_sunny_outlined),
                    label: Text('Light'),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.nightlight_round),
                    label: Text('Dark'),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (Set<ThemeMode> selection) {
                  onThemeModeChanged(selection.first);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 2. SECURITY CARD
        _buildSectionCard(
          context,
          title: 'Security & App Lock',
          children: [
            _buildSwitchTile(
              context,
              icon: Icons.lock_outline_rounded,
              title: 'App Passcode Lock',
              subtitle:
                  lockEnabled
                      ? 'PIN required to access Planora'
                      : 'Secure your tasks with a 4-digit PIN',
              value: lockEnabled,
              onChanged: onLockChanged,
            ),
            if (lockEnabled) ...[
              const Divider(height: 16, thickness: 0.5),
              _buildActionTile(
                context,
                icon: Icons.password_rounded,
                title: 'Change Passcode PIN',
                subtitle: 'Update your current security code',
                color: DColors.primary,
                onTap: () => onLockChanged(true),
              ),
            ],
            if (lockEnabled && canUseBiometrics) ...[
              const Divider(height: 16, thickness: 0.5),
              _buildSwitchTile(
                context,
                icon: Icons.fingerprint_rounded,
                title: 'Biometric Unlock',
                subtitle: 'Unlock with fingerprint or face recognition',
                value: biometricEnabled,
                onChanged: onBiometricChanged,
              ),
            ],
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 3. DATA & BACKUP CARD
        _buildSectionCard(
          context,
          title: 'Data & Backup',
          children: [
            _buildActionTile(
              context,
              icon: Icons.table_chart_outlined,
              title: 'Export Tasks as CSV',
              subtitle: 'Share spreadsheet of tasks and categories',
              color: DColors.primary,
              onTap: onExportCsv,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.archive_outlined,
              title: 'Create Backup ZIP',
              subtitle: 'Export a complete database archive',
              color: DColors.forestSage,
              onTap: onExportBackup,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.unarchive_outlined,
              title: 'Restore Backup ZIP',
              subtitle: 'Import database backup from file',
              color: DColors.secondary,
              onTap: onImportBackup,
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 4. DANGER ZONE CARD
        _buildSectionCard(
          context,
          title: 'Danger Zone',
          titleColor: DColors.terracotta,
          children: [
            _buildActionTile(
              context,
              icon: Icons.done_all_rounded,
              title: 'Clear Completed Tasks',
              subtitle: 'Remove all finished task entries',
              color: DColors.warmAmber,
              onTap: onClearCompleted,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.delete_sweep_outlined,
              title: 'Clear All Tasks',
              subtitle: 'Permanently remove all tasks',
              color: DColors.terracotta,
              onTap: onClearTasks,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.folder_off_outlined,
              title: 'Clear All Categories',
              subtitle: 'Permanently delete all custom categories',
              color: DColors.terracotta,
              onTap: onClearCategories,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.delete_forever_outlined,
              title: 'Reset All App Data',
              subtitle: 'Wipe all tasks, categories, and settings',
              color: DColors.terracotta,
              onTap: onResetAllData,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    Color? titleColor,
    required List<Widget> children,
  }) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: titleColor ?? DColors.primary,
            ),
          ),
          const SizedBox(height: DSizes.md),
          ...children,
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: DColors.textSecondary),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: DColors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: DColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: DColors.textSecondary),
      ),
      value: value,
      activeThumbColor: DColors.primary,
      onChanged: onChanged,
    );
  }
}
