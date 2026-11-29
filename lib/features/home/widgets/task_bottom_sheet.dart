import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/task/edit_task.dart';
import 'package:dedo/features/task/task_detail_screen.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/utils/helper_functions.dart';

// Function to show the bottom sheet with task options
Future<void> taskOptionsBottomSheet(BuildContext context, TaskModel task) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return showModalBottomSheet(
    context: context,
    backgroundColor: isDark ? DColors.darkContainer : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle indicator
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),

            _taskOptionTile(
              context: context,
              icon: Icons.remove_red_eye_outlined,
              text: 'View Details',
              iconBgColor: Colors.purple.withValues(alpha: 0.12),
              iconColor: Colors.purple,
              onTap: () {
                Navigator.pop(context); // Close sheet
                DHelperFunctions.navigateToScreen(
                  context,
                  TaskDetailScreen(task: task),
                );
              },
            ),

            _taskOptionTile(
              context: context,
              icon: task.isCompleted ? Icons.pending_actions : Icons.check,
              text: task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
              iconBgColor: Colors.blue.withValues(alpha: 0.12),
              iconColor: Colors.blue,
              onTap: () async {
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
                if (context.mounted) {
                  Navigator.pop(context); // Close sheet
                }
              },
            ),

            _taskOptionTile(
              context: context,
              icon: Icons.edit_outlined,
              text: 'Edit Task',
              iconBgColor: Colors.orange.withValues(alpha: 0.12),
              iconColor: Colors.orange,
              onTap: () {
                Navigator.pop(context); // Close sheet
                DHelperFunctions.navigateToScreen(
                  context,
                  EditTaskScreen(task: task),
                );
              },
            ),

            _taskOptionTile(
              context: context,
              icon: Icons.delete_outline_rounded,
              text: 'Delete Task',
              iconBgColor: Colors.red.withValues(alpha: 0.12),
              iconColor: Colors.red,
              destructive: true,
              onTap: () async {
                final confirm = await DHelperFunctions.showConfirmDialog(
                  context: context,
                  title: "Delete Task",
                  message: "Are you sure you want to delete this task?",
                  confirmText: "Delete",
                  isDestructive: true,
                );
                if (confirm) {
                  if (context.mounted) {
                    context.read<TaskBloc>().add(DeleteTask(taskId: task.id!));
                  }
                }
                if (context.mounted) {
                  Navigator.pop(context); // Close sheet
                }
              },
            ),
          ],
        ),
      );
    },
  );
}

Widget _taskOptionTile({
  required BuildContext context,
  required IconData icon,
  required String text,
  required Color iconBgColor,
  required Color iconColor,
  required VoidCallback onTap,
  bool destructive = false,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;

  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color:
                      destructive
                          ? Colors.red
                          : (isDark ? Colors.white : DColors.dark),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white30 : Colors.black26,
            ),
          ],
        ),
      ),
    ),
  );
}
