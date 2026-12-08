import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/shared/widgets/app_sheet.dart';

/// Finora-style picker for the recurring backup reminder.
/// Returns the selected frequency, or null when dismissed.
Future<BackupReminderFrequency?> showBackupReminderSheet(
  BuildContext context, {
  required BackupReminderFrequency currentFrequency,
}) {
  const options = <_BackupReminderOption>[
    _BackupReminderOption(
      label: 'Off',
      subtitle: 'Never remind me to back up',
      frequency: BackupReminderFrequency.off,
      icon: Icons.notifications_off_outlined,
    ),
    _BackupReminderOption(
      label: 'Weekly',
      subtitle: 'Remind me every week to export a backup',
      frequency: BackupReminderFrequency.weekly,
      icon: Icons.date_range_outlined,
    ),
    _BackupReminderOption(
      label: 'Monthly',
      subtitle: 'Remind me once a month to export a backup',
      frequency: BackupReminderFrequency.monthly,
      icon: Icons.calendar_month_outlined,
    ),
  ];

  return showAppSheet<BackupReminderFrequency>(
    context: context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
      final subtleColor = isDark
          ? DColors.darkSurfaceSubtle
          : DColors.lightSurfaceSubtle;

      return DSheetBody(
        title: 'Backup reminder',
        subtitle: 'Get a local notification when it is time to back up',
        icon: Icons.backup_outlined,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...options.map(
              (option) => Padding(
                padding: const EdgeInsets.only(bottom: DSizes.sm),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(DSizes.sm),
                    decoration: BoxDecoration(
                      color: option.frequency == currentFrequency
                          ? DColors.primary.withValues(alpha: 0.12)
                          : subtleColor,
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                    ),
                    child: Icon(
                      option.icon,
                      size: DSizes.iconMd,
                      color: option.frequency == currentFrequency
                          ? DColors.primary
                          : (isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary),
                    ),
                  ),
                  title: Text(
                    option.label,
                    style: Theme.of(ctx).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(option.subtitle),
                  trailing: option.frequency == currentFrequency
                      ? const Icon(Icons.check_circle, color: DColors.primary)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                    side: BorderSide(
                      color: option.frequency == currentFrequency
                          ? DColors.primary
                          : borderColor,
                      width: option.frequency == currentFrequency
                          ? DSizes.hairlineBorder * 1.5
                          : DSizes.hairlineBorder,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, option.frequency),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _BackupReminderOption {
  const _BackupReminderOption({
    required this.label,
    required this.subtitle,
    required this.frequency,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final BackupReminderFrequency frequency;
  final IconData icon;
}
