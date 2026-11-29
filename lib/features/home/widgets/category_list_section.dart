import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/category_detail.dart';
import 'package:dedo/features/home/widgets/category_container.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Widget that displays a horizontal list of categories with progress info.
/// Handles loading, error, and empty states using BlocBuilder.
class DCategoryListSection extends StatelessWidget {
  const DCategoryListSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    // BlocBuilder listens to category state to display categories or loading/error UI
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        if (state is CategoryLoading) {
          // Show loading spinner while categories load
          return const SizedBox(
            height: 125,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is CategoryError) {
          // Show error message if categories failed to load
          return SizedBox(
            height: 125,
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: DColors.terracotta,
                        size: 28,
                      ),
                      const SizedBox(height: DSizes.xs),
                      Text(
                        'Failed to load categories',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: DColors.terracotta,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: DColors.terracotta.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        // Safely extract categories from successful states
        List<CategoryModel> categories = [];
        if (state is CategoryLoaded) {
          categories = state.categories;
        } else if (state is CategorySuccess) {
          categories = state.categories;
        }

        if (categories.isEmpty) {
          // Show placeholder if no categories exist
          return SizedBox(
            height: 125,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 36,
                    color:
                        isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                  ),
                  const SizedBox(height: DSizes.xs),
                  Text(
                    'No categories found',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color:
                          isDark
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Nested BlocBuilder to get tasks for displaying category progress info
        return BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            List<TaskModel> tasks = [];
            if (taskState is TaskDataLoaded) {
              tasks = taskState.tasks;
            } else if (taskState is TaskSuccess) {
              tasks = taskState.tasks;
            }

            // Horizontal scrollable list showing category containers with task completion stats
            return SizedBox(
              height: 125,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];

                  // Filter tasks that belong to this category
                  final categoryTasks =
                      tasks
                          .where((task) => task.categoryId == category.id)
                          .toList();

                  final totalTasks = categoryTasks.length;

                  // Count how many tasks are completed for progress indicator
                  final completedTasks =
                      categoryTasks.where((task) => task.isCompleted).length;

                  // Calculate progress ratio to show visually
                  final double progress =
                      totalTasks == 0 ? 0 : completedTasks / totalTasks;

                  return DCategoryContainer(
                    category: category,
                    taskCount: totalTasks,
                    completedTasks: completedTasks,
                    progress: progress,
                    onTap: () {
                      // Navigate to detailed view for tapped category
                      DHelperFunctions.navigateToScreen(
                        context,
                        CategoryDetailScreen(category: category),
                      );
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
