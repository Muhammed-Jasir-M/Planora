import 'package:dedo/screens/profile/widgets/todo_trend_chart.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';

class DTrendChartSection extends StatelessWidget {
  const DTrendChartSection({super.key, required this.weeklyStats});

  final List<double> weeklyStats;

  @override
  Widget build(BuildContext context) {
    final totalWeeklyTasks = weeklyStats.fold(0.0, (sum, count) => sum + count);
    final averageDaily = totalWeeklyTasks / 7;

    return DContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Progress at a Glance",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),

              DContainer(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                backgroundColor: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                child: Text(
                  '${totalWeeklyTasks.toInt()} this week',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DSizes.sm),

          DContainer(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            child: Text(
              'Daily Average: ${averageDaily.toStringAsFixed(1)} tasks',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ),
          const SizedBox(height: DSizes.md),

          DTodoTrendChart(weeklyData: weeklyStats),
        ],
      ),
    );
  }
}
