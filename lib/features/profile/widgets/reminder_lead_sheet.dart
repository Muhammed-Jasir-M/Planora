import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/shared/widgets/app_sheet.dart';

/// Picker for the reminder lead time pre-selected on new tasks.
/// Returns the selected offset in minutes, or null when dismissed.
Future<int?> showReminderLeadSheet(
  BuildContext context, {
  required int currentMinutes,
}) {
  const options = <_ReminderLead>[
    _ReminderLead(
      label: 'No reminder',
      subtitle: 'New tasks start without a reminder',
      minutes: 0,
    ),
    _ReminderLead(
      label: '5 minutes before',
      subtitle: 'Quick heads-up for short tasks',
      minutes: 5,
    ),
    _ReminderLead(
      label: '10 minutes before',
      subtitle: 'Enough time to switch context',
      minutes: 10,
    ),
    _ReminderLead(
      label: '15 minutes before',
      subtitle: 'For tasks that need preparation',
      minutes: 15,
    ),
    _ReminderLead(
      label: '30 minutes before',
      subtitle: 'Half an hour of lead time',
      minutes: 30,
    ),
    _ReminderLead(
      label: '1 hour before',
      subtitle: 'For appointments and meetings',
      minutes: 60,
    ),
  ];

  return showAppSheet<int>(
    context: context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
      final subtleColor = isDark
          ? DColors.darkSurfaceSubtle
          : DColors.lightSurfaceSubtle;

      return DSheetBody(
        title: 'Default reminder',
        subtitle: 'Pre-selected lead time when you create a new task',
        icon: Icons.alarm_outlined,
        accentColor: DColors.warmAmber,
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
                      color: option.minutes == currentMinutes
                          ? DColors.primary.withValues(alpha: 0.12)
                          : subtleColor,
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                    ),
                    child: Icon(
                      option.minutes == 0
                          ? Icons.notifications_off_outlined
                          : Icons.alarm_outlined,
                      size: DSizes.iconMd,
                      color: option.minutes == currentMinutes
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
                  trailing: option.minutes == currentMinutes
                      ? const Icon(Icons.check_circle, color: DColors.primary)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                    side: BorderSide(
                      color: option.minutes == currentMinutes
                          ? DColors.primary
                          : borderColor,
                      width: option.minutes == currentMinutes
                          ? DSizes.hairlineBorder * 1.5
                          : DSizes.hairlineBorder,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, option.minutes),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _ReminderLead {
  const _ReminderLead({
    required this.label,
    required this.subtitle,
    required this.minutes,
  });

  final String label;
  final String subtitle;
  final int minutes;
}
