import 'package:flutter/material.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';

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

  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(DSizes.borderRadiusLg),
      ),
    ),
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
      final subtleColor =
          isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.sm,
            DSizes.defaultSpace,
            DSizes.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: DSizes.xl,
                  height: DSizes.dividerHeight,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusSm),
                  ),
                ),
              ),
              const SizedBox(height: DSizes.md),
              Text(
                'Auto-lock delay',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                'Choose when the app should require PIN or biometrics after leaving',
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    ctx,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: DSizes.md),
              ...options.map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: DSizes.sm),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(DSizes.sm),
                      decoration: BoxDecoration(
                        color:
                            option.seconds == currentSeconds
                                ? DColors.primary.withValues(alpha: 0.12)
                                : subtleColor,
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusMd,
                        ),
                      ),
                      child: Icon(
                        Icons.timer_outlined,
                        size: DSizes.iconMd,
                        color:
                            option.seconds == currentSeconds
                                ? DColors.primary
                                : (isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary),
                      ),
                    ),
                    title: Text(
                      option.label,
                      style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(option.subtitle),
                    trailing:
                        option.seconds == currentSeconds
                            ? const Icon(
                              Icons.check_circle,
                              color: DColors.primary,
                            )
                            : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusMd,
                      ),
                      side: BorderSide(
                        color:
                            option.seconds == currentSeconds
                                ? DColors.primary
                                : borderColor,
                        width:
                            option.seconds == currentSeconds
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
