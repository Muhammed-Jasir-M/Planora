import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';

/// A customizable tactile container widget adhering to the Modern Editorial design system.
/// Surfaces default to archival cards with crisp 1.0dp hairline borders.
class DContainer extends StatelessWidget {
  final Widget child; // The widget inside the container
  final Color? backgroundColor; // Background color override
  final EdgeInsetsGeometry? padding; // Inner padding
  final EdgeInsetsGeometry? margin; // Outer margin
  final BorderRadiusGeometry?
  borderRadius; // Rounded corners for rectangle shape
  final BoxBorder? border; // Border around container
  final double? height; // Fixed height
  final double? width; // Fixed width
  final List<BoxShadow>? boxShadow; // Shadow effects
  final BoxShape? shape; // Shape of container (rectangle or circle)

  const DContainer({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding,
    this.margin,
    this.borderRadius,
    this.border,
    this.height,
    this.width,
    this.boxShadow,
    this.shape,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final effectiveShape = shape ?? BoxShape.rectangle;

    final effectiveBorderRadius =
        effectiveShape == BoxShape.circle
            ? null
            : (borderRadius ?? BorderRadius.circular(DSizes.cardRadius));

    return Container(
      height: height,
      width: width,
      padding: padding ?? const EdgeInsets.all(DSizes.md),
      margin: margin,
      decoration: BoxDecoration(
        color:
            backgroundColor ?? (isDark ? DColors.cardDark : DColors.cardLight),
        borderRadius: effectiveBorderRadius,
        border:
            border ??
            Border.all(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: 1.0,
            ),
        boxShadow: boxShadow,
        shape: effectiveShape,
      ),
      child: child,
    );
  }
}
