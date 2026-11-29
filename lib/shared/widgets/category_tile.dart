import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Standard editorial category row used across Home, Categories and pickers.
class DCategoryTile extends StatelessWidget {
  const DCategoryTile({
    super.key,
    required this.category,
    this.taskCount = 0,
    this.completedCount = 0,
    this.subtitle,
    this.showSubtitle = true,
    this.onTap,
    this.trailing,
    this.showChevron = true,
    this.margin = const EdgeInsets.only(bottom: DSizes.sm),
  });

  final CategoryModel category;
  final int taskCount;
  final int completedCount;
  final String? subtitle;
  final bool showSubtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showChevron;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final color = Color(category.color);
    final iconIndex = category.iconIndex.clamp(0, categoryIcons.length - 1);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:
              onTap == null
                  ? null
                  : () {
                    HapticFeedback.selectionClick();
                    onTap!();
                  },
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DSizes.sm + 2,
              DSizes.sm + 2,
              DSizes.sm,
              DSizes.sm + 2,
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  ),
                  child: Icon(categoryIcons[iconIndex], color: color, size: 20),
                ),
                const SizedBox(width: DSizes.sm + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (showSubtitle) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle ??
                              (taskCount == 0
                                  ? 'No tasks yet'
                                  : '$completedCount of $taskCount tasks done'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.labelMedium?.copyWith(
                            color:
                                isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (showChevron)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color:
                        isDark
                            ? DColors.darkInkTertiary
                            : DColors.lightInkTertiary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact tinted category grid tile used by category pickers and sheets.
class DCategoryGridTile extends StatelessWidget {
  const DCategoryGridTile({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.color);
    final iconIndex = category.iconIndex.clamp(0, categoryIcons.length - 1);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.xs,
            vertical: DSizes.sm,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
            border: Border.all(
              color: isSelected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(categoryIcons[iconIndex], color: color, size: 22),
              const SizedBox(height: DSizes.xs + 2),
              Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
