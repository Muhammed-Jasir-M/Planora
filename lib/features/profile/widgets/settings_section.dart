import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// A section widget for settings in the profile screen
/// Redesigned to group options into clean, premium Card layouts.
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
    required this.onImportBackup,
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
  final VoidCallback onImportBackup;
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
          title: "Appearance",
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Theme Mode",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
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
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: DColors.primary,
                      selectedForegroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 2. SECURITY CARD
        _buildSectionCard(
          context,
          title: "Security & Access",
          children: [
            _buildSwitchTile(
              context,
              icon: Icons.lock_outline_rounded,
              title: "App Lock",
              subtitle:
                  lockEnabled
                      ? "PIN required when opening Dedo"
                      : "Protect Dedo with a PIN",
              value: lockEnabled,
              onChanged: onLockChanged,
            ),
            if (lockEnabled) ...[
              const SizedBox(height: DSizes.sm),
              _buildActionTile(
                context,
                icon: Icons.password_rounded,
                title: "Change PIN",
                subtitle: "Update your app lock passcode",
                color: DColors.primary,
                onTap: () => onLockChanged(true),
              ),
            ],
            if (lockEnabled && canUseBiometrics) ...[
              const Divider(height: 16, thickness: 0.5),
              _buildSwitchTile(
                context,
                icon: Icons.fingerprint_rounded,
                title: "Biometric Unlock",
                subtitle: "Use fingerprint or face unlock",
                value: biometricEnabled,
                onChanged: onBiometricChanged,
              ),
            ],
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 3. DATA MANAGEMENT CARD
        _buildSectionCard(
          context,
          title: "Data",
          children: [
            _buildActionTile(
              context,
              icon: Icons.backup_outlined,
              title: "Export Backup ZIP",
              subtitle: "Export a backup copy of your database",
              color: Colors.blue,
              onTap: onExportBackup,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.restore_outlined,
              title: "Restore Backup ZIP",
              subtitle: "Restore categories and tasks from a ZIP",
              color: Colors.green,
              onTap: onImportBackup,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.delete_sweep_outlined,
              title: "Clear All Tasks",
              subtitle: "Permanently delete all task data",
              color: Colors.red,
              onTap: onClearTasks,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.folder_off_outlined,
              title: "Clear All Categories",
              subtitle: "Permanently delete all categories",
              color: Colors.red,
              onTap: onClearCategories,
            ),
            const Divider(height: 16, thickness: 0.5),
            _buildActionTile(
              context,
              icon: Icons.delete_forever_outlined,
              title: "Reset All Data",
              subtitle: "Erase database, settings, and onboarding",
              color: Colors.red,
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
    required List<Widget> children,
  }) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.darkContainer : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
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
              color: DColors.primary,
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
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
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
    final isDark = DHelperFunctions.isDarkMode(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: DColors.primary.withValues(alpha: isDark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: DColors.primary),
      ),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isDark ? Colors.white54 : Colors.grey[600],
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return DColors.primary;
          }
          return null;
        }),
      ),
    );
  }
}
