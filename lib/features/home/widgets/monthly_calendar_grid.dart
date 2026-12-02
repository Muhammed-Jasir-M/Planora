import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';

/// Editorial monthly calendar grid with month navigation and up to 3
/// category-colored dot indicators per day.
class DMonthlyCalendarGrid extends StatelessWidget {
  const DMonthlyCalendarGrid({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.tasks,
    required this.categories,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final List<TaskModel> tasks;
  final List<CategoryModel> categories;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Color> _dotsForDay(DateTime day) {
    final categoryMap = {for (final c in categories) c.id: Color(c.color)};
    final colors = <Color>[];
    for (final task in tasks) {
      if (!task.matchesDate(day)) continue;
      final dotColor =
          task.categoryId != null && categoryMap.containsKey(task.categoryId)
              ? categoryMap[task.categoryId]!
              : Color(task.color);
      if (!colors.any((c) => c.toARGB32() == dotColor.toARGB32())) {
        colors.add(dotColor);
        if (colors.length == 3) break;
      }
    }
    return colors;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = firstOfMonth.weekday - 1; // 0 for Mon .. 6 for Sun
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: DSizes.defaultSpace),
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onMonthChanged(
                    DateTime(focusedMonth.year, focusedMonth.month - 1, 1),
                  );
                },
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Text(
                DateFormat('MMMM yyyy').format(focusedMonth),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  onMonthChanged(
                    DateTime(focusedMonth.year, focusedMonth.month + 1, 1),
                  );
                },
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: DSizes.xs),
          Row(
            children:
                _weekdays
                    .map(
                      (day) => Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color:
                                  isDark
                                      ? DColors.darkInkSecondary
                                      : DColors.lightInkSecondary,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: DSizes.xs),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 2,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leadingEmpty + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }

              final cellDate = DateTime(
                focusedMonth.year,
                focusedMonth.month,
                dayNumber,
              );
              final isSelected = _isSameDay(cellDate, selectedDate);
              final isToday = _isSameDay(cellDate, today);
              final dots = _dotsForDay(cellDate);

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onDateSelected(cellDate);
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? DColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        !isSelected && isToday
                            ? Border.all(color: DColors.primary, width: 1.2)
                            : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight:
                              isSelected || isToday
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                          color:
                              isSelected
                                  ? Colors.black
                                  : (isDark
                                      ? DColors.darkInkPrimary
                                      : DColors.lightInkPrimary),
                        ),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        height: 5,
                        child:
                            dots.isEmpty
                                ? null
                                : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:
                                      dots
                                          .map(
                                            (c) => Container(
                                              width: 4.5,
                                              height: 4.5,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 1,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    isSelected
                                                        ? Colors.black
                                                        : c,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
