import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// 4-card tactile KPI grid for Planora Insights dashboard.
/// Displays Completed Tasks, Current Streak, Completion Rate, and On-Time Rate.
class DInsightsKpiGrid extends StatelessWidget {
  const DInsightsKpiGrid({
    super.key,
    required this.completedCount,
    required this.totalCount,
    required this.streakDays,
    required this.onTimeCount,
  });

  final int completedCount;
  final int totalCount;
  final int streakDays;
  final int onTimeCount;

  @override
  Widget build(BuildContext context) {
    final completionRate =
        totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();
    final onTimeRate =
        completedCount == 0
            ? 0
            : ((onTimeCount / completedCount) * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - DSizes.sm) / 2;

        return Wrap(
          spacing: DSizes.sm,
          runSpacing: DSizes.sm,
          children: [
            _buildKpiCard(
              context,
              width: cardWidth,
              title: 'Completed',
              value: '$completedCount',
              subtext: '$totalCount total tasks',
              icon: Icons.check_circle_rounded,
              accentColor: DColors.forestSage,
            ),
            _buildKpiCard(
              context,
              width: cardWidth,
              title: 'Current Streak',
              value: '$streakDays days',
              subtext: 'Consecutive active',
              icon: Icons.local_fire_department_rounded,
              accentColor: DColors.warmAmber,
            ),
            _buildKpiCard(
              context,
              width: cardWidth,
              title: 'Completion Rate',
              value: '$completionRate%',
              subtext: 'Tasks marked done',
              icon: Icons.pie_chart_outline_rounded,
              accentColor: DColors.primary,
            ),
            _buildKpiCard(
              context,
              width: cardWidth,
              title: 'On-Time Rate',
              value: '$onTimeRate%',
              subtext: 'Before or on due date',
              icon: Icons.verified_outlined,
              accentColor: const Color(0xFF6366F1),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required double width,
    required String title,
    required String value,
    required String subtext,
    required IconData icon,
    required Color accentColor,
  }) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? DColors.white : DColors.black,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtext,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color:
                  isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
