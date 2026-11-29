import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// Compact analytics card showing completion rate and best day.
class DAnalytics extends StatelessWidget {
  const DAnalytics({
    super.key,
    required this.completed,
    required this.total,
    required this.weeklyStats,
  });

  final int completed;
  final int total;
  final List<double> weeklyStats;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final completionRate = total > 0 ? (completed / total) * 100 : 0.0;

    final hasWeeklyData =
        weeklyStats.isNotEmpty && weeklyStats.any((value) => value > 0);
    final bestDay =
        hasWeeklyData
            ? weeklyStats.indexOf(weeklyStats.reduce((a, b) => a > b ? a : b))
            : -1;
    final dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final rateColor =
        completionRate > 70
            ? DColors.forestSage
            : completionRate > 40
            ? DColors.warmAmber
            : DColors.terracotta;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DSizes.md,
        vertical: DSizes.md,
      ),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AnalyticMetric(
              icon: Icons.trending_up_rounded,
              label: 'Completion rate',
              value: '${completionRate.toStringAsFixed(0)}%',
              color: rateColor,
            ),
          ),
          Container(
            width: 1,
            height: 42,
            color: isDark ? DColors.darkDivider : DColors.lightDivider,
          ),
          Expanded(
            child: _AnalyticMetric(
              icon: Icons.star_rounded,
              label: 'Best day',
              value: bestDay >= 0 ? dayNames[bestDay].substring(0, 3) : 'N/A',
              color: DColors.warmAmber,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticMetric extends StatelessWidget {
  const _AnalyticMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
