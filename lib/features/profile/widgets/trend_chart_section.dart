import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/profile/widgets/todo_trend_chart.dart';
import 'package:flutter/material.dart';

class DTrendChartSection extends StatelessWidget {
  const DTrendChartSection({super.key, required this.weeklyStats});

  final List<double> weeklyStats;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final totalWeeklyTasks = weeklyStats.fold(0.0, (sum, count) => sum + count);
    final averageDaily = weeklyStats.isEmpty ? 0.0 : totalWeeklyTasks / 7;

    return Container(
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly progress',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                ),
                child: Text(
                  '${totalWeeklyTasks.toInt()} this week',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: DColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Daily average ${averageDaily.toStringAsFixed(1)} tasks',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          const SizedBox(height: DSizes.md),
          RepaintBoundary(child: DTodoTrendChart(weeklyData: weeklyStats)),
        ],
      ),
    );
  }
}
