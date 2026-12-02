import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/widgets/task_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Editorial task row used across Home, Tasks and Category screens.
///
/// Anatomy: inline completion toggle, title, meta pills (time, category, date)
/// and a single-line note preview. Tapping the row opens the task detail sheet.
class DTaskTile extends StatelessWidget {
  const DTaskTile({
    super.key,
    required this.task,
    this.category,
    this.onTap,
    this.showDate = false,
    this.date,
    this.margin = const EdgeInsets.only(bottom: DSizes.sm),
  });

  final TaskModel task;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final bool showDate;
  final String? date;
  final EdgeInsetsGeometry margin;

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
    final categoryColor =
        category == null ? DColors.primary : Color(category!.color);
    final taskDate = _parseDate(task.date);
    final hasTime = task.startTime.isNotEmpty;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? () => showTaskDetailSheet(context, task),
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 3.5dp left color accent strap
                Container(width: 3.5, color: categoryColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: _CompletionToggle(
                            task: task,
                            accent: categoryColor,
                            date: date,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(
                                  context,
                                ).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  decoration:
                                      task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                  color:
                                      task.isCompleted
                                          ? (isDark
                                              ? DColors.darkInkSecondary
                                              : DColors.lightInkSecondary)
                                          : (isDark
                                              ? DColors.darkInkPrimary
                                              : DColors.lightInkPrimary),
                                ),
                              ),
                              if (hasTime ||
                                  category != null ||
                                  task.isRecurring ||
                                  (!task.isRecurring && task.hasSubtasks) ||
                                  showDate) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (task.isRecurring)
                                      _MetaPill(
                                        icon: Icons.repeat_rounded,
                                        label: task.recurrenceLabel,
                                        color: DColors.primary,
                                        background: DColors.primary.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                    if (!task.isRecurring && task.hasSubtasks)
                                      _MetaPill(
                                        icon: Icons.checklist_rounded,
                                        label:
                                            '${task.completedSubtasksCount}/${task.subtasks.length}',
                                        color:
                                            task.completedSubtasksCount ==
                                                    task.subtasks.length
                                                ? DColors.forestSage
                                                : DColors.primary,
                                        background:
                                            (task.completedSubtasksCount ==
                                                        task.subtasks.length
                                                    ? DColors.forestSage
                                                    : DColors.primary)
                                                .withValues(alpha: 0.12),
                                      ),
                                    if (hasTime)
                                      _MetaPill(
                                        icon: Icons.schedule_rounded,
                                        label:
                                            task.endTime.isEmpty
                                                ? task.startTime
                                                : '${task.startTime} – ${task.endTime}',
                                      ),
                                    if (category != null)
                                      _MetaPill(
                                        icon:
                                            categoryIcons[category!.iconIndex
                                                .clamp(
                                                  0,
                                                  categoryIcons.length - 1,
                                                )],
                                        iconSize: 9,
                                        label: category!.name,
                                        color: categoryColor,
                                        background: categoryColor.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                    if (showDate && taskDate != null)
                                      _MetaPill(
                                        icon: Icons.calendar_today_rounded,
                                        label: DateFormat(
                                          'd MMM',
                                        ).format(taskDate),
                                      ),
                                  ],
                                ),
                              ],
                              if (!task.isRecurring && task.hasSubtasks) ...[
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    value: task.subtaskProgress,
                                    minHeight: 2.5,
                                    backgroundColor:
                                        isDark
                                            ? DColors.darkSurfaceSubtle
                                            : DColors.lightSurfaceSubtle,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      task.completedSubtasksCount ==
                                              task.subtasks.length
                                          ? DColors.forestSage
                                          : DColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                              if (task.note.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  task.note,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color:
                                        isDark
                                            ? DColors.darkInkSecondary
                                            : DColors.lightInkSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color:
                                isDark
                                    ? DColors.darkInkTertiary
                                    : DColors.lightInkTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular completion toggle that updates the task inline.
class _CompletionToggle extends StatelessWidget {
  const _CompletionToggle({
    required this.task,
    required this.accent,
    this.date,
  });

  final TaskModel task;
  final Color accent;
  final String? date;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: task.isCompleted ? 'Mark as pending' : 'Mark as completed',
      child: InkResponse(
        radius: 22,
        onTap: () {
          if (task.id == null) return;
          HapticFeedback.selectionClick();
          context.read<TaskBloc>().add(
            ToggleTaskCompletion(task.id!, task.isCompleted, date: date),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: task.isCompleted ? DColors.forestSage : Colors.transparent,
            border: Border.all(
              color:
                  task.isCompleted
                      ? DColors.forestSage
                      : accent.withValues(alpha: 0.55),
              width: 1.6,
            ),
          ),
          child:
              task.isCompleted
                  ? const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: Colors.white,
                  )
                  : null,
        ),
      ),
    );
  }
}

/// Small tinted metadata pill used inside task rows.
class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.color,
    this.background,
    this.iconSize = 12,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? background;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final effectiveColor =
        color ??
        (isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary);
    final effectiveBackground =
        background ??
        (isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: effectiveBackground,
        borderRadius: BorderRadius.circular(DSizes.borderRadiusSm + 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: effectiveColor),
          const SizedBox(width: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
