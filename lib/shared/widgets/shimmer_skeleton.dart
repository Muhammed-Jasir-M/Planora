import 'package:flutter/material.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:shimmer/shimmer.dart';

/// Wraps a skeleton layout in a single shimmer sweep.
///
/// Use one [DShimmer] per loading region, not per block. The platform
/// "reduce motion" setting disables the animation and leaves a static
/// placeholder instead.
class DShimmer extends StatelessWidget {
  const DShimmer({
    super.key,
    required this.child,
    this.semanticLabel = 'Loading',
  });

  final Widget child;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final content =
        reduceMotion
            ? child
            : Shimmer.fromColors(
              baseColor:
                  isDark ? DColors.darkSurfaceSubtle : DColors.lightDivider,
              highlightColor: isDark ? DColors.darkBorder : DColors.cardLight,
              child: child,
            );

    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(child: content),
    );
  }
}

/// Neutral rounded block used to compose loading skeletons.
class DSkeletonBox extends StatelessWidget {
  const DSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = DSizes.borderRadiusSm,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? DColors.darkSurfaceSubtle : DColors.lightDivider,
        shape: shape,
        borderRadius:
            shape == BoxShape.circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// Loading placeholder shaped like [DTaskTile].
class DTaskTileSkeleton extends StatelessWidget {
  const DTaskTileSkeleton({
    super.key,
    this.margin = const EdgeInsets.only(bottom: DSizes.sm),
  });

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final lineHeight = DSizes.iconXs;
    final pillHeight = DSizes.sm + DSizes.sm;

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(
        DSizes.sm + DSizes.xs,
        DSizes.md,
        DSizes.sm + DSizes.xs,
        DSizes.md,
      ),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DSkeletonBox(
            width: DSizes.iconMd + 2,
            height: DSizes.iconMd + 2,
            shape: BoxShape.circle,
          ),
          const SizedBox(width: DSizes.sm + DSizes.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.72,
                  child: DSkeletonBox(height: lineHeight),
                ),
                const SizedBox(height: DSizes.sm),
                Row(
                  children: [
                    DSkeletonBox(
                      width: DSizes.iconLg * 2,
                      height: pillHeight,
                      radius: DSizes.borderRadiusSm,
                    ),
                    const SizedBox(width: DSizes.xs + 2),
                    DSkeletonBox(
                      width: DSizes.iconLg * 2 + DSizes.sm,
                      height: pillHeight,
                      radius: DSizes.borderRadiusSm,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: DSizes.sm),
          DSkeletonBox(
            width: DSizes.iconSm,
            height: DSizes.iconSm,
            radius: DSizes.borderRadiusSm,
          ),
        ],
      ),
    );
  }
}

/// Loading placeholder shaped like [DCategoryTile].
class DCategoryTileSkeleton extends StatelessWidget {
  const DCategoryTileSkeleton({
    super.key,
    this.margin = const EdgeInsets.only(bottom: DSizes.sm),
  });

  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final iconSize = DSizes.iconLg + DSizes.sm + 2;

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(
        DSizes.sm + 2,
        DSizes.sm + 2,
        DSizes.sm,
        DSizes.sm + 2,
      ),
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          DSkeletonBox(
            width: iconSize,
            height: iconSize,
            radius: DSizes.borderRadiusMd,
          ),
          const SizedBox(width: DSizes.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.5,
                  child: DSkeletonBox(height: DSizes.iconXs),
                ),
                const SizedBox(height: DSizes.sm),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.72,
                  child: DSkeletonBox(height: DSizes.sm + 2),
                ),
              ],
            ),
          ),
          const SizedBox(width: DSizes.sm),
          DSkeletonBox(
            width: DSizes.iconSm + 2,
            height: DSizes.iconSm + 2,
            radius: DSizes.borderRadiusSm,
          ),
        ],
      ),
    );
  }
}

/// Loading placeholder for the single expandable category card on Home.
class DCategoryCardSkeleton extends StatelessWidget {
  const DCategoryCardSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final dividerColor =
        isDark
            ? DColors.darkBorder.withValues(alpha: 0.5)
            : DColors.lightBorder.withValues(alpha: 0.6);
    final iconSize = DSizes.iconLg + DSizes.sm - 2;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Column(
        children: [
          for (var index = 0; index < itemCount; index++) ...[
            if (index > 0)
              Divider(height: 1, thickness: 0.8, color: dividerColor),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DSizes.md,
                vertical: DSizes.sm + DSizes.xs,
              ),
              child: Row(
                children: [
                  DSkeletonBox(
                    width: iconSize,
                    height: iconSize,
                    shape: BoxShape.circle,
                  ),
                  const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.45,
                          child: DSkeletonBox(height: DSizes.iconXs),
                        ),
                        const SizedBox(height: DSizes.xs + 2),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: 0.3,
                          child: DSkeletonBox(height: DSizes.sm + 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                  DSkeletonBox(
                    width: DSizes.iconLg + DSizes.lg,
                    height: DSizes.md + DSizes.xs,
                    radius: DSizes.borderRadiusLg,
                  ),
                  const SizedBox(width: DSizes.xs + 2),
                  DSkeletonBox(
                    width: DSizes.iconSm + 2,
                    height: DSizes.iconSm + 2,
                    radius: DSizes.borderRadiusSm,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Column of task-shaped skeletons for inline loading regions.
class DTaskListSkeleton extends StatelessWidget {
  const DTaskListSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return DShimmer(
      child: Column(
        children: [
          for (var index = 0; index < itemCount; index++)
            const DTaskTileSkeleton(),
        ],
      ),
    );
  }
}

/// Column of category-shaped skeletons for inline loading regions.
class DCategoryListSkeleton extends StatelessWidget {
  const DCategoryListSkeleton({super.key, this.itemCount = 3});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return DShimmer(
      child: Column(
        children: [
          for (var index = 0; index < itemCount; index++)
            const DCategoryTileSkeleton(),
        ],
      ),
    );
  }
}

/// Skeleton matching [DProductivityCard] (Today's Focus) on the Home screen.
class DProductivityCardSkeleton extends StatelessWidget {
  const DProductivityCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DShimmer(
      child: Container(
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    DSkeletonBox(
                      width: DSizes.iconSm,
                      height: DSizes.iconSm,
                      radius: DSizes.borderRadiusSm,
                    ),
                    SizedBox(width: DSizes.xs + 2),
                    DSkeletonBox(width: 110, height: DSizes.iconXs),
                  ],
                ),
                const DSkeletonBox(
                  width: 88,
                  height: DSizes.lg,
                  radius: DSizes.borderRadiusLg,
                ),
              ],
            ),
            const SizedBox(height: DSizes.md - 2),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: DSizes.md),
                  const Expanded(
                    child: Column(
                      children: [
                        DSkeletonBox(width: 28, height: DSizes.lg),
                        SizedBox(height: DSizes.xs),
                        DSkeletonBox(width: 64, height: DSizes.sm + 2),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
