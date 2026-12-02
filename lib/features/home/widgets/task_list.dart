import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/task_tile.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:intl/intl.dart';

class DTaskList extends StatelessWidget {
  const DTaskList({
    super.key,
    required this.selectedDate,
    required this.currentFilter,
    required this.searchQuery,
    required this.currentSort,
  });

  final DateTime selectedDate; // Currently selected date for filtering tasks
  final TaskFilter
  currentFilter; // Current filter for task status (all, pending, completed)
  final String searchQuery; // Current search string for filtering tasks by text
  final SortOption currentSort; // Current sort option for task list ordering

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        // Show content-shaped skeletons while tasks are loading
        if (state is TaskLoading) {
          return const DTaskListSkeleton(itemCount: 4);
        }

        // Show error message if tasks failed to load
        if (state is TaskError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: DSizes.md),
            child: DEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load tasks',
              subtitle: state.message,
              compact: true,
            ),
          );
        }

        List<TaskModel> tasks = [];
        if (state is TaskDataLoaded) {
          tasks = state.tasks;
        } else if (state is TaskSuccess) {
          tasks = state.tasks;
        }

        // Filter and sort tasks based on current filter/sort/search
        final filteredTasks = filterAndSortTasks(tasks);

        // If no tasks after filtering, show empty state UI
        if (filteredTasks.isEmpty) {
          return const DEmptyState(
            icon: Icons.checklist_rounded,
            title: "No tasks found",
            subtitle: "You're all caught up! Add a new task to get started.",
            compact: true,
          );
        }

        // Display filtered and sorted task list with animation
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredTasks.length,
          itemBuilder: (context, index) {
            final task = filteredTasks[index];

            return AnimationConfiguration.staggeredList(
              position: index,
              child: SlideAnimation(
                child: FadeInAnimation(
                  child: DTaskTile(
                    task: task,
                    category: _categoryFor(context, task),
                    onToggle: task.id == null
                        ? null
                        : () => context.read<TaskBloc>().add(
                            ToggleTaskCompletion(
                              task.id!,
                              task.isCompleted,
                              date: DateFormat('dd/MM/yyyy')
                                  .format(selectedDate),
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Resolves the task's category for the inline category pill.
  CategoryModel? _categoryFor(BuildContext context, TaskModel task) {
    if (task.categoryId == null) return null;
    final state = context.read<CategoryBloc>().state;
    final List<CategoryModel> categories = state is CategoryLoaded
        ? state.categories
        : (state is CategorySuccess ? state.categories : const []);
    for (final category in categories) {
      if (category.id == task.categoryId) return category;
    }
    return null;
  }

  // Function to filter and sort tasks based on date, filter, search, and sort options
  List<TaskModel> filterAndSortTasks(List<TaskModel> tasks) {
    // Filter tasks by selected date (supports one-off tasks and recurring habit schedules)
    var filteredTasks = tasks
        .where((task) => task.matchesDate(selectedDate))
        .toList();

    // Filter tasks based on completion status if filter applied
    if (currentFilter == TaskFilter.pending) {
      filteredTasks = filteredTasks.where((task) => !task.isCompleted).toList();
    } else if (currentFilter == TaskFilter.completed) {
      filteredTasks = filteredTasks.where((task) => task.isCompleted).toList();
    }

    // Filter tasks by search query if not empty (search in title or note)
    if (searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks
          .where(
            (task) =>
                task.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                task.note.toLowerCase().contains(searchQuery.toLowerCase()),
          )
          .toList();
    }

    // Sort filtered tasks based on currentSort option
    switch (currentSort) {
      case SortOption.newest:
        filteredTasks.sort(
          (a, b) =>
              DHelperFunctions.parseTimeToMinutes(b.startTime)
                  .compareTo(DHelperFunctions.parseTimeToMinutes(a.startTime)),
        );
        break;
      case SortOption.oldest:
        filteredTasks.sort(
          (a, b) =>
              DHelperFunctions.parseTimeToMinutes(a.startTime)
                  .compareTo(DHelperFunctions.parseTimeToMinutes(b.startTime)),
        );
        break;
      case SortOption.titleAsc:
        filteredTasks.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortOption.titleDesc:
        filteredTasks.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SortOption.priorityHighToLow:
        filteredTasks.sort((a, b) {
          final cmp = b.priority.compareTo(a.priority);
          return cmp != 0
              ? cmp
              : DHelperFunctions.parseTimeToMinutes(
                  a.startTime,
                ).compareTo(DHelperFunctions.parseTimeToMinutes(b.startTime));
        });
        break;
      case SortOption.priorityLowToHigh:
        filteredTasks.sort((a, b) {
          final cmp = a.priority.compareTo(b.priority);
          return cmp != 0
              ? cmp
              : DHelperFunctions.parseTimeToMinutes(
                  a.startTime,
                ).compareTo(DHelperFunctions.parseTimeToMinutes(b.startTime));
        });
        break;
    }

    return filteredTasks;
  }
}
