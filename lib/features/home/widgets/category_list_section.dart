import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category_detail.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/category_tile.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Vertical editorial category list used on the Home screen.
/// Shows a short preview of categories without progress bars.
class DCategoryListSection extends StatelessWidget {
  const DCategoryListSection({super.key, this.maxItems = 4});

  final int maxItems;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          return const SizedBox(
            height: 72,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is CategoryError) {
          return SizedBox(
            height: 72,
            child: Center(
              child: Text(
                state.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: DColors.terracotta),
              ),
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
            subtitle: 'Create a category to group and track your tasks.',
            compact: true,
          );
        }

        final visibleCategories = categories.take(maxItems).toList();

        return BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            List<TaskModel> tasks = [];
            if (taskState is TaskDataLoaded) {
              tasks = taskState.tasks;
            } else if (taskState is TaskSuccess) {
              tasks = taskState.tasks;
            }

            return Column(
              children:
                  visibleCategories.map((category) {
                    final categoryTasks =
                        tasks
                            .where((task) => task.categoryId == category.id)
                            .toList();
                    final completed =
                        categoryTasks.where((task) => task.isCompleted).length;

                    return DCategoryTile(
                      category: category,
                      taskCount: categoryTasks.length,
                      completedCount: completed,
                      onTap:
                          () => DHelperFunctions.navigateToScreen(
                            context,
                            CategoryDetailScreen(category: category),
                          ),
                    );
                  }).toList(),
            );
          },
        );
      },
    );
  }
}
