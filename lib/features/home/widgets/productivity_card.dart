import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Neutral editorial productivity summary card for the Home screen.
/// Replaces the previous full-cyan hero with a tactile surface card.
class DProductivityCard extends StatelessWidget {
  const DProductivityCard({
    super.key,
    required this.username,
    required this.tasks,
    required this.streakDays,
  });

  final String username;
  final List<TaskModel> tasks;
  final int streakDays;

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
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final todayTasks = tasks.where((task) => task.date == today).toList();
    final completed = todayTasks.where((task) => task.isCompleted).length;
    final total = todayTasks.length;
    final pending = total - completed;
    final progress = total == 0 ? 0.0 : completed / total;

    final todayDate = DateTime.now();
    final startOfToday = DateTime(
      todayDate.year,
      todayDate.month,
      todayDate.day,
    );
    final overdue =
        tasks.where((task) {
          if (task.isCompleted) return false;
          final date = _parseDate(task.date);
          return date != null && date.isBefore(startOfToday);
        }).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: DColors.primary.withValues(alpha: 0.15),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: DColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color:
                            isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (streakDays > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: DColors.warmAmber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 15,
                        color: DColors.warmAmber,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$streakDays day${streakDays == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: DColors.warmAmber,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: DSizes.md),
          Text(
            DateFormat('EEEE, d MMMM').format(DateTime.now()),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$completed',
                style: TextStyle(
                  fontSize: 32,
                  height: 1.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color:
                      isDark ? DColors.darkInkPrimary : DColors.lightInkPrimary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 3, left: 4),
                child: Text(
                  total == 0 ? 'no tasks today' : 'of $total tasks done',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: DColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: DColors.primary.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(DColors.primary),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:
                  isDark
                      ? DColors.darkSurfaceSubtle
                      : DColors.lightSurfaceSubtle,
              borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
              border: Border.all(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                width: 1.0,
              ),
            ),
            child: Row(
              children: [
                _Metric(
                  label: 'Done',
                  value: completed,
                  color: DColors.forestSage,
                ),
                _MetricDivider(isDark: isDark),
                _Metric(
                  label: 'Pending',
                  value: pending,
                  color: DColors.warmAmber,
                ),
                _MetricDivider(isDark: isDark),
                _Metric(
                  label: 'Overdue',
                  value: overdue,
                  color: DColors.terracotta,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: isDark ? DColors.darkDivider : DColors.lightDivider,
    );
  }
}
