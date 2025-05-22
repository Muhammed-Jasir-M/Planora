import 'package:dedo/utils/constants/colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DTodoTrendChart extends StatelessWidget {
  final List<double> weeklyData;
  final Color? lineColor;
  final Color? areaColor;

  const DTodoTrendChart({
    super.key,
    required this.weeklyData,
    this.lineColor,
    this.areaColor,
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

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      value.toInt() <= days.length
                          ? days[value.toInt() - 1]
                          : '',
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 1,
          maxX: weeklyData.length.toDouble(),
          minY: 0,
          maxY: weeklyData.reduce((a, b) => a > b ? a : b) + 2,
          lineBarsData: [
            LineChartBarData(
              spots:
                  weeklyData.asMap().entries.map((e) {
                    return FlSpot(e.key.toDouble() + 1, e.value);
                  }).toList(),
              isCurved: true,
              color: lineColor ?? DColors.primary,
              barWidth: 3,
              belowBarData: BarAreaData(
                show: true,
                color: areaColor ?? DColors.primary.withValues(alpha: 0.3),
              ),
              dotData: FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
