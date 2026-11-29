import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/task/task_detail_screen.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// A custom task tile widget showing task summary info.
class DTaskTile extends StatelessWidget {
  const DTaskTile({super.key, required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: DSizes.sm), // Spacing below tile
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        boxShadow:
            isDark
                ? null
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sleek colored vertical capsule on the left
            Container(
              width: 5,
              margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: Color(task.color),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            // Main Content Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Title row with eye icon button
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : DColors.dark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(
                            Icons.remove_red_eye_outlined,
                            size: 20,
                            color: isDark ? Colors.white60 : Colors.black45,
                          ),
                          onPressed: () {
                            DHelperFunctions.navigateToScreen(
                              context,
                              TaskDetailScreen(task: task),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: DSizes.xs),

                    // Time range and minimal status chip
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                        const SizedBox(width: DSizes.xs),
                        Text(
                          "${task.startTime} - ${task.endTime}",
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: isDark ? Colors.white70 : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const Spacer(),

                        // Status chip (minimal styled pill)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                task.isCompleted
                                    ? const Color(
                                      0x1F4CAF50,
                                    ) // Tinted green background
                                    : const Color(
                                      0x1FFF9800,
                                    ), // Tinted orange background
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color:
                                  task.isCompleted
                                      ? const Color(0x7F4CAF50)
                                      : const Color(0x7FFF9800),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                task.isCompleted
                                    ? Icons.check_circle_outline
                                    : Icons.pending_actions_outlined,
                                size: 14,
                                color:
                                    task.isCompleted
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFFFF9800),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                task.isCompleted ? "Completed" : "Pending",
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color:
                                      task.isCompleted
                                          ? const Color(0xFF4CAF50)
                                          : const Color(0xFFFF9800),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    if (task.note.isNotEmpty) ...[
                      const SizedBox(height: DSizes.sm),
                      // 2-line preview of the note with ellipsis overflow
                      Text(
                        task.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              isDark ? Colors.white54 : DColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
