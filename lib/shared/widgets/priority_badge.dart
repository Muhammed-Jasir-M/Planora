import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';

/// Editorial priority pill for [TaskPriority] using Planora semantic tokens.
class DPriorityBadge extends StatelessWidget {
  const DPriorityBadge({
    super.key,
    required this.priority,
    this.compact = true,
  });

  final TaskPriority priority;
  final bool compact;

  IconData get _icon => switch (priority) {
    TaskPriority.low => Icons.keyboard_arrow_down_rounded,
    TaskPriority.medium => Icons.remove_rounded,
    TaskPriority.high => Icons.keyboard_arrow_up_rounded,
    TaskPriority.urgent => Icons.priority_high_rounded,
  };

  Color _foregroundColor(bool isDark) => switch (priority) {
    TaskPriority.low =>
      isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
    TaskPriority.medium => DColors.info,
    TaskPriority.high => DColors.warmAmber,
    TaskPriority.urgent => DColors.terracotta,
  };

  Color _backgroundColor(bool isDark) => switch (priority) {
    TaskPriority.low =>
      isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle,
    TaskPriority.medium => DColors.info.withValues(alpha: isDark ? 0.18 : 0.10),
    TaskPriority.high => DColors.warmAmber.withValues(
      alpha: isDark ? 0.18 : 0.12,
    ),
    TaskPriority.urgent =>
      isDark ? DColors.terracottaDark : DColors.terracottaLight,
  };

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final fg = _foregroundColor(isDark);
    final bg = _backgroundColor(isDark);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          compact ? DSizes.borderRadiusSm + 2 : DSizes.borderRadiusMd,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              priority.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
