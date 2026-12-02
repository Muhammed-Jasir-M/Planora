import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

/// Loading placeholder for the Insights dashboard.
///
/// Mirrors the real layout: time-frame selector, 2x2 KPI grid, trend chart,
/// category breakdown, and the peak-productivity badge.
class DInsightsSkeleton extends StatelessWidget {
  const DInsightsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return DShimmer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          DSizes.defaultSpace,
          DSizes.xs,
          DSizes.defaultSpace,
          DSizes.xl + DSizes.sm,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const DSkeletonBox(
            height: DSizes.buttonHeight - DSizes.sm,
            radius: DSizes.borderRadiusLg,
          ),
          const SizedBox(height: DSizes.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - DSizes.sm) / 2;

              return Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children: [
                  for (var index = 0; index < 4; index++)
                    SizedBox(width: cardWidth, child: const _KpiCardSkeleton()),
                ],
              );
            },
          ),
          const SizedBox(height: DSizes.md),
          const _ChartCardSkeleton(),
          const SizedBox(height: DSizes.md),
          const _BreakdownCardSkeleton(),
          const SizedBox(height: DSizes.md),
          const DSkeletonBox(
            height: DSizes.buttonHeight + DSizes.md,
            radius: DSizes.cardRadius,
          ),
        ],
      ),
    );
  }
}

class _KpiCardSkeleton extends StatelessWidget {
  const _KpiCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(DSizes.md - 2),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const DSkeletonBox(width: DSizes.iconLg * 2, height: DSizes.sm),
              const DSkeletonBox(
                width: DSizes.iconLg - DSizes.xs,
                height: DSizes.iconLg - DSizes.xs,
                shape: BoxShape.circle,
              ),
            ],
          ),
          const SizedBox(height: DSizes.sm + 2),
          const DSkeletonBox(
            width: DSizes.iconLg + DSizes.md,
            height: DSizes.lg,
          ),
          const SizedBox(height: DSizes.xs + 2),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.7,
            child: const DSkeletonBox(height: DSizes.sm + 2),
          ),
        ],
      ),
    );
  }
}

class _ChartCardSkeleton extends StatelessWidget {
  const _ChartCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DSkeletonBox(width: DSizes.iconLg * 4, height: DSizes.iconXs),
          const SizedBox(height: DSizes.sm),
          const DSkeletonBox(width: DSizes.iconLg * 6, height: DSizes.sm + 2),
          const SizedBox(height: DSizes.md),
          SizedBox(
            height: DSizes.buttonHeight + DSizes.lg * 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < 7; index++) ...[
                  if (index > 0) const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: DSkeletonBox(
                      height:
                          DSizes.buttonHeight +
                          (index.isEven ? DSizes.lg : DSizes.sm),
                      radius: DSizes.borderRadiusSm,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownCardSkeleton extends StatelessWidget {
  const _BreakdownCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DSkeletonBox(width: DSizes.iconLg * 4, height: DSizes.iconXs),
          const SizedBox(height: DSizes.md),
          for (var index = 0; index < 3; index++) ...[
            if (index > 0) const SizedBox(height: DSizes.md),
            Row(
              children: [
                const DSkeletonBox(
                  width: DSizes.iconLg,
                  height: DSizes.iconLg,
                  radius: DSizes.borderRadiusMd,
                ),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.4,
                        child: const DSkeletonBox(height: DSizes.iconXs),
                      ),
                      const SizedBox(height: DSizes.xs + 2),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.8,
                        child: const DSkeletonBox(height: DSizes.sm),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
