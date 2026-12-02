import 'package:intl/intl.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/subtask_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/focus/widgets/focus_timer_sheet.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/edit_task.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/priority_badge.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the editorial task detail sheet for [task].
Future<void> showTaskDetailSheet(BuildContext context, TaskModel task) {
  final isDark = DHelperFunctions.isDarkMode(context);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => TaskDetailSheet(task: task),
  );
}

/// Bottom sheet with task overview, schedule details and actions.
class TaskDetailSheet extends StatelessWidget {
  const TaskDetailSheet({super.key, required this.task});

  final TaskModel task;

  CategoryModel? _findCategory(BuildContext context) {
    final state = context.read<CategoryBloc>().state;
    final List<CategoryModel> categories =
        state is CategoryLoaded
            ? state.categories
            : (state is CategorySuccess ? state.categories : const []);
    if (categories.isEmpty) return null;
    for (final category in categories) {
      if (category.id == task.categoryId) return category;
    }
    for (final category in categories) {
      if (category.color == task.color) return category;
    }
    return null;
  }

  TaskModel _latestTask(TaskState state) {
    if (state is TaskDataLoaded) {
      for (final item in state.tasks) {
        if (item.id == task.id) return item;
      }
    } else if (state is TaskSuccess) {
      for (final item in state.tasks) {
        if (item.id == task.id) return item;
      }
    }
    return task;
  }

  Future<void> _toggleCompletion(
    BuildContext context,
    TaskModel current,
  ) async {
    if (current.id == null) return;
    final confirm = await DHelperFunctions.showConfirmDialog(
      context: context,
      title: current.isCompleted ? 'Mark as Pending?' : 'Mark as Completed?',
      message:
          current.isCompleted
              ? 'Do you want to change this task status back to pending?'
              : 'Do you want to mark this task as completed?',
      confirmText: current.isCompleted ? 'Mark Pending' : 'Mark Completed',
    );
    if (!confirm || !context.mounted) return;
    HapticFeedback.selectionClick();
    context.read<TaskBloc>().add(
      ToggleTaskCompletion(current.id!, current.isCompleted),
    );
  }

  Future<void> _deleteTask(BuildContext context) async {
    final confirm = await DHelperFunctions.showConfirmDialog(
      context: context,
      title: 'Delete Task',
      message: 'Are you sure you want to delete this task?',
      confirmText: 'Delete',
      isDestructive: true,
    );
    if (!confirm || !context.mounted) return;
    final navigator = Navigator.of(context);
    final taskBloc = context.read<TaskBloc>();
    navigator.pop();
    taskBloc.add(DeleteTask(taskId: task.id!));
  }

  void _editTask(BuildContext context) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => EditTaskScreen(task: task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = _findCategory(context);

    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final current = _latestTask(state);
        final isDark = DHelperFunctions.isDarkMode(context);
        final categoryColor =
            category == null ? DColors.primary : Color(category.color);

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                0,
                DSizes.defaultSpace,
                DSizes.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: DSizes.sm,
                    runSpacing: DSizes.xs,
                    children: [
                      _StatusPill(isCompleted: current.isCompleted),
                      if (current.isRecurring)
                        _RecurrencePill(label: current.recurrenceLabel),
                      if (category != null)
                        _CategoryPill(
                          name: category.name,
                          color: categoryColor,
                          icon:
                              categoryIcons[category.iconIndex.clamp(
                                0,
                                categoryIcons.length - 1,
                              )],
                        ),
                      DPriorityBadge(
                        priority: current.priorityLevel,
                        compact: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    current.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration:
                          current.isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                    ),
                  ),
                  if (current.note.isNotEmpty) ...[
                    const SizedBox(height: DSizes.sm),
                    Text(
                      current.note,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                        color:
                            isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: DSizes.lg),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DSizes.md,
                      vertical: DSizes.xs,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isDark
                              ? DColors.darkSurfaceSubtle
                              : DColors.lightSurfaceSubtle,
                      borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      border: Border.all(
                        color:
                            isDark ? DColors.darkBorder : DColors.lightBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.calendar_today_rounded,
                          label: 'Date',
                          value:
                              current.date.isEmpty ? 'Not set' : current.date,
                        ),
                        const _DetailDivider(),
                        _DetailRow(
                          icon: Icons.schedule_rounded,
                          label: 'Time',
                          value:
                              current.startTime.isEmpty
                                  ? 'Not set'
                                  : current.endTime.isEmpty
                                  ? current.startTime
                                  : '${current.startTime} – ${current.endTime}',
                        ),
                        const _DetailDivider(),
                        _DetailRow(
                          icon: Icons.notifications_none_rounded,
                          label: 'Reminder',
                          value:
                              current.remind == 0
                                  ? 'None'
                                  : '${current.remind} minutes before',
                        ),
                        if (current.isRecurring) ...[
                          const _DetailDivider(),
                          _DetailRow(
                            icon: Icons.repeat_rounded,
                            label: 'Repeats',
                            value: current.recurrenceLabel,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (current.id != null) ...[
                    const SizedBox(height: DSizes.md),
                    _SubtasksSection(task: current),
                  ],
                  const SizedBox(height: DSizes.lg),
                  DButton(
                    btnTitle:
                        current.isCompleted
                            ? 'Mark as Pending'
                            : 'Mark as Completed',
                    icon:
                        current.isCompleted
                            ? Icons.pending_actions_rounded
                            : Icons.check_circle_outline_rounded,
                    width: double.infinity,
                    btnColor:
                        current.isCompleted
                            ? DColors.warmAmber
                            : DColors.forestSage,
                    onTap: () => _toggleCompletion(context, current),
                  ),
                  Builder(
                    builder: (context) {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final parsedDate = DHelperFunctions.parseDate(
                        current.date,
                      );
                      final isOverdue =
                          !current.isCompleted &&
                          !current.isRecurring &&
                          parsedDate != null &&
                          parsedDate.isBefore(today);
                      if (!isOverdue) return const SizedBox.shrink();

                      void rescheduleTo(DateTime target) {
                        HapticFeedback.lightImpact();
                        final formatted = DateFormat(
                          'dd/MM/yyyy',
                        ).format(target);
                        context.read<TaskBloc>().add(
                          UpdateTask(
                            current.copyWith(
                              date: formatted,
                              updatedAt: DateTime.now().toIso8601String(),
                            ),
                          ),
                        );
                      }

                      final isDarkSheet = DHelperFunctions.isDarkMode(context);
                      return Container(
                        margin: const EdgeInsets.only(top: DSizes.md),
                        padding: const EdgeInsets.all(DSizes.md),
                        decoration: BoxDecoration(
                          color:
                              isDarkSheet
                                  ? DColors.darkSurfaceSubtle
                                  : DColors.lightSurfaceSubtle,
                          borderRadius: BorderRadius.circular(
                            DSizes.cardRadius,
                          ),
                          border: Border.all(
                            color:
                                isDarkSheet
                                    ? DColors.darkBorder
                                    : DColors.lightBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.event_repeat_rounded,
                                  size: 16,
                                  color: DColors.terracotta,
                                ),
                                const SizedBox(width: DSizes.xs),
                                Text(
                                  'Quick Reschedule',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelMedium?.copyWith(
                                    color: DColors.terracotta,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: DSizes.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => rescheduleTo(today),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          isDarkSheet
                                              ? DColors.darkInkPrimary
                                              : DColors.lightInkPrimary,
                                      side: BorderSide(
                                        color:
                                            isDarkSheet
                                                ? DColors.darkBorder
                                                : DColors.lightBorder,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          DSizes.borderRadiusMd,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Today',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: DSizes.xs),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed:
                                        () => rescheduleTo(
                                          today.add(const Duration(days: 1)),
                                        ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          isDarkSheet
                                              ? DColors.darkInkPrimary
                                              : DColors.lightInkPrimary,
                                      side: BorderSide(
                                        color:
                                            isDarkSheet
                                                ? DColors.darkBorder
                                                : DColors.lightBorder,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          DSizes.borderRadiusMd,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Tomorrow',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: DSizes.xs),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed:
                                        () => rescheduleTo(
                                          today.add(const Duration(days: 7)),
                                        ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor:
                                          isDarkSheet
                                              ? DColors.darkInkPrimary
                                              : DColors.lightInkPrimary,
                                      side: BorderSide(
                                        color:
                                            isDarkSheet
                                                ? DColors.darkBorder
                                                : DColors.lightBorder,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          DSizes.borderRadiusMd,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'Next Week',
                                      style: TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: DSizes.sm + 2),
                  Row(
                    children: [
                      Expanded(
                        child: DButton(
                          btnTitle: 'Edit',
                          icon: Icons.edit_outlined,
                          width: double.infinity,
                          btnColor:
                              isDark
                                  ? DColors.darkSurfaceSubtle
                                  : DColors.lightSurfaceSubtle,
                          textColor:
                              isDark
                                  ? DColors.darkInkPrimary
                                  : DColors.lightInkPrimary,
                          iconColor:
                              isDark
                                  ? DColors.darkInkPrimary
                                  : DColors.lightInkPrimary,
                          showBorder: true,
                          onTap: () => _editTask(context),
                        ),
                      ),
                      const SizedBox(width: DSizes.sm),
                      Expanded(
                        child: DButton(
                          btnTitle: 'Focus',
                          icon: Icons.timer_outlined,
                          width: double.infinity,
                          btnColor: DColors.primary.withValues(alpha: 0.14),
                          textColor: DColors.primary,
                          iconColor: DColors.primary,
                          onTap: () {
                            Navigator.of(context).pop();
                            showFocusTimerSheet(context, initialTask: current);
                          },
                        ),
                      ),
                      const SizedBox(width: DSizes.sm),
                      Expanded(
                        child: DButton(
                          btnTitle: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          width: double.infinity,
                          btnColor: DColors.terracotta.withValues(alpha: 0.12),
                          textColor: DColors.terracotta,
                          iconColor: DColors.terracotta,
                          onTap: () => _deleteTask(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isCompleted});

  final bool isCompleted;
  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? DColors.forestSage : DColors.warmAmber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle_rounded
                : Icons.pending_actions_rounded,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            isCompleted ? 'Completed' : 'Pending',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecurrencePill extends StatelessWidget {
  const _RecurrencePill({required this.label});

  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: DColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.repeat_rounded, size: 14, color: DColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: DColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.name, required this.color, this.icon});

  final String name;
  final Color color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? Icons.circle, size: icon != null ? 12 : 8, color: color),
          const SizedBox(width: 6),
          Text(
            name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: DColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            ),
            child: Icon(icon, size: 17, color: DColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color:
                        isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();
  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return Divider(
      height: 1,
      thickness: 0.6,
      color: isDark ? DColors.darkDivider : DColors.lightDivider,
    );
  }
}

class _SubtasksSection extends StatefulWidget {
  const _SubtasksSection({required this.task});

  final TaskModel task;

  @override
  State<_SubtasksSection> createState() => _SubtasksSectionState();
}

class _SubtasksSectionState extends State<_SubtasksSection> {
  static const int _collapsedLimit = 3;
  bool _showAll = false;

  Future<void> _openSubtaskSheet(
    BuildContext context, {
    SubtaskModel? existing,
  }) async {
    final taskId = widget.task.id;
    if (taskId == null) return;
    final isEditing = existing != null;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (ctx) => _SubtaskFormSheet(
            initialTitle: existing?.title ?? '',
            isEditing: isEditing,
          ),
    );

    if (result == null || result.isEmpty || !context.mounted) return;
    HapticFeedback.selectionClick();
    if (isEditing) {
      if (existing.id != null && result != existing.title) {
        context.read<TaskBloc>().add(
          UpdateSubtaskTitle(
            taskId: taskId,
            subtaskId: existing.id!,
            title: result,
          ),
        );
      }
    } else {
      context.read<TaskBloc>().add(AddSubtask(taskId: taskId, title: result));
    }
  }

  Future<void> _confirmDeleteSubtask(
    BuildContext context,
    SubtaskModel subtask,
  ) async {
    final subId = subtask.id;
    final taskId = widget.task.id;
    if (subId == null || taskId == null) return;

    final confirmed = await DHelperFunctions.showConfirmDialog(
      context: context,
      title: 'Delete Subtask',
      message: 'Are you sure you want to delete "${subtask.title}"?',
      confirmText: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    HapticFeedback.selectionClick();
    context.read<TaskBloc>().add(
      DeleteSubtask(taskId: taskId, subtaskId: subId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final subtasks = widget.task.subtasks;
    final completedCount = widget.task.completedSubtasksCount;
    final totalCount = subtasks.length;
    final progress = widget.task.subtaskProgress;
    final allDone = totalCount > 0 && completedCount == totalCount;
    final hasOverflow = totalCount > _collapsedLimit;
    final visibleSubtasks =
        hasOverflow && !_showAll
            ? subtasks.take(_collapsedLimit).toList()
            : subtasks;

    return Container(
      padding: const EdgeInsets.all(DSizes.sm + 4),
      decoration: BoxDecoration(
        color: isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.checklist_rounded,
                size: 18,
                color: allDone ? DColors.forestSage : DColors.primary,
              ),
              const SizedBox(width: DSizes.sm),
              Expanded(
                child: Row(
                  children: [
                    Text(
                      'Checklist',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (totalCount > 0) ...[
                      const SizedBox(width: DSizes.sm),
                      Text(
                        '$completedCount/$totalCount',
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(
                          color: allDone ? DColors.forestSage : DColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _openSubtaskSheet(context),
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Add subtask'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DColors.primary,
                  backgroundColor: DColors.primary.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: DColors.primary.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: DSizes.sm + 2,
                    vertical: DSizes.xs,
                  ),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  ),
                ),
              ),
            ],
          ),
          if (totalCount > 0) ...[
            const SizedBox(height: DSizes.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor:
                    isDark ? DColors.darkBorder : DColors.lightBorder,
                valueColor: AlwaysStoppedAnimation<Color>(
                  allDone ? DColors.forestSage : DColors.primary,
                ),
              ),
            ),
            const SizedBox(height: DSizes.sm),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: visibleSubtasks.length,
              proxyDecorator: (child, index, animation) {
                return Material(
                  color: Colors.transparent,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  child: child,
                );
              },
              onReorder: (oldIndex, newIndex) {
                if (widget.task.id == null) return;
                HapticFeedback.selectionClick();
                context.read<TaskBloc>().add(
                  ReorderSubtasks(
                    taskId: widget.task.id!,
                    oldIndex: oldIndex,
                    newIndex: newIndex,
                  ),
                );
              },
              itemBuilder: (context, i) {
                final sub = visibleSubtasks[i];
                return Column(
                  key: ValueKey(sub.id ?? 'sub_${i}_${sub.title}'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (i > 0) const _DetailDivider(),
                    _SubtaskItemRow(
                      index: i,
                      subtask: sub,
                      isDark: isDark,
                      onToggle: () {
                        final subId = sub.id;
                        if (subId == null || widget.task.id == null) return;
                        HapticFeedback.selectionClick();
                        context.read<TaskBloc>().add(
                          ToggleSubtaskCompletion(
                            taskId: widget.task.id!,
                            subtaskId: subId,
                            isCompleted: sub.isCompleted,
                          ),
                        );
                      },
                      onRename: () => _openSubtaskSheet(context, existing: sub),
                      onDelete: () => _confirmDeleteSubtask(context, sub),
                    ),
                  ],
                );
              },
            ),
            if (hasOverflow) ...[
              const _DetailDivider(),
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _showAll = !_showAll);
                },
                borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: DSizes.xs + 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showAll
                            ? 'Show less'
                            : 'Show ${totalCount - _collapsedLimit} more',
                        style: Theme.of(
                          context,
                        ).textTheme.labelMedium?.copyWith(
                          color: DColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: DSizes.xs),
                      Icon(
                        _showAll
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: DColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ] else ...[
            const SizedBox(height: DSizes.xs),
            Text(
              'Break this task down into smaller checklist steps.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color:
                    isDark
                        ? DColors.darkInkSecondary
                        : DColors.lightInkSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubtaskFormSheet extends StatefulWidget {
  const _SubtaskFormSheet({
    required this.initialTitle,
    required this.isEditing,
  });

  final String initialTitle;
  final bool isEditing;

  @override
  State<_SubtaskFormSheet> createState() => _SubtaskFormSheetState();
}

class _SubtaskFormSheetState extends State<_SubtaskFormSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialTitle,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        DSizes.defaultSpace,
        DSizes.xs,
        DSizes.defaultSpace,
        DSizes.lg + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing ? 'Edit Subtask' : 'Add Subtask',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: DSizes.md),
          DTextFormField(
            controller: _controller,
            title: 'Subtask title',
            hintText: 'e.g. Pack passport',
            prefixIcon: Icons.checklist_rounded,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: DSizes.lg),
          DButton(
            btnTitle: widget.isEditing ? 'Save Changes' : 'Add Subtask',
            icon: widget.isEditing ? Icons.check_rounded : Icons.add_rounded,
            width: double.infinity,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}

class _SubtaskItemRow extends StatelessWidget {
  const _SubtaskItemRow({
    required this.index,
    required this.subtask,
    required this.isDark,
    required this.onToggle,
    required this.onRename,
    required this.onDelete,
  });

  final int index;
  final SubtaskModel subtask;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DSizes.xs),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: DSizes.xs),
              child: Icon(
                Icons.drag_indicator_rounded,
                size: 16,
                color:
                    isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
              ),
            ),
          ),
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Icon(
                subtask.isCompleted
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                size: 20,
                color:
                    subtask.isCompleted
                        ? DColors.forestSage
                        : (isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary),
              ),
            ),
          ),
          const SizedBox(width: DSizes.sm),
          Expanded(
            child: InkWell(
              onTap: onRename,
              borderRadius: BorderRadius.circular(DSizes.borderRadiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  subtask.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    decoration:
                        subtask.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                    color:
                        subtask.isCompleted
                            ? (isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary)
                            : null,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit subtask',
            onPressed: onRename,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.edit_outlined,
              size: 16,
              color:
                  isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
            ),
          ),
          IconButton(
            tooltip: 'Delete subtask',
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.close_rounded,
              size: 17,
              color:
                  isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
