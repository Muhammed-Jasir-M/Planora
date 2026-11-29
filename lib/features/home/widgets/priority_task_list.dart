import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/task/tasks_screen.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:dedo/shared/widgets/section_heading.dart';
import 'package:dedo/shared/widgets/task_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Priority Action List for Home screen.
/// Displays Overdue tasks first, followed by Today's pending tasks, and upcoming tasks.
class DPriorityTaskList extends StatelessWidget {
  const DPriorityTaskList({super.key});

  DateTime? _parseDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, taskState) {
        if (taskState is TaskLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        List<TaskModel> allTasks = [];
        if (taskState is TaskDataLoaded) {
          allTasks = taskState.tasks;
        } else if (taskState is TaskSuccess) {
          allTasks = taskState.tasks;
        }

        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);
        final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);

        // Separate pending tasks into overdue, today, and upcoming
        final pendingTasks = allTasks.where((t) => !t.isCompleted).toList();

        final overdueTasks = <TaskModel>[];
        final todayTasks = <TaskModel>[];
        final upcomingTasks = <TaskModel>[];

        for (final task in pendingTasks) {
          final date = _parseDate(task.date);
          if (date == null) {
            upcomingTasks.add(task);
          } else if (date.isBefore(startOfToday)) {
            overdueTasks.add(task);
          } else if (date.isAfter(endOfToday)) {
            upcomingTasks.add(task);
          } else {
            todayTasks.add(task);
          }
        }

        // Sort overdue tasks oldest first
        overdueTasks.sort((a, b) {
          final da = _parseDate(a.date) ?? DateTime(2000);
          final db = _parseDate(b.date) ?? DateTime(2000);
          return da.compareTo(db);
        });

        // Combine prioritized tasks: overdue -> today -> upcoming
        final priorityTasks =
            [...overdueTasks, ...todayTasks, ...upcomingTasks].take(5).toList();

        return BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, catState) {
            List<CategoryModel> categories = [];
            if (catState is CategoryLoaded) {
              categories = catState.categories;
            } else if (catState is CategorySuccess) {
              categories = catState.categories;
            }

            CategoryModel? getCategory(String? categoryId) {
              if (categoryId == null) return null;
              final match = categories.where((c) => c.id == categoryId);
              return match.isEmpty ? null : match.first;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DSectionHeading(
                  title: 'Priority Tasks',
                  buttontitle: 'View all (${allTasks.length})',
                  showActionbutton: allTasks.isNotEmpty,
                  onPressed:
                      () => DHelperFunctions.navigateToScreen(
                        context,
                        const TasksScreen(),
                      ),
                ),
                const SizedBox(height: DSizes.xs),

                if (priorityTasks.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: DSizes.md),
                    decoration: BoxDecoration(
                      color: isDark ? DColors.cardDark : DColors.cardLight,
                      borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      border: Border.all(
                        color:
                            isDark ? DColors.darkBorder : DColors.lightBorder,
                        width: 1.0,
                      ),
                    ),
                    child: const DEmptyState(
                      icon: Icons.task_alt_rounded,
                      title: 'All caught up!',
                      subtitle: 'You have no pending tasks right now.',
                      compact: true,
                    ),
                  )
                else ...[
                  ...priorityTasks.map((task) {
                    final cat = getCategory(task.categoryId);
                    return DTaskTile(task: task, category: cat, showDate: true);
                  }),
                  if (pendingTasks.length > 5) ...[
                    const SizedBox(height: DSizes.xs),
                    Center(
                      child: TextButton.icon(
                        onPressed:
                            () => DHelperFunctions.navigateToScreen(
                              context,
                              const TasksScreen(),
                            ),
                        icon: const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: DColors.primary,
                        ),
                        label: Text(
                          'View all ${pendingTasks.length} pending tasks',
                          style: const TextStyle(
                            color: DColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            );
          },
        );
      },
    );
  }
}
