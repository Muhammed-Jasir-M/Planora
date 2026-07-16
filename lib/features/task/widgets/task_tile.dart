import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/features/task/widgets/task_detail_bottom_sheet.dart';
import 'package:flutter/material.dart';

/// A custom task tile widget showing task summary info:
/// - Title with an eye icon button to open detailed view.
/// - Time range and completion status chip.
/// - A single-line truncated note preview.
///
/// Uses a neutral card background with a colored left border accent matching the task's category.
class DTaskTile extends StatelessWidget {
  const DTaskTile({
    super.key,
    required this.title,
    required this.note,
    required this.startTime,
    required this.endTime,
    required this.date,
    required this.remind,
    required this.color,
    required this.isCompleted,
  });

  final String title, note;
  final String startTime, endTime, date;
  final int remind;
  final int color;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: DSizes.sm), // Spacing below tile
      decoration: BoxDecoration(
        color: isDark ? DColors.darkContainer : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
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
                color: Color(color),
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
                            title,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                            // Show modal bottom sheet with detailed task info
                            showModalBottomSheet(
                              context: context,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              backgroundColor: isDark ? DColors.dark : DColors.light,
                              isScrollControlled: true,
                              builder:
                                  (_) => TaskDetailBottomSheet(
                                    title: title,
                                    note: note,
                                    startTime: startTime,
                                    endTime: endTime,
                                    date: date,
                                    remind: remind,
                                    isCompleted: isCompleted,
                                  ),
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
                          "$startTime - $endTime",
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                            color: isCompleted
                                ? const Color(0x1F4CAF50) // Tinted green background
                                : const Color(0x1FFF9800), // Tinted orange background
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isCompleted
                                  ? const Color(0x7F4CAF50)
                                  : const Color(0x7FFF9800),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isCompleted ? Icons.check_circle_outline : Icons.pending_actions_outlined,
                                size: 14,
                                color: isCompleted
                                    ? const Color(0xFF4CAF50)
                                    : const Color(0xFFFF9800),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isCompleted ? "Completed" : "Pending",
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isCompleted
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

                    if (note.isNotEmpty) ...[
                      const SizedBox(height: DSizes.sm),
                      // Single-line preview of the note with ellipsis overflow
                      Text(
                        note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark ? Colors.white54 : DColors.textSecondary,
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
