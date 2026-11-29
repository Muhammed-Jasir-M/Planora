import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category_detail.dart';
import 'package:dedo/features/category/widgets/category_form_sheet.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/category_tile.dart';
import 'package:dedo/shared/widgets/confirm_dialog.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _CategoryAction { edit, delete }

/// Section to display all categories as unified editorial tiles.
/// Handles loading, error states, and deletion guarded by DConfirmDialog.
class DAllCategoryListSection extends StatelessWidget {
  const DAllCategoryListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const Center(child: CircularProgressIndicator());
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

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: DSizes.sm),
                  child: Text(
                    '${categories.length} '
                    '${categories.length == 1 ? 'category' : 'categories'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color:
                          DHelperFunctions.isDarkMode(context)
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: DSizes.sm),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final categoryTasks =
                          tasks
                              .where((task) => task.categoryId == category.id)
                              .toList();
                      final completed =
                          categoryTasks
                              .where((task) => task.isCompleted)
                              .length;

                      return DCategoryTile(
                        category: category,
                        taskCount: categoryTasks.length,
                        completedCount: completed,
                        onTap:
                            () => DHelperFunctions.navigateToScreen(
                              context,
                              CategoryDetailScreen(category: category),
                            ),
                        trailing: _CategoryMenuButton(
                          onEdit:
                              () => showCategoryFormSheet(
                                context,
                                category: category,
                              ),
                          onDelete:
                              () => _confirmDelete(
                                context,
                                category,
                                categoryTasks,
                              ),
                        ),
                      );
                    },
                  ),
                ),
              ],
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
      message:
          hasTasks
              ? 'This category has ${categoryTasks.length} assigned task(s). Deleting it will unassign them.'
              : 'Are you sure you want to delete this category?',
      confirmLabel: 'Delete Category',
      isDestructive: true,
      icon: Icons.delete_forever_rounded,
    );

    if (confirmed == true && context.mounted) {
      context.read<CategoryBloc>().add(DeleteCategory(category.id));
      context.read<TaskBloc>().add(LoadTasks());
    }
  }
}

class _CategoryMenuButton extends StatelessWidget {
  const _CategoryMenuButton({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return PopupMenuButton<_CategoryAction>(
      tooltip: 'Category options',
      padding: EdgeInsets.zero,
      splashRadius: 18,
      icon: Icon(
        Icons.more_horiz_rounded,
        size: 20,
        color: isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
      ),
      onSelected: (action) {
        switch (action) {
          case _CategoryAction.edit:
            onEdit();
            break;
          case _CategoryAction.delete:
            onDelete();
            break;
        }
      },
      itemBuilder:
          (context) => const [
            PopupMenuItem(
              value: _CategoryAction.edit,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 18, color: DColors.primary),
                  SizedBox(width: DSizes.sm),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: _CategoryAction.delete,
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: DColors.terracotta,
                  ),
                  SizedBox(width: DSizes.sm),
                  Text('Delete', style: TextStyle(color: DColors.terracotta)),
                ],
              ),
            ),
          ],
    );
  }
}
