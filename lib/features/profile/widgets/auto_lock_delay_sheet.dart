import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/shared/widgets/app_sheet.dart';

/// Finora-style picker for the app-lock grace period.
/// Returns the selected delay in seconds, or null when dismissed.
Future<int?> showAutoLockDelaySheet(
  BuildContext context, {
  required int currentSeconds,
}) {
  const options = <_AutoLockOption>[
    _AutoLockOption(
      label: 'Immediately',
      subtitle: 'Lock as soon as the app is left',
      seconds: 0,
    ),
    _AutoLockOption(
      label: 'After 1 minute',
      subtitle: 'Grace period for quick switching (e.g. OTP, calculator)',
      seconds: 60,
    ),
    _AutoLockOption(
      label: 'After 5 minutes',
      subtitle: 'Extended grace period',
      seconds: 300,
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
        title: 'Auto-lock delay',
        subtitle: 'Choose when the app should require PIN or biometrics after leaving',
        icon: Icons.lock_clock_outlined,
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
                      color: option.seconds == currentSeconds
                          ? DColors.primary.withValues(alpha: 0.12)
                          : subtleColor,
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                    ),
                    child: Icon(
                      Icons.timer_outlined,
                      size: DSizes.iconMd,
                      color: option.seconds == currentSeconds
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
                  trailing: option.seconds == currentSeconds
                      ? const Icon(Icons.check_circle, color: DColors.primary)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                    side: BorderSide(
                      color: option.seconds == currentSeconds
                          ? DColors.primary
                          : borderColor,
                      width: option.seconds == currentSeconds
                          ? DSizes.hairlineBorder * 1.5
                          : DSizes.hairlineBorder,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, option.seconds),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _AutoLockOption {
  const _AutoLockOption({
    required this.label,
    required this.subtitle,
    required this.seconds,
  });

  final String label;
  final String subtitle;
  final int seconds;
}
