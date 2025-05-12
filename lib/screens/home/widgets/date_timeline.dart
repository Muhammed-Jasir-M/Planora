import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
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
          showHeader: true,
          showSelectedDate: true,
          showMonthPicker: true,
          dateFormatter: DateFormatter.fullDateDMY(),
          monthPickerType: MonthPickerType.switcher,
        ),
        dayProps: EasyDayProps(
          dayStructure: DayStructure.monthDayNumDayStr,
          inactiveDayStyle: DayStyle(
            dayNumStyle: Theme.of(context).textTheme.titleLarge,
            dayStrStyle: Theme.of(context).textTheme.bodySmall,
            monthStrStyle: Theme.of(context).textTheme.bodySmall,
            decoration: BoxDecoration(
              color: isDark ? DColors.darkGrey : DColors.lightGrey,
            ),
            borderRadius: 48.0,
          ),
          height: 56.0,
          width: 56.0,
          activeDayStyle: DayStyle(
            dayNumStyle: Theme.of(context).textTheme.titleLarge,
            dayStrStyle: Theme.of(context).textTheme.bodySmall,
            monthStrStyle: Theme.of(context).textTheme.bodySmall,
            borderRadius: 48.0,
          ),
        ),
        timeLineProps: const EasyTimeLineProps(
          vPadding: DSizes.xs,
          hPadding: DSizes.xs,
          separatorPadding: DSizes.xs,
        ),
        onDateChange: onDateChange,
      ),
    );
  }
}
