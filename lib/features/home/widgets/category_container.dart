import 'package:dedo/features/category/category.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:flutter/material.dart';

/// A custom category progress display tile.
/// Redesigned to show a neutral theme-appropriate card container and uses the category's custom color
/// as the progress bar color and title text accent color.
class DCategoryContainer extends StatelessWidget {
  // The category to display
  final CategoryModel category;

  // Total number of tasks in this category
  final int taskCount;

  // Number of completed tasks in this category
  final int completedTasks;

  // Progress value (0.0 to 1.0) for the progress bar
  final double progress;

  // Optional tap callback
  final VoidCallback? onTap;

  const DCategoryContainer({
    super.key,
    required this.category,
    required this.taskCount,
    required this.progress,
    required this.completedTasks,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Color(category.color);

    return GestureDetector(
      // Invoke onTap callback when container is tapped
      onTap: onTap,
      child: Container(
        width: 176,
        margin: const EdgeInsets.only(right: DSizes.sm),
        padding: const EdgeInsets.all(DSizes.md),
        decoration: BoxDecoration(
          color: isDark ? DColors.darkContainer : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow:
              isDark
                  ? null
                  : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
          border: Border.all(
            color: accentColor.withValues(alpha: isDark ? 0.35 : 0.22),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(
                      alpha: isDark ? 0.22 : 0.14,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    CategoryScreen.categoryIcons[category.iconIndex],
                    color: accentColor,
                    size: 19,
                  ),
                ),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: DSizes.xs),

            // Task Count text using standard Theme color
            Text(
              '$completedTasks/$taskCount tasks done',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark ? Colors.white60 : DColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),

            // Progress bar and completed status
            LinearProgressIndicator(
              value: progress,
              backgroundColor: accentColor.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              minHeight: 6,
              borderRadius: BorderRadius.circular(10),
            ),
            const SizedBox(height: DSizes.xs),
            // Text showing how many tasks completed out of total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
