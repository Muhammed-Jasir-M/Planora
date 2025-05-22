import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DTodoTrendChart extends StatelessWidget {
  final List<double> weeklyData;
  final Color? lineColor;
  final Color? areaColor;
  final Color? dotColor;
  final bool showTitles;
  final bool showGrid;

  const DTodoTrendChart({
    super.key,
    required this.weeklyData,
    this.lineColor,
    this.areaColor,
    this.dotColor,
    this.showTitles = true,
    this.showGrid = false,
  });

  @override
  Widget build(BuildContext context) {
    if (weeklyData.isEmpty || weeklyData.every((e) => e == 0)) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_chart, size: 40, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'No completion data this week',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Text(
          _getWeekRangeText(),
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: DSizes.sm),
        SizedBox(
          height: 200,
          child: Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: LineChart(_buildChartData(context)),
          ),
        ),
      ],
    );
  }

  String _getWeekRangeText() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return '${DateFormat('MMM d').format(startOfWeek)} - ${DateFormat('MMM d').format(endOfWeek)}';
  }

  LineChartData _buildChartData(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    // Convert weekly data to FlSpot points
    final spots =
        weeklyData.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble() + 1, entry.value);
        }).toList();

    // Find max Y value for scaling (add 20% padding)
    final maxY = (weeklyData.reduce((a, b) => a > b ? a : b) * 1.2);

    return LineChartData(
      gridData: FlGridData(
        show: showGrid,
        drawVerticalLine: false,
        getDrawingHorizontalLine:
            (value) => FlLine(
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
              strokeWidth: 1,
            ),
      ),
      titlesData: FlTitlesData(
        show: showTitles,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 22,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
              return value.toInt() <= days.length
                  ? Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      days[value.toInt() - 1],
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  )
                  : const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: _calculateYInterval(maxY),
            reservedSize: 28,
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: showGrid,
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
          width: 1,
        ),
      ),
      minX: 1,
      maxX: weeklyData.length.toDouble(),
      minY: 0,
      maxY: maxY,
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: lineColor ?? Theme.of(context).colorScheme.primary,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: dotColor ?? Theme.of(context).colorScheme.primary,
                strokeWidth: 2,
                strokeColor: isDark ? Colors.grey[900]! : Colors.white,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                (areaColor ?? Theme.of(context).colorScheme.primary).withValues(
                  alpha: 0.3,
                ),
                (areaColor ?? Theme.of(context).colorScheme.primary).withValues(
                  alpha: 0.1,
                ),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              return LineTooltipItem(
                '${spot.y.toInt()} tasks',
                TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }

  double _calculateYInterval(double maxY) {
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    return (maxY / 4).ceilToDouble();
  }
}
