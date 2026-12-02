import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/main/main_page.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/edit_task.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/task_tile.dart';

/// Contextual list of overdue tasks for the Home screen.
/// Renders nothing (SizedBox.shrink) when there are no overdue tasks.
class DOverdueTaskList extends StatelessWidget {
  const DOverdueTaskList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, taskState) {
        List<TaskModel> allTasks = [];
        if (taskState is TaskDataLoaded) {
          allTasks = taskState.tasks;
        } else if (taskState is TaskSuccess) {
          allTasks = taskState.tasks;
        }

        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);

        // Find overdue one-off tasks (recurring habits do not accumulate overdue state)
        final overdueTasks =
            allTasks.where((task) {
              if (task.isCompleted || task.isRecurring) return false;
              final date = DHelperFunctions.parseDate(task.date);
              return date != null && date.isBefore(startOfToday);
            }).toList();

        // If no overdue tasks, return zero-height shrink widget
        if (overdueTasks.isEmpty) {
          return const SizedBox.shrink();
        }

        // Sort overdue tasks oldest first (most urgently overdue at the top)
        overdueTasks.sort((a, b) {
          final da = DHelperFunctions.parseDate(a.date) ?? DateTime(2000);
          final db = DHelperFunctions.parseDate(b.date) ?? DateTime(2000);
          final cmp = da.compareTo(db);
          if (cmp != 0) return cmp;
          return DHelperFunctions.parseTimeToMinutes(
            a.startTime,
          ).compareTo(DHelperFunctions.parseTimeToMinutes(b.startTime));
        });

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
                  title: 'Overdue (${overdueTasks.length})',
                  textColor: DColors.terracotta,
                  buttontitle: 'View All',
                  showActionbutton: true,
                  onPressed: () => MainPage.switchTab(context, 1),
                ),
                const SizedBox(height: DSizes.xs),
                ...overdueTasks.take(5).map((task) {
                  final cat = getCategory(task.categoryId);
                  return DTaskTile(
                    task: task,
                    category: cat,
                    showDate: true,
                    onEdit:
                        () => DHelperFunctions.navigateToScreen(
                          context,
                          EditTaskScreen(task: task),
                        ),
                    onDelete:
                        task.id == null
                            ? null
                            : () => context.read<TaskBloc>().add(
                              DeleteTask(taskId: task.id!),
                            ),
                    onToggle:
                        task.id == null
                            ? null
                            : () => context.read<TaskBloc>().add(
                              ToggleTaskCompletion(task.id!, task.isCompleted),
                            ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}
