import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/task/edit_task.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    // Look up the category using Task's categoryId
    final categoryState = context.read<CategoryBloc>().state;
    String categoryName = "Uncategorized";
    Color categoryColor = Color(task.color);

    if (categoryState is CategoryLoaded) {
      final category = categoryState.categories.firstWhere(
        (c) => c.id == task.categoryId,
        orElse:
            () => categoryState.categories.firstWhere(
              (c) => c.color == task.color,
              orElse: () => categoryState.categories.first,
            ),
      );
      categoryName = category.name;
      categoryColor = Color(category.color);
    }

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskSuccess) {
          Navigator.pop(context); // Go back if deleted or toggled
        }
      },
      child: Scaffold(
        appBar: DAppBar(
          showBackArrow: true,
          title: Text(
            "Task Details",
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(DSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 2. Task Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? DColors.darkContainer : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color:
                        isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.05),
                  ),
                  boxShadow:
                      isDark
                          ? null
                          : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Pill & Category Pill row inside the card
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                task.isCompleted
                                    ? const Color(0x1F4CAF50)
                                    : const Color(0x1FFF9800),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color:
                                  task.isCompleted
                                      ? const Color(0x7F4CAF50)
                                      : const Color(0x7FFF9800),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                task.isCompleted
                                    ? Icons.check_circle
                                    : Icons.pending_actions,
                                size: 16,
                                color:
                                    task.isCompleted
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFFFF9800),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                task.isCompleted ? "Completed" : "Pending",
                                style: TextStyle(
                                  color:
                                      task.isCompleted
                                          ? const Color(0xFF4CAF50)
                                          : const Color(0xFFFF9800),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: categoryColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            categoryName,
                            style: TextStyle(
                              color: categoryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (task.note.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        task.note,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color:
                              isDark ? Colors.white70 : DColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                    const Divider(height: 32, thickness: 0.5),

                    // Time Details
                    _buildDetailRow(
                      context,
                      icon: Icons.calendar_today_outlined,
                      label: "Date",
                      value: task.date,
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      context,
                      icon: Icons.access_time_outlined,
                      label: "Time Range",
                      value: "${task.startTime} - ${task.endTime}",
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      context,
                      icon: Icons.notifications_none_outlined,
                      label: "Reminder",
                      value:
                          task.remind == 0
                              ? "None"
                              : "${task.remind} minutes before",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 3. Mark Completion Action Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final confirm = await DHelperFunctions.showConfirmDialog(
                      context: context,
                      title:
                          task.isCompleted
                              ? "Mark as Pending?"
                              : "Mark as Completed?",
                      message:
                          task.isCompleted
                              ? "Are you sure you want to mark this task as pending?"
                              : "Are you sure you want to mark this task as completed?",
                    );
                    if (confirm) {
                      if (context.mounted) {
                        context.read<TaskBloc>().add(
                          ToggleTaskCompletion(task.id!, task.isCompleted),
                        );
                      }
                    }
                  },
                  icon: Icon(
                    task.isCompleted
                        ? Icons.pending_actions_outlined
                        : Icons.check_circle_outline,
                    color: Colors.white,
                  ),
                  label: Text(
                    task.isCompleted ? "Mark as Pending" : "Mark as Completed",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        task.isCompleted
                            ? const Color(0xFFFF9800)
                            : const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: DSizes.md),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        DHelperFunctions.navigateToScreen(
                          context,
                          EditTaskScreen(task: task),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text("Edit"),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        side: BorderSide(
                          color: isDark ? Colors.white24 : Colors.black12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm =
                            await DHelperFunctions.showConfirmDialog(
                              context: context,
                              title: "Delete Task",
                              message:
                                  "Are you sure you want to delete this task?",
                              confirmText: "Delete",
                              isDestructive: true,
                            );
                        if (confirm && context.mounted) {
                          context.read<TaskBloc>().add(
                            DeleteTask(taskId: task.id!),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text("Delete"),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        minimumSize: const Size.fromHeight(50),
                        side: BorderSide(
                          color: Colors.red.withValues(alpha: 0.35),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: DColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: DColors.primary),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : DColors.dark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
