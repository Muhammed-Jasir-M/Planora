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
          dateFormatter: DateFormatter.fullDateDMY(),
          monthPickerType: MonthPickerType.switcher,
          selectedDateStyle: Theme.of(context).textTheme.titleSmall,
          monthStyle: Theme.of(context).textTheme.titleSmall,
        ),
        dayProps: EasyDayProps(
          dayStructure: DayStructure.dayNumDayStr,
          inactiveDayStyle: DayStyle(
            dayNumStyle: Theme.of(context).textTheme.titleLarge,
            dayStrStyle: Theme.of(context).textTheme.bodySmall,
            decoration: BoxDecoration(
              color: isDark ? DColors.darkGrey : DColors.lightGrey,
              borderRadius: BorderRadius.circular(48.0),
            ),
          ),
          height: 56.0,
          width: 56.0,
          activeDayStyle: DayStyle(
            dayNumStyle: Theme.of(
              context,
            ).textTheme.titleLarge!.copyWith(color: Colors.black),
            dayStrStyle: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: Colors.black),
          ),
          todayHighlightColor: DColors.primary.withValues(alpha: 0.4),
          todayStyle: DayStyle(
            dayNumStyle: Theme.of(
              context,
            ).textTheme.titleLarge!.copyWith(color: Colors.black),
            dayStrStyle: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: Colors.black),
          ),
        ),
        onDateChange: onDateChange,
      ),
    );
  }
}
