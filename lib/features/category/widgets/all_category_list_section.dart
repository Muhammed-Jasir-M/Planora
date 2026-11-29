import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category_detail.dart';
import 'package:dedo/features/category/widgets/category_item.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/confirm_dialog.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Section to display all categories in a list
/// Handles loading, error states, and deletion guarded by DConfirmDialog.
class DAllCategoryListSection extends StatelessWidget {
  final ValueChanged<CategoryModel> onEditCategory;

  const DAllCategoryListSection({super.key, required this.onEditCategory});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is CategoryError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: DColors.terracotta),
            ),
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

            return ListView.builder(
              padding: const EdgeInsets.only(bottom: DSizes.xl),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final categoryTasks =
                    tasks.where((t) => t.categoryId == category.id).toList();

                return GestureDetector(
                  onTap:
                      () => DHelperFunctions.navigateToScreen(
                        context,
                        CategoryDetailScreen(category: category),
                      ),
                  child: CategoryItem(
                    category: category,
                    taskCount: categoryTasks.length,
                    onEdit: () => onEditCategory(category),
                    onDelete: () async {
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
                        context.read<CategoryBloc>().add(
                          DeleteCategory(category.id),
                        );
                        context.read<TaskBloc>().add(LoadTasks());
                      }
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
