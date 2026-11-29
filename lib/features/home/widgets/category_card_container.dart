import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category_detail.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Tactile container card for Categories on Home.
/// Lists top 3 categories prioritized by pending tasks, with an expandable 'Show more' toggle.
class DCategoryCardContainer extends StatefulWidget {
  const DCategoryCardContainer({super.key});

  @override
  State<DCategoryCardContainer> createState() => _DCategoryCardContainerState();
}

class _DCategoryCardContainerState extends State<DCategoryCardContainer> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, catState) {
        if (catState is CategoryLoading) {
          return Container(
            height: 90,
            decoration: BoxDecoration(
              color: isDark ? DColors.cardDark : DColors.cardLight,
              borderRadius: BorderRadius.circular(DSizes.cardRadius),
              border: Border.all(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                width: 1.0,
              ),
            ),
            child: const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        List<CategoryModel> categories = [];
        if (catState is CategoryLoaded) {
          categories = catState.categories;
        } else if (catState is CategorySuccess) {
          categories = catState.categories;
        }

        if (categories.isEmpty) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: DSizes.md),
            decoration: BoxDecoration(
              color: isDark ? DColors.cardDark : DColors.cardLight,
              borderRadius: BorderRadius.circular(DSizes.cardRadius),
              border: Border.all(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                width: 1.0,
              ),
            ),
            child: const DEmptyState(
              icon: Icons.category_outlined,
              title: 'No categories yet',
              subtitle: 'Create a category to group and track your tasks.',
              compact: true,
            ),
          );
        }

        return BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            List<TaskModel> tasks = [];
            if (taskState is TaskDataLoaded) {
              tasks = taskState.tasks;
            } else if (taskState is TaskSuccess) {
              tasks = taskState.tasks;
            }

            // Calculate pending tasks per category and sort by pending tasks descending
            final categoryWithPending =
                categories.map((cat) {
                    final pendingCount =
                        tasks
                            .where(
                              (t) => t.categoryId == cat.id && !t.isCompleted,
                            )
                            .length;
                    final totalCount =
                        tasks.where((t) => t.categoryId == cat.id).length;
                    return (
                      category: cat,
                      pendingCount: pendingCount,
                      totalCount: totalCount,
                    );
                  }).toList()
                  ..sort((a, b) => b.pendingCount.compareTo(a.pendingCount));

            final initialCount = 3;
            final hasMore = categoryWithPending.length > initialCount;
            final displayedCategories =
                _isExpanded
                    ? categoryWithPending
                    : categoryWithPending.take(initialCount).toList();

            return Container(
              decoration: BoxDecoration(
                color: isDark ? DColors.cardDark : DColors.cardLight,
                borderRadius: BorderRadius.circular(DSizes.cardRadius),
                border: Border.all(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: 1.0,
                ),
              ),
              child: Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: displayedCategories.length,
                    separatorBuilder:
                        (context, index) => Divider(
                          height: 1,
                          thickness: 0.8,
                          color:
                              isDark
                                  ? DColors.darkBorder.withValues(alpha: 0.5)
                                  : DColors.lightBorder.withValues(alpha: 0.6),
                        ),
                    itemBuilder: (context, index) {
                      final item = displayedCategories[index];
                      final cat = item.category;
                      final pending = item.pendingCount;
                      final total = item.totalCount;

                      final icon =
                          cat.iconIndex < categoryIcons.length
                              ? categoryIcons[cat.iconIndex]
                              : FontAwesomeIcons.folder;

                      return InkWell(
                        onTap:
                            () => DHelperFunctions.navigateToScreen(
                              context,
                              CategoryDetailScreen(category: cat),
                            ),
                        borderRadius: BorderRadius.vertical(
                          top:
                              index == 0
                                  ? Radius.circular(DSizes.cardRadius)
                                  : Radius.zero,
                          bottom:
                              (index == displayedCategories.length - 1 &&
                                      !hasMore)
                                  ? Radius.circular(DSizes.cardRadius)
                                  : Radius.zero,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DSizes.md,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              // Category Icon with Color Circle
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Color(
                                    cat.color,
                                  ).withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: FaIcon(
                                    icon,
                                    size: 16,
                                    color: Color(cat.color),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DSizes.sm),

                              // Name & Total Tasks
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cat.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$total tasks total',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall?.copyWith(
                                        color:
                                            isDark
                                                ? DColors.darkInkSecondary
                                                : DColors.lightInkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Pending Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      pending > 0
                                          ? (isDark
                                              ? DColors.warmAmber.withValues(
                                                alpha: 0.16,
                                              )
                                              : DColors.warmAmber.withValues(
                                                alpha: 0.12,
                                              ))
                                          : (isDark
                                              ? DColors.forestSage.withValues(
                                                alpha: 0.16,
                                              )
                                              : DColors.forestSage.withValues(
                                                alpha: 0.12,
                                              )),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  pending > 0 ? '$pending pending' : 'All done',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        pending > 0
                                            ? DColors.warmAmber
                                            : DColors.forestSage,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color:
                                    isDark
                                        ? DColors.darkInkSecondary
                                        : DColors.lightInkSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Show More / Show Less Toggle
                  if (hasMore) ...[
                    Divider(
                      height: 1,
                      thickness: 0.8,
                      color:
                          isDark
                              ? DColors.darkBorder.withValues(alpha: 0.5)
                              : DColors.lightBorder.withValues(alpha: 0.6),
                    ),
                    InkWell(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(DSizes.cardRadius),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isExpanded
                                  ? 'Show less'
                                  : 'Show more (${categoryWithPending.length - initialCount})',
                              style: Theme.of(
                                context,
                              ).textTheme.labelMedium?.copyWith(
                                color: DColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _isExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: DColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
