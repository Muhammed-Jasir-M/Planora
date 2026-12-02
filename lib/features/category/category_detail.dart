import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';
import 'package:planora/shared/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class CategoryDetailScreen extends StatelessWidget {
  final CategoryModel category;

  // Constructor requiring a category object
  const CategoryDetailScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: category.name,
        showBackArrow: true,
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return DShimmer(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.defaultSpace,
                  DSizes.sm,
                  DSizes.defaultSpace,
                  DSizes.lg,
                ),
                itemCount: 5,
                itemBuilder: (context, index) => const DTaskTileSkeleton(),
              ),
            );
          }

          if (state is TaskError) {
            return DEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load tasks',
              subtitle: state.message,
              actionLabel: 'Try again',
              onAction: () => context.read<TaskBloc>().add(LoadTasks()),
            );
          }

          List<TaskModel> tasks = [];
          if (state is TaskDataLoaded) {
            tasks = state.tasks;
          } else if (state is TaskSuccess) {
            tasks = state.tasks;
          }

          final filteredTasks =
              tasks.where((task) => task.categoryId == category.id).toList();

          if (filteredTasks.isEmpty) {
            return const DEmptyState(
              icon: Icons.task_alt_rounded,
              title: 'No tasks in this category',
              subtitle: 'Tasks assigned to this category will appear here.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              DSizes.sm,
              DSizes.defaultSpace,
              DSizes.lg,
            ),
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];

              return AnimationConfiguration.staggeredList(
                position: index,
                child: SlideAnimation(
                  child: FadeInAnimation(
                    child: DTaskTile(
                      task: task,
                      category: category,
                      showDate: true,
                      onToggle:
                          task.id == null
                              ? null
                              : () => context.read<TaskBloc>().add(
                                ToggleTaskCompletion(
                                  task.id!,
                                  task.isCompleted,
                                ),
                              ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
