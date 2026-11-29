import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Tactile card displaying task completion progress broken down by category.
class DCategoryBreakdownCard extends StatelessWidget {
  const DCategoryBreakdownCard({
    super.key,
    required this.categories,
    required this.tasks,
  });

  final List<CategoryModel> categories;
  final List<TaskModel> tasks;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    // Compute progress per category
    final breakdown =
        categories
            .map((cat) {
              final catTasks =
                  tasks.where((t) => t.categoryId == cat.id).toList();
              final total = catTasks.length;
              final completed = catTasks.where((t) => t.isCompleted).length;
              final pending = total - completed;
              final ratio = total == 0 ? 0.0 : completed / total;
              return (
                category: cat,
                total: total,
                completed: completed,
                pending: pending,
                ratio: ratio,
              );
            })
            .where((item) => item.total > 0)
            .toList()
          ..sort((a, b) {
            // Prioritize categories with pending tasks (actionable priority)
            final pendingComp = b.pending.compareTo(a.pending);
            if (pendingComp != 0) return pendingComp;
            return b.total.compareTo(a.total);
          });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Category Breakdown',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                '${breakdown.length} active',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (breakdown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No category tasks recorded in this period',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isDark
                            ? DColors.darkInkTertiary
                            : DColors.lightInkTertiary,
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: breakdown.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final item = breakdown[index];
                final cat = item.category;
                final catColor = Color(cat.color);
                final icon =
                    cat.iconIndex < categoryIcons.length
                        ? categoryIcons[cat.iconIndex]
                        : FontAwesomeIcons.folder;
                final pct = (item.ratio * 100).round();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: FaIcon(icon, size: 12, color: catColor),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            cat.name,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${item.completed}/${item.total} ($pct%)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color:
                                isDark
                                    ? DColors.darkInkSecondary
                                    : DColors.lightInkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: item.ratio,
                        minHeight: 6,
                        backgroundColor:
                            isDark
                                ? DColors.darkBorder.withValues(alpha: 0.5)
                                : DColors.lightBorder.withValues(alpha: 0.5),
                        valueColor: AlwaysStoppedAnimation<Color>(catColor),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
