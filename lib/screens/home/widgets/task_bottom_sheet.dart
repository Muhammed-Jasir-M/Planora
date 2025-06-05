import 'dart:ui';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/models/task_model.dart';
import 'package:dedo/screens/task_form/edit_task.dart';
import 'package:dedo/utils/helper_functions.dart';

// Function to show the bottom sheet with task options
Future<void> taskOptionsBottomSheet(BuildContext context, TaskModel task) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,  // Make background transparent for glass effect
    barrierColor: Colors.transparent,     // No dimming on background
    isScrollControlled: true,
    builder: (_) {
      return Stack(
        children: [
          // Background blur and dim layer behind the sheet
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: double.infinity,
<<<<<<< Updated upstream
              color: Colors.grey.withValues(alpha: 0.5),
=======
              color: Colors.black.withOpacity(0.05),  // Light overlay color for subtle dimming
>>>>>>> Stashed changes
            ),
          ),

          // Glassmorphic Bottom Sheet container aligned at the bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(25),  // Rounded top corners
              ),
              child: DContainer(
                padding: const EdgeInsets.symmetric(vertical: 16),
<<<<<<< Updated upstream
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(25),
=======
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2), // Semi-transparent white for glass effect
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(25),
                  ),
                  border: Border.all(color: Colors.white.withOpacity(0.3)), // Border with opacity
>>>>>>> Stashed changes
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Button to toggle task completion status
                    _glassButton(
<<<<<<< Updated upstream
                      context: context,
                      icon:
                          task.isCompleted
                              ? Icons.pending_actions
                              : Icons.check,
                      text:
                          task.isCompleted
                              ? 'Mark as Pending'
                              : 'Mark as Completed',
=======
                      context,
                      icon: task.isCompleted ? Icons.pending_actions : Icons.check,
                      text: task.isCompleted ? 'Mark as Pending' : 'Mark as Completed',
>>>>>>> Stashed changes
                      onTap: () {
                        context.read<TaskBloc>().add(
                          ToggleTaskCompletion(task.id!, task.isCompleted),
                        );
                        Navigator.pop(context);
                      },
                    ),

<<<<<<< Updated upstream
=======
                    // Button to edit the task
>>>>>>> Stashed changes
                    _glassButton(
                      context: context,
                      icon: Icons.edit,
                      text: 'Edit Task',
                      onTap: () {
                        DHelperFunctions.navigateToScreen(
                          context,
                          EditTaskScreen(task: task),
                        );
                      },
                    ),

<<<<<<< Updated upstream
=======
                    // Button to delete the current task
>>>>>>> Stashed changes
                    _glassButton(
                      context: context,
                      icon: Icons.delete,
                      text: "Delete ${task.repeat != 'None' ? 'this' : ''} Task",
                      textColor: Colors.red,
                      iconColor: Colors.red,
                      onTap: () {
                        context.read<TaskBloc>().add(
                          DeleteTask(taskId: task.id!),
                        );
                        Navigator.pop(context);
                      },
                    ),

<<<<<<< Updated upstream
=======
                    // If task repeats, show button to delete all repeating tasks
>>>>>>> Stashed changes
                    if (task.repeat != 'None')
                      _glassButton(
                        context: context,
                        icon: Icons.delete_sweep,
                        text: 'Delete All Repeating Task',
                        textColor: Colors.red,
                        iconColor: Colors.red,
                        onTap: () {
                          context.read<TaskBloc>().add(
                            DeleteTask(
                              taskId: task.id!,
                              deleteAllRepeatTasks: true,
                            ),
                          );
                          Navigator.pop(context);
                        },
                      ),

                    const SizedBox(height: 4),

<<<<<<< Updated upstream
=======
                    // Button to close the bottom sheet
>>>>>>> Stashed changes
                    _glassButton(
                      context: context,
                      icon: Icons.close,
                      text: 'Close',
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

<<<<<<< Updated upstream
Widget _glassButton({
  required BuildContext context,
=======
// Custom styled button widget used in the bottom sheet
Widget _glassButton(
  BuildContext context, {
>>>>>>> Stashed changes
  required IconData icon,
  required String text,
  required VoidCallback onTap,
  Color textColor = Colors.black,
  Color iconColor = Colors.black,
  EdgeInsetsGeometry? padding,
  margin,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding:
          padding ?? const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      margin: margin ?? const EdgeInsets.symmetric(vertical: 4, horizontal: 20),
      decoration: BoxDecoration(
<<<<<<< Updated upstream
        color: Colors.white.withValues(alpha: 0.15),
=======
        color: Colors.white.withOpacity(0.15),  // Semi-transparent background
>>>>>>> Stashed changes
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 16),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 16, color: textColor)),
          ),
        ],
      ),
    ),
  );
}
