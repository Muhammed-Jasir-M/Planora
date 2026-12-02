import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/task/add_task.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/widgets/task_detail_sheet.dart';

/// Consolidated editorial card that groups all daily activities, habits,
/// and day-specific recurring routines for the selected calendar date.
class DailyRoutineCard extends StatefulWidget {
  const DailyRoutineCard({
    super.key,
    required this.selectedDate,
    required this.tasks,
    this.categories = const [],
    this.onAddRoutine,
  });

  final DateTime selectedDate;
  final List<TaskModel> tasks;
  final List<CategoryModel> categories;
  final VoidCallback? onAddRoutine;

  @override
  State<DailyRoutineCard> createState() => _DailyRoutineCardState();
}

class _DailyRoutineCardState extends State<DailyRoutineCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;

  String _dayHeading(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) {
      return "Today's Schedule";
    }
    if (target == today.add(const Duration(days: 1))) {
      return "Tomorrow's Schedule";
    }
    if (target == today.subtract(const Duration(days: 1))) {
      return "Yesterday's Schedule";
    }
    return '${DateFormat('EEEE').format(date)} Schedule';
  }

  CategoryModel? _categoryFor(TaskModel task) {
    if (task.categoryId == null) return null;
    for (final c in widget.categories) {
      if (c.id == task.categoryId) return c;
    }
    return null;
  }

  void _openAddRoutine() {
    if (widget.onAddRoutine != null) {
      widget.onAddRoutine!();
    } else {
      DHelperFunctions.navigateToScreen(
        context,
        const AddTaskScreen(initialRecurrenceType: 'daily'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final dateStr = DateFormat('dd/MM/yyyy').format(widget.selectedDate);

    final totalTasksInApp = widget.tasks;
    final dayTasks =
        widget.tasks.where((t) => t.matchesDate(widget.selectedDate)).toList();

    // Sort chronologically ascending by start time (06:30 AM -> 07:00 AM -> ... -> 10:30 PM), all-day at top (-1)
    dayTasks.sort((a, b) {
      final ta = DHelperFunctions.parseTimeToMinutes(a.startTime);
      final tb = DHelperFunctions.parseTimeToMinutes(b.startTime);
      final cmp = ta.compareTo(tb);
      if (cmp != 0) return cmp;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
    );
    final isPastDate = target.isBefore(today);

    // 1. If user has never created any tasks across the app
    if (totalTasksInApp.isEmpty) {
      return _buildZeroStateCard(context, isDark, isPastDate: isPastDate);
    }

    // 2. If user has tasks, but none match the selected day (e.g. rest day on weekends)
    if (dayTasks.isEmpty) {
      return _buildRestDayCard(context, isDark, isPastDate: isPastDate);
    }

    // 3. User has tasks/routines active for the selected date
    final completedCount = dayTasks.where((t) => t.isCompleted).length;
    final totalCount = dayTasks.length;
    final ratio = totalCount > 0 ? (completedCount / totalCount) : 0.0;
    final allDone = completedCount == totalCount;

    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final cardBg = isDark ? DColors.cardDark : DColors.cardLight;

    return Container(
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color:
              allDone ? DColors.forestSage.withValues(alpha: 0.4) : borderColor,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header strap indicating routine completion accent
          Container(
            height: 3,
            color: allDone ? DColors.forestSage : DColors.primary,
          ),

          // Header area: Title, progress text, quick add, expand/collapse chevron
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isExpanded = !_isExpanded);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: (allDone
                                  ? DColors.forestSage
                                  : DColors.primary)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(
                            DSizes.borderRadiusMd,
                          ),
                        ),
                        child: Icon(
                          allDone
                              ? Icons.task_alt_rounded
                              : Icons.repeat_rounded,
                          size: 18,
                          color: allDone ? DColors.forestSage : DColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _dayHeading(widget.selectedDate),
                              style: Theme.of(
                                context,
                              ).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              allDone
                                  ? 'All completed! Fantastic consistency.'
                                  : '$completedCount of $totalCount completed • ${(ratio * 100).toInt()}%',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color:
                                    allDone
                                        ? DColors.forestSage
                                        : (isDark
                                            ? DColors.darkInkSecondary
                                            : DColors.lightInkSecondary),
                                fontWeight:
                                    allDone
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Expand / Collapse Chevron
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 22,
                        color:
                            isDark
                                ? DColors.darkInkTertiary
                                : DColors.lightInkTertiary,
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 5,
                      backgroundColor:
                          isDark
                              ? DColors.darkSurfaceSubtle
                              : DColors.lightSurfaceSubtle,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        allDone ? DColors.forestSage : DColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Collapsible Checklist Area
          if (_isExpanded) ...[
            Divider(height: 1, thickness: 1, color: borderColor),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dayTasks.length,
              separatorBuilder:
                  (context, index) => Divider(
                    height: 1,
                    thickness: 0.8,
                    indent: 48,
                    color: borderColor.withValues(alpha: 0.6),
                  ),
              itemBuilder: (context, index) {
                final task = dayTasks[index];
                final category = _categoryFor(task);
                final categoryColor =
                    category == null ? DColors.primary : Color(category.color);

                return _RoutineItemTile(
                  task: task,
                  dateStr: dateStr,
                  category: category,
                  categoryColor: categoryColor,
                  isDark: isDark,
                  onToggle: () {
                    if (task.id == null) return;
                    HapticFeedback.selectionClick();
                    context.read<TaskBloc>().add(
                      ToggleTaskCompletion(
                        task.id!,
                        task.isCompleted,
                        date: task.isRecurring ? dateStr : null,
                      ),
                    );
                  },
                  onTap: () => showTaskDetailSheet(context, task),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  /// Empty state when user has never set up habits
  Widget _buildZeroStateCard(
    BuildContext context,
    bool isDark, {
    bool isPastDate = false,
  }) {
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final cardBg = isDark ? DColors.cardDark : DColors.cardLight;

    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: DColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set Up Today\'s Schedule',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Track workouts, tasks, habits, and meetings in one unified schedule.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!isPastDate) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: const BorderSide(color: DColors.primary, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                ),
              ),
              onPressed: _openAddRoutine,
              child: const Text('Set Up', style: TextStyle(fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }

  /// Context-aware banner when today has no scheduled routines (e.g. rest day)
  Widget _buildRestDayCard(
    BuildContext context,
    bool isDark, {
    bool isPastDate = false,
  }) {
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final cardBg = isDark ? DColors.cardDark : DColors.cardLight;

    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.spa_outlined,
            size: 18,
            color:
                isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No tasks scheduled for this day • Rest day 🌿',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color:
                    isDark
                        ? DColors.darkInkSecondary
                        : DColors.lightInkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (!isPastDate)
            InkWell(
              onTap: _openAddRoutine,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  '+ Add Activity',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: DColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Single compact activity row inside the Daily Routine checklist
class _RoutineItemTile extends StatelessWidget {
  const _RoutineItemTile({
    required this.task,
    required this.dateStr,
    required this.category,
    required this.categoryColor,
    required this.isDark,
    required this.onToggle,
    required this.onTap,
  });

  final TaskModel task;
  final String dateStr;
  final CategoryModel? category;
  final Color categoryColor;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasTime = task.startTime.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular completion toggle
              Semantics(
                button: true,
                label:
                    task.isCompleted ? 'Mark as pending' : 'Mark as completed',
                child: InkResponse(
                  radius: 20,
                  onTap: onToggle,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          task.isCompleted
                              ? DColors.forestSage
                              : Colors.transparent,
                      border: Border.all(
                        color:
                            task.isCompleted
                                ? DColors.forestSage
                                : (isDark
                                    ? DColors.darkBorder
                                    : DColors.lightBorder),
                        width: 1.6,
                      ),
                    ),
                    child:
                        task.isCompleted
                            ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            )
                            : null,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Title & pills
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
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
                        (!task.isRecurring && task.hasSubtasks)) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 5,
                        runSpacing: 2,
                        children: [
                          if (hasTime)
                            _SubtlePill(
                              icon: Icons.schedule_rounded,
                              label:
                                  task.endTime.isEmpty
                                      ? task.startTime
                                      : '${task.startTime} – ${task.endTime}',
                              isDark: isDark,
                            ),
                          if (task.isRecurring)
                            _SubtlePill(
                              icon: Icons.repeat_rounded,
                              label: task.recurrenceLabel,
                              color: DColors.primary,
                              background: DColors.primary.withValues(
                                alpha: 0.1,
                              ),
                              isDark: isDark,
                            ),
                          if (!task.isRecurring && task.hasSubtasks)
                            _SubtlePill(
                              icon: Icons.checklist_rounded,
                              label:
                                  '${task.completedSubtasksCount}/${task.subtasks.length}',
                              color:
                                  task.completedSubtasksCount ==
                                          task.subtasks.length
                                      ? DColors.forestSage
                                      : DColors.primary,
                              background: (task.completedSubtasksCount ==
                                          task.subtasks.length
                                      ? DColors.forestSage
                                      : DColors.primary)
                                  .withValues(alpha: 0.1),
                              isDark: isDark,
                            ),
                          if (category != null)
                            _SubtlePill(
                              icon:
                                  categoryIcons[category!.iconIndex.clamp(
                                    0,
                                    categoryIcons.length - 1,
                                  )],
                              label: category!.name,
                              color: categoryColor,
                              background: categoryColor.withValues(alpha: 0.1),
                              isDark: isDark,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 4),

              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color:
                    isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubtlePill extends StatelessWidget {
  const _SubtlePill({
    required this.icon,
    required this.label,
    required this.isDark,
    this.color,
    this.background,
  });

  final IconData icon;
  final String label;
  final bool isDark;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ??
        (isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary);
    final effectiveBg =
        background ??
        (isDark ? DColors.darkSurfaceSubtle : DColors.lightSurfaceSubtle);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: effectiveColor),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
