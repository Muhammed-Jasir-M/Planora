import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category_detail.dart';
import 'package:planora/shared/widgets/category_form_sheet.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/category_tile.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Section to display all categories as unified editorial tiles.
/// Features direct Edit and Delete icon buttons and navigates to the full-page CategoryDetailScreen.
class DAllCategoryListSection extends StatelessWidget {
  const DAllCategoryListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return DShimmer(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: DSizes.sm),
              itemCount: 6,
              itemBuilder: (context, index) => const DCategoryTileSkeleton(),
            ),
          );
        }

        if (state is CategoryError) {
          return DEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load categories',
            subtitle: state.message,
            actionLabel: 'Try again',
            onAction: () => context.read<CategoryBloc>().add(LoadCategories()),
          );
        }

        List<CategoryModel> categories = [];
        if (state is CategoryLoaded) {
          categories = state.categories;
        } else if (state is CategorySuccess) {
          categories = state.categories;
        }

        if (categories.isEmpty) {
          return const DEmptyState(
            icon: Icons.category_outlined,
            title: 'No categories yet',
            subtitle: 'Create your first category using the button below.',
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

            return RefreshIndicator(
              onRefresh: () async {
                context.read<CategoryBloc>().add(LoadCategories());
                context.read<TaskBloc>().add(RefreshAllData());
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: DSizes.sm),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final categoryTasks = tasks
                      .where((task) => task.categoryId == category.id)
                      .toList();
                  final completed = categoryTasks
                      .where((task) => task.isCompleted)
                      .length;

                  final tile = DCategoryTile(
                    category: category,
                    taskCount: categoryTasks.length,
                    completedCount: completed,
                    onTap: () => DHelperFunctions.navigateToScreen(
                      context,
                      CategoryDetailScreen(category: category),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit category',
                          iconSize: 19,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: Icon(
                            Icons.edit_outlined,
                            color: isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                          ),
                          onPressed: () => showCategoryFormSheet(
                            context,
                            category: category,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Delete category',
                          iconSize: 19,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: DColors.terracotta,
                          ),
                          onPressed: () =>
                              _confirmDelete(context, category, categoryTasks),
                        ),
                      ],
                    ),
                  );

                  return Dismissible(
                    key: ValueKey('category_swipe_${category.id}'),
                    background: Container(
                      margin: const EdgeInsets.only(bottom: DSizes.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.md,
                      ),
                      decoration: BoxDecoration(
                        color: DColors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      ),
                      alignment: Alignment.centerLeft,
                      child: const Icon(
                        Icons.edit_outlined,
                        color: DColors.primary,
                      ),
                    ),
                    secondaryBackground: Container(
                      margin: const EdgeInsets.only(bottom: DSizes.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: DSizes.md,
                      ),
                      decoration: BoxDecoration(
                        color: DColors.terracotta.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      ),
                      alignment: Alignment.centerRight,
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: DColors.terracotta,
                      ),
                    ),
                    confirmDismiss: (direction) async {
                      if (direction == DismissDirection.startToEnd) {
                        showCategoryFormSheet(context, category: category);
                        return false;
                      }
                      await _confirmDelete(context, category, categoryTasks);
                      return false;
                    },
                    child: tile,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    CategoryModel category,
    List<TaskModel> categoryTasks,
  ) async {
    final hasTasks = categoryTasks.isNotEmpty;
    final confirmed = await DConfirmDialog.show(
      context: context,
      title: 'Delete "${category.name}"?',
      message: hasTasks
          ? 'This category has ${categoryTasks.length} assigned task(s). Deleting it will unassign them.'
          : 'Are you sure you want to delete this category?',
      confirmLabel: 'Delete',
      isDestructive: true,
      icon: Icons.delete_forever_rounded,
    );

    if (confirmed == true && context.mounted) {
      context.read<CategoryBloc>().add(DeleteCategory(category.id));
    }
  }
}
