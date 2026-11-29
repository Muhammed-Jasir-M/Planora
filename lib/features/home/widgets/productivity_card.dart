import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Clean tactile 'Today\'s Focus' summary card for the Home screen.
/// Displays today's task counts, pending, completed, overdue, and streak badge without progress bar.
class DProductivityCard extends StatelessWidget {
  const DProductivityCard({
    super.key,
    required this.tasks,
    required this.streakDays,
  });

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

    final todayDate = DateTime.now();
    final startOfToday = DateTime(
      todayDate.year,
      todayDate.month,
      todayDate.day,
    );
    final overdueCount =
        tasks.where((task) {
          if (task.isCompleted) return false;
          final date = _parseDate(task.date);
          return date != null && date.isBefore(startOfToday);
        }).length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
          // Header: Card Title & Streak Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bolt_rounded, size: 20, color: DColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    "Today's Focus",
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: DColors.warmAmber.withValues(
                    alpha: isDark ? 0.2 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: DColors.warmAmber.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 4),
                    Text(
                      '$streakDays day streak',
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
          const SizedBox(height: 14),

          // Metrics Row: Today's Tasks, Pending, Completed, (Overdue if > 0)
          Row(
            children: [
              _buildStatItem(
                context,
                label: "Today's Tasks",
                value: '$total',
                color: isDark ? DColors.white : DColors.black,
              ),
              _buildVerticalDivider(isDark),
              _buildStatItem(
                context,
                label: 'Pending',
                value: '$pending',
                color: DColors.warmAmber,
              ),
              _buildVerticalDivider(isDark),
              _buildStatItem(
                context,
                label: 'Completed',
                value: '$completed',
                color: DColors.forestSage,
              ),
              if (overdueCount > 0) ...[
                _buildVerticalDivider(isDark),
                _buildStatItem(
                  context,
                  label: 'Overdue',
                  value: '$overdueCount',
                  color: DColors.terracotta,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider(bool isDark) {
    return Container(
      height: 32,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color:
          isDark
              ? DColors.darkBorder.withValues(alpha: 0.7)
              : DColors.lightBorder.withValues(alpha: 0.8),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color:
                  DHelperFunctions.isDarkMode(context)
                      ? DColors.darkInkSecondary
                      : DColors.lightInkSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
