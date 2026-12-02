import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';

/// Loading placeholder shaped like `DailyRoutineCard`.
class DDailyRoutineSkeleton extends StatelessWidget {
  const DDailyRoutineSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;

    return DShimmer(
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? DColors.cardDark : DColors.cardLight,
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
          border: Border.all(color: borderColor, width: DSizes.hairlineBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DSkeletonBox(
              height: DSizes.xs,
              radius: DSizes.borderRadiusSm,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DSizes.sm + 2,
                DSizes.sm + DSizes.xs,
                DSizes.sm + 2,
                DSizes.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const DSkeletonBox(
                        width: DSizes.iconLg,
                        height: DSizes.iconLg,
                        radius: DSizes.borderRadiusMd,
                      ),
                      const SizedBox(width: DSizes.sm + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 0.45,
                              child: const DSkeletonBox(height: DSizes.iconXs),
                            ),
                            const SizedBox(height: DSizes.xs + 2),
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 0.65,
                              child: const DSkeletonBox(height: DSizes.sm + 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: DSizes.sm),
                      const DSkeletonBox(
                        width: DSizes.iconSm + 2,
                        height: DSizes.iconSm + 2,
                        radius: DSizes.borderRadiusSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: DSizes.sm),
                  const DSkeletonBox(width: double.infinity, height: DSizes.sm),
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: borderColor),
            for (var index = 0; index < itemCount; index++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.sm + 2,
                  vertical: DSizes.sm + DSizes.xs,
                ),
                child: Row(
                  children: [
                    const DSkeletonBox(
                      width: DSizes.iconMd,
                      height: DSizes.iconMd,
                      shape: BoxShape.circle,
                    ),
                    const SizedBox(width: DSizes.sm + DSizes.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: 0.62,
                            child: const DSkeletonBox(height: DSizes.iconXs),
                          ),
                          const SizedBox(height: DSizes.xs + 2),
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: 0.35,
                            child: const DSkeletonBox(height: DSizes.sm),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
