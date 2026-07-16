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
        width: 160,
        margin: const EdgeInsets.only(left: DSizes.xs, right: DSizes.sm),
        padding: const EdgeInsets.all(DSizes.md),
        decoration: BoxDecoration(
          color: isDark ? DColors.darkContainer : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
          border: Border.all(
            color: isDark ? accentColor.withValues(alpha: 0.25) : accentColor.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Name in Category's Color Accent
                Text(
                  category.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: DSizes.xs),

                // Task Count text using standard Theme color
                Text(
                  '$taskCount Tasks',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white60 : DColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
            const SizedBox(height: DSizes.md),

            // Progress bar and completed status
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: isDark ? Colors.white12 : Colors.black12,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: DSizes.xs),
                // Text showing how many tasks completed out of total
                Text(
                  '$completedTasks of $taskCount completed',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark ? Colors.white38 : Colors.black54,
                        fontSize: 10,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
