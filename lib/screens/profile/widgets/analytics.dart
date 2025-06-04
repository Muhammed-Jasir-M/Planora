import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';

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
    final completionRate = total > 0 ? (completed / total) * 100 : 0.0;

    final bestDay =
        weeklyStats.isNotEmpty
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

    return DContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Analytics",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: DSizes.md),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticItem(
                  'Completion Rate',
                  '${completionRate.toStringAsFixed(1)}%',
                  Icons.trending_up,
                  completionRate > 70
                      ? Colors.green
                      : completionRate > 40
                      ? Colors.orange
                      : Colors.red,
                ),
              ),
              const SizedBox(width: DSizes.md),
              Expanded(
                child: _buildAnalyticItem(
                  'Best Day',
                  bestDay >= 0 ? dayNames[bestDay].substring(0, 3) : 'N/A',
                  Icons.star,
                  Colors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return DContainer(
      padding: const EdgeInsets.all(DSizes.sm),
      backgroundColor: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(DSizes.sm),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: DSizes.xs),

          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: DSizes.xs),

          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
