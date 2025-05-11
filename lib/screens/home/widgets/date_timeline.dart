import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:dedo/widgets/container.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
import 'package:flutter/material.dart';

class DDateTimeline extends StatelessWidget {
  const DDateTimeline({super.key, this.onDateChange});

  final Function(DateTime)? onDateChange;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DContainer(
      child: EasyDateTimeLine(
        initialDate: DateTime.now(),
        activeColor: DColors.primary,
        headerProps: EasyHeaderProps(
          showHeader: false,
          showSelectedDate: false,
          showMonthPicker: false,
        ),
        dayProps: EasyDayProps(
          dayStructure: DayStructure.monthDayNumDayStr,
          inactiveDayStyle: DayStyle(
            dayNumStyle: Theme.of(context).textTheme.titleLarge,
            dayStrStyle: Theme.of(context).textTheme.bodySmall,
            monthStrStyle: Theme.of(context).textTheme.bodyMedium,
            decoration: BoxDecoration(
              color: isDark ? DColors.darkGrey : DColors.lightGrey,
            ),
          ),
          borderColor: isDark ? DColors.white : DColors.black,
          height: 56.0,
          width: 56.0,
          activeDayStyle: DayStyle(
            dayNumStyle: Theme.of(context).textTheme.titleLarge,
            dayStrStyle: Theme.of(context).textTheme.bodySmall,
            monthStrStyle: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        onDateChange: onDateChange,
      ),
    );
  }
}
