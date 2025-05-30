import 'package:dedo/utils/constants/colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DTodoTrendChart extends StatefulWidget {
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
  State<DTodoTrendChart> createState() => _DTodoTrendChartState();
}

class _DTodoTrendChartState extends State<DTodoTrendChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DTodoTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weeklyData != widget.weeklyData) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.weeklyData.isEmpty || widget.weeklyData.every((e) => e == 0)) {
      return _buildEmptyState();
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Column(
          children: [
            SizedBox(
              height: 200,
              child: LineChart(
                _buildChartData(),
                duration: const Duration(milliseconds: 250),
              ),
            ),
            const SizedBox(height: 16),
            _buildWeekdayLegend(),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 800),
              tween: Tween(begin: 0.0, end: 1.0),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Icon(
                    Icons.insights,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'No completion data this week',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Complete some tasks to see your progress!',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData() {
    final maxY = widget.weeklyData.reduce((a, b) => a > b ? a : b);
    final adjustedMaxY = maxY > 0 ? maxY + (maxY * 0.2) : 5.0;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY > 0 ? maxY / 4 : 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withOpacity(0.2),
            strokeWidth: 1,
            dashArray: [4, 4],
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
              final index = value.toInt() - 1;
              if (index >= 0 && index < days.length) {
                final isToday = _isToday(index);
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration:
                        isToday
                            ? BoxDecoration(
                              color: widget.lineColor ?? DColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            )
                            : null,
                    child: Text(
                      days[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 35,
            interval: maxY > 0 ? (maxY / 4).ceilToDouble() : 1,
            getTitlesWidget: (value, meta) {
              if (value == 0) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  value.toInt().toString(),
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          left: BorderSide(color: Colors.grey.withOpacity(0.3)),
          bottom: BorderSide(color: Colors.grey.withOpacity(0.3)),
        ),
      ),
      minX: 1,
      maxX: widget.weeklyData.length.toDouble(),
      minY: 0,
      maxY: adjustedMaxY,
      lineTouchData: LineTouchData(
        enabled: true,
        handleBuiltInTouches: true,
        touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
          setState(() {
            if (touchResponse?.lineBarSpots?.isNotEmpty == true) {
              _touchedIndex = touchResponse!.lineBarSpots!.first.spotIndex;
            } else {
              _touchedIndex = null;
            }
          });
        },
        getTouchedSpotIndicator: (
          LineChartBarData barData,
          List<int> spotIndexes,
        ) {
          return spotIndexes.map((spotIndex) {
            return TouchedSpotIndicatorData(
              FlLine(
                color: widget.lineColor ?? DColors.primary,
                strokeWidth: 2,
                dashArray: [4, 4],
              ),
              FlDotData(
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 6,
                    color: Colors.white,
                    strokeWidth: 3,
                    strokeColor: widget.lineColor ?? DColors.primary,
                  );
                },
              ),
            );
          }).toList();
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor:
              (touchedSpot) =>
                  (widget.lineColor ?? DColors.primary).withOpacity(0.9),
          tooltipRoundedRadius: 8,
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final dayNames = [
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
                'Friday',
                'Saturday',
                'Sunday',
              ];
              final dayIndex = barSpot.x.toInt() - 1;
              final dayName =
                  dayIndex >= 0 && dayIndex < dayNames.length
                      ? dayNames[dayIndex]
                      : 'Day ${dayIndex + 1}';

              return LineTooltipItem(
                '$dayName\n${barSpot.y.toInt()} tasks',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots:
              widget.weeklyData.asMap().entries.map((e) {
                final animatedValue = e.value * _animation.value;
                return FlSpot(e.key.toDouble() + 1, animatedValue);
              }).toList(),
          isCurved: true,
          curveSmoothness: 0.35,
          color: widget.lineColor ?? DColors.primary,
          barWidth: 3,
          isStrokeCapRound: true,
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                (widget.areaColor ?? widget.lineColor ?? DColors.primary)
                    .withOpacity(0.3),
                (widget.areaColor ?? widget.lineColor ?? DColors.primary)
                    .withOpacity(0.0),
              ],
            ),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              final isHighlighted = _touchedIndex == index;
              return FlDotCirclePainter(
                radius: isHighlighted ? 5 : 3,
                color:
                    isHighlighted
                        ? Colors.white
                        : widget.lineColor ?? DColors.primary,
                strokeWidth: isHighlighted ? 2 : 0,
                strokeColor: widget.lineColor ?? DColors.primary,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeekdayLegend() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime.now().weekday - 1; // 0 = Monday

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children:
          days.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            final isToday = index == today;
            final value =
                index < widget.weeklyData.length
                    ? widget.weeklyData[index]
                    : 0.0;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _touchedIndex = _touchedIndex == index ? null : index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      isToday
                          ? (widget.lineColor ?? DColors.primary).withOpacity(
                            0.1,
                          )
                          : null,
                  borderRadius: BorderRadius.circular(8),
                  border:
                      _touchedIndex == index
                          ? Border.all(
                            color: widget.lineColor ?? DColors.primary,
                          )
                          : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      day,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color:
                            isToday
                                ? widget.lineColor ?? DColors.primary
                                : Colors.grey[600],
                      ),
                    ),
                    Text(
                      value.toInt().toString(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color:
                            value > 0
                                ? widget.lineColor ?? DColors.primary
                                : Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  bool _isToday(int dayIndex) {
    final today = DateTime.now().weekday - 1; // 0 = Monday
    return dayIndex == today;
  }
}
