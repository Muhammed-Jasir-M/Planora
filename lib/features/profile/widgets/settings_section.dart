import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

/// Settings sections following grouped editorial cards.
/// Includes Appearance, Security, Reminders, Backup & Restore, and Data Management.
class DSettingsSection extends StatelessWidget {
  const DSettingsSection({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.lockEnabled,
    required this.onLockChanged,
    required this.vaultLockEnabled,
    required this.onVaultLockChanged,
    required this.biometricEnabled,
    required this.onBiometricChanged,
    required this.canUseBiometrics,
    required this.onChangePin,
    required this.autoLockDelaySeconds,
    required this.onAutoLockDelayTap,
    required this.remindersEnabled,
    required this.onRemindersEnabledChanged,
    required this.backupReminderFrequency,
    required this.isBackupDue,
    required this.onBackupReminderTap,
    required this.onBackupNow,
    this.onSendTestNotification,
    required this.onExportBackup,
    required this.onExportBackupFile,
    required this.onExportCsv,
    required this.onImportBackup,
    required this.onClearData,
    required this.onResetAllData,
    required this.onLoadSampleData,
    this.showLoadSampleData = false,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final bool lockEnabled;
  final ValueChanged<bool> onLockChanged;
  final bool vaultLockEnabled;
  final ValueChanged<bool> onVaultLockChanged;
  final bool biometricEnabled;
  final ValueChanged<bool> onBiometricChanged;
  final bool canUseBiometrics;
  final VoidCallback onChangePin;
  final int autoLockDelaySeconds;
  final VoidCallback onAutoLockDelayTap;
  final bool remindersEnabled;
  final ValueChanged<bool> onRemindersEnabledChanged;
  final BackupReminderFrequency backupReminderFrequency;
  final bool isBackupDue;
  final VoidCallback onBackupReminderTap;
  final VoidCallback onBackupNow;
  final VoidCallback? onSendTestNotification;
  final VoidCallback onExportBackup;
  final VoidCallback onExportBackupFile;
  final VoidCallback onExportCsv;
  final VoidCallback onImportBackup;
  final VoidCallback onClearData;
  final VoidCallback onResetAllData;
  final VoidCallback onLoadSampleData;
  final bool showLoadSampleData;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                  color: Theme.of(context).brightness == Brightness.dark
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

        // 2. SECURITY
        DSettingsSectionCard(
          title: 'Security',
          children: [
            DSettingsSwitchTile(
              icon: Icons.lock_outline_rounded,
              title: 'App lock',
              iconColor: DColors.indigoAccent,
              subtitle: lockEnabled
                  ? 'Require PIN when opening the app'
                  : 'Protect the app with a 4-digit PIN',
              value: lockEnabled,
              onChanged: onLockChanged,
            ),
            const DSettingsDivider(),
            DSettingsSwitchTile(
              icon: Icons.enhanced_encryption_outlined,
              title: 'Vault lock',
              iconColor: DColors.indigoAccent,
              subtitle: vaultLockEnabled
                  ? 'Require PIN to open Secret Vault'
                  : 'Keep Secret Vault unlocked without PIN',
              value: vaultLockEnabled,
              onChanged: onVaultLockChanged,
            ),
            if (lockEnabled || vaultLockEnabled) ...[
              const DSettingsDivider(),
              if (canUseBiometrics)
                DSettingsSwitchTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric unlock',
                  iconColor: DColors.indigoAccent,
                  subtitle: 'Use fingerprint or face unlock',
                  value: biometricEnabled,
                  onChanged: onBiometricChanged,
                ),
              if (canUseBiometrics) const DSettingsDivider(),
              DSettingsTile(
                icon: Icons.pin_outlined,
                title: 'Change PIN',
                iconColor: DColors.indigoAccent,
                subtitle: 'Update your 4-digit unlock PIN',
                onTap: onChangePin,
              ),
            ],
            if (lockEnabled) ...[
              const DSettingsDivider(),
              DSettingsTile(
                icon: Icons.timer_outlined,
                title: 'Auto-lock delay',
                iconColor: DColors.primary,
                subtitle: switch (autoLockDelaySeconds) {
                  60 => 'After 1 minute',
                  300 => 'After 5 minutes',
                  _ => 'Immediately',
                },
                onTap: onAutoLockDelayTap,
              ),
            ],
          ],
        ),
        const SizedBox(height: DSizes.md),

        // 4. REMINDERS
        DSettingsSectionCard(
          title: 'Reminders',
          children: [
            DSettingsSwitchTile(
              icon: Icons.notifications_active_outlined,
              title: 'Task reminders',
              iconColor: DColors.warmAmber,
              subtitle: remindersEnabled
                  ? 'Notify you before scheduled tasks'
                  : 'All task notifications are turned off',
              value: remindersEnabled,
              onChanged: onRemindersEnabledChanged,
            ),
            const DSettingsDivider(),
            if (isBackupDue) ...[
              Container(
                padding: const EdgeInsets.all(DSizes.sm + 2),
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  border: Border.all(
                    color: DColors.primary.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: DSizes.iconSm,
                      color: DColors.primary,
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Backup due',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: DSizes.xs),
                          Text(
                            'Your last export is older than your reminder interval.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: isDark
                                      ? DColors.darkInkSecondary
                                      : DColors.lightInkSecondary,
                                ),
                          ),
                          const SizedBox(height: DSizes.sm),
                          DButton(
                            btnTitle: 'Back up now',
                            icon: Icons.save_alt_rounded,
                            width: 150,
                            height: 38,
                            onTap: onBackupNow,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const DSettingsDivider(),
            ],
            DSettingsTile(
              icon: Icons.backup_outlined,
              title: 'Backup reminder',
              iconColor: DColors.warmAmber,
              subtitle: backupReminderFrequency == BackupReminderFrequency.off
                  ? 'Off'
                  : '${backupReminderFrequency.label} · local notification',
              onTap: onBackupReminderTap,
            ),
            if (kDebugMode && onSendTestNotification != null) ...[
              const DSettingsDivider(),
              DSettingsTile(
                icon: Icons.notifications_active_outlined,
                title: 'Send test notification',
                iconColor: DColors.primary,
                subtitle: 'Debug only · verify alerts on this device',
                onTap: onSendTestNotification!,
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
              icon: Icons.save_alt_rounded,
              title: 'Save backup to file',
              iconColor: DColors.forestSage,
              subtitle: 'Choose a folder and file name on this device',
              onTap: onExportBackupFile,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.backup_outlined,
              title: 'Share backup (JSON)',
              iconColor: DColors.forestSage,
              subtitle: 'Create a backup and send it to another app',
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
          title: 'Clear & Reset',
          children: [
            DSettingsTile(
              icon: Icons.delete_sweep_outlined,
              title: 'Clear data',
              subtitle: 'Select specific tasks or categories to remove',
              iconColor: DColors.terracotta,
              destructive: true,
              onTap: onClearData,
            ),
            const DSettingsDivider(),
            DSettingsTile(
              icon: Icons.restore_from_trash_outlined,
              title: 'Reset all data',
              subtitle: 'Permanently wipe all data and return to initial state',
              iconColor: DColors.terracotta,
              destructive: true,
              onTap: onResetAllData,
            ),
            if (showLoadSampleData) ...[
              const DSettingsDivider(),
              DSettingsTile(
                icon: Icons.science_outlined,
                title: 'Load sample data',
                subtitle: 'Populate demo tasks, categories, notes, and lists',
                iconColor: DColors.primary,
                onTap: onLoadSampleData,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
