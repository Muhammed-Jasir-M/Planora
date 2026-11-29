import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// Tactile editorial option chip used for filters, reminders and pickers.
///
/// Selected chips are tinted with [accentColor] (defaults to Primary Cyan),
/// unselected chips use the subtle surface token for the current theme.
class DOptionChip extends StatelessWidget {
  const DOptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.accentColor,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? accentColor;

  /// Reduces horizontal padding for dense chip rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final accent = accentColor ?? DColors.primary;
    final baseColor =
        isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle;
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final idleInk = isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 11 : 12,
            vertical: compact ? 8 : 9,
          ),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.15) : baseColor,
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: selected ? accent : borderColor,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color:
                      selected
                          ? accent
                          : (isDark
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? accent : idleInk,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
