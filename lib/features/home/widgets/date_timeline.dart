import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/container.dart';
import 'package:easy_date_timeline/easy_date_timeline.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as m;
import 'package:material_ui/material_ui.dart';

/// Card-styled weekly strip: neutral hairline day cells, a primary-tinted
/// outline for today, and a solid primary fill for the selected day.
class DDateTimeline extends StatelessWidget {
  // Optional callback function to handle date changes
  final Function(DateTime)? onDateChange;
  final DateTime? initialDate;

  const DDateTimeline({super.key, this.onDateChange, this.initialDate});

  @override
  Widget build(BuildContext context) {
    // Determine if dark mode is enabled
    final isDark = DHelperFunctions.isDarkMode(context);
    final textTheme = Theme.of(context).textTheme;
    final inkSecondary = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final cellRadius = BorderRadius.circular(DSizes.borderRadiusLg);

    TextStyle? dayNumberStyle({Color? color, FontWeight? weight}) {
      return textTheme.titleMedium?.copyWith(color: color, fontWeight: weight);
    }

    TextStyle? dayLabelStyle({Color? color, FontWeight? weight}) {
      return textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: weight,
        letterSpacing: 0.6,
      );
    }

    return DContainer(
      borderRadius: BorderRadius.circular(DSizes.borderRadiusXl),
      padding: const EdgeInsets.symmetric(
        horizontal: DSizes.xs,
        vertical: DSizes.sm,
      ),
      // easy_date_timeline still builds widgets from package:flutter/material.dart,
      // which need a legacy Material ancestor even though the app uses material_ui.
      child: m.Material(
        type: m.MaterialType.transparency,
        child: EasyDateTimeLine(
          // Set initial date to current date or provided date
          initialDate: initialDate ?? DateTime.now(),

          // Color for the active (selected) date
          activeColor: DColors.primary,

          // Header styling and behavior
          headerProps: EasyHeaderProps(
            // Format for displaying the full date (day-month-year)
            dateFormatter: DateFormatter.fullDateDMY(),

            // Month picker style - switcher type
            monthPickerType: MonthPickerType.switcher,

            // Style for selected date in the header
            selectedDateStyle: textTheme.titleSmall,

            // Style for month text in the header
            monthStyle: textTheme.titleSmall,

            padding: const EdgeInsets.fromLTRB(
              DSizes.sm,
              0,
              DSizes.sm,
              DSizes.sm,
            ),
          ),

          // Day styling and properties
          dayProps: EasyDayProps(
            // Structure to show day number and day string (e.g., 'Mon')
            dayStructure: DayStructure.dayNumDayStr,

            // Fallback border for cells without an explicit decoration
            borderColor: isDark ? DColors.darkBorder : DColors.lightBorder,

            // Style for inactive days (not selected)
            inactiveDayStyle: DayStyle(
              borderRadius: DSizes.borderRadiusLg,
              dayNumStyle: dayNumberStyle(weight: FontWeight.w600),
              dayStrStyle: dayLabelStyle(color: inkSecondary),
              decoration: BoxDecoration(
                color: isDark
                    ? DColors.darkSurfaceSubtle
                    : DColors.lightSurfaceSubtle,
                borderRadius: cellRadius,
                border: Border.all(
                  color: isDark ? DColors.darkBorder : DColors.lightBorder,
                  width: DSizes.hairlineBorder,
                ),
              ),
            ),

            // Size of each day item in timeline
            height: 56.0,
            width: 56.0,

            // Style for active (selected) day: solid primary fill
            activeDayStyle: DayStyle(
              borderRadius: DSizes.borderRadiusLg,
              dayNumStyle: dayNumberStyle(
                color: DColors.black,
                weight: FontWeight.w700,
              ),
              dayStrStyle: dayLabelStyle(
                color: DColors.black.withValues(alpha: 0.72),
                weight: FontWeight.w700,
              ),
            ),

            // Style for today (current date): tinted outline
            todayStyle: DayStyle(
              borderRadius: DSizes.borderRadiusLg,
              dayNumStyle: dayNumberStyle(weight: FontWeight.w700),
              dayStrStyle: dayLabelStyle(color: inkSecondary),
              decoration: BoxDecoration(
                color: DColors.primary.withValues(alpha: 0.10),
                borderRadius: cellRadius,
                border: Border.all(
                  color: DColors.primary.withValues(alpha: 0.55),
                  width: DSizes.hairlineBorder,
                ),
              ),
            ),
          ),

          // Callback when a date is selected or changed
          onDateChange: onDateChange,
        ),
      ),
    );
  }
}
