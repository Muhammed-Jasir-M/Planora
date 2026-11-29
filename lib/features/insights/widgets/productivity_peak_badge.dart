import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// Editorial callout card highlighting peak productivity trends and insights.
class DProductivityPeakBadge extends StatelessWidget {
  const DProductivityPeakBadge({
    super.key,
    required this.weeklyStats,
    required this.completedCount,
  });

  final List<double> weeklyStats;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    const dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    int bestDayIndex = -1;
    double maxCount = 0;
    for (int i = 0; i < weeklyStats.length; i++) {
      if (weeklyStats[i] > maxCount) {
        maxCount = weeklyStats[i];
        bestDayIndex = i;
      }
    }

    final hasData = bestDayIndex != -1 && maxCount > 0;
    final bestDayName = hasData ? dayNames[bestDayIndex] : 'Upcoming days';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.insights_rounded,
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
                  hasData
                      ? 'Peak Focus Day: $bestDayName'
                      : 'Build Your Momentum',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  hasData
                      ? 'You achieved your highest completion velocity on $bestDayName (${maxCount.toInt()} tasks done). Maintain this momentum!'
                      : 'Complete scheduled tasks this week to unlock detailed peak productivity patterns and trends.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        isDark
                            ? DColors.darkInkSecondary
                            : DColors.lightInkSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
