import 'package:flutter/material.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';

/// Tactile mock preview card for Slide 1: Intentional Planning
class TaskPreviewCard extends StatelessWidget {
  const TaskPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DSizes.md),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: DColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: DSizes.xs + 2),
              Text(
                "TODAY'S PRIORITY",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                  color: DColors.primary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'High',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: DColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DSizes.sm),
          Text(
            'Morning Run & Core Workout',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: DSizes.xs),
          Text(
            'Cardio routine followed by 20m stretching.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          const SizedBox(height: DSizes.md),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color:
                    isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                '07:00 AM – 08:00 AM',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      isDark
                          ? DColors.darkSurfaceSubtle
                          : DColors.lightSurfaceSubtle,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Health',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tactile mock preview card for Slide 2: Thoughtful Organization
class CategoryPreviewCard extends StatelessWidget {
  const CategoryPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    final categories = [
      (
        name: 'Work',
        color: const Color(0xFF4B68FF),
        count: '3 pending',
        icon: Icons.work_outline_rounded,
      ),
      (
        name: 'Personal',
        color: DColors.warmAmber,
        count: '1 pending',
        icon: Icons.person_outline_rounded,
      ),
      (
        name: 'Health',
        color: const Color(0xFF4CAF50),
        count: 'All done',
        icon: Icons.fitness_center_rounded,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children:
            categories.map((cat) {
              final isDone = cat.count == 'All done';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(cat.icon, size: 18, color: cat.color),
                    ),
                    const SizedBox(width: DSizes.sm),
                    Text(
                      cat.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isDone
                                ? DColors.forestSage.withValues(alpha: 0.12)
                                : (isDark
                                    ? DColors.darkSurfaceSubtle
                                    : DColors.lightSurfaceSubtle),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        cat.count,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color:
                              isDone
                                  ? DColors.forestSage
                                  : (isDark
                                      ? DColors.darkInkSecondary
                                      : DColors.lightInkSecondary),
                          fontWeight:
                              isDone ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      ),
    );
  }
}

/// Tactile mock preview card for Slide 3: Momentum & Insights
class InsightsPreviewCard extends StatelessWidget {
  const InsightsPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? DColors.darkSurfaceSubtle
                            : DColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Completion',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color:
                              isDark
                                  ? DColors.darkInkSecondary
                                  : DColors.lightInkSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '92%',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: DColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: DSizes.sm),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isDark
                            ? DColors.darkSurfaceSubtle
                            : DColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Streak',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color:
                              isDark
                                  ? DColors.darkInkSecondary
                                  : DColors.lightInkSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '7 Days',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: DColors.warmAmber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DSizes.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: DColors.forestSage.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 18,
                  color: DColors.forestSage,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Top Productivity: Mornings (9–11 AM)',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: DColors.forestSage,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
