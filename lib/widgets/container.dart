import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:flutter/material.dart';

class DContainer extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadiusGeometry? borderRadius;
  final BoxBorder? border;
  final double? height;
  final double? width;
  final List<BoxShadow>? boxShadow;
  final BoxShape? shape;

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
  }) : assert(
         shape != BoxShape.circle || borderRadius == null,
         'Cannot provide both circle shape and borderRadius',
       );

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final effectiveShape = shape ?? BoxShape.rectangle;
    final effectiveBorderRadius =
        effectiveShape == BoxShape.circle
            ? null
            : (borderRadius ?? BorderRadius.circular(DSizes.sm));

    return Container(
      height: height,
      width: width,
      padding: padding ?? const EdgeInsets.all(DSizes.xs),
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? (isDark ? DColors.darkGrey : DColors.light),
        borderRadius: effectiveBorderRadius,
        border:
            border ??
            Border.all(
              color: isDark ? DColors.dark : DColors.lightGrey,
              // Adjust border width for circular shape if needed
              width: effectiveShape == BoxShape.circle ? 1.5 : 1.0,
            ),
        boxShadow: boxShadow,
        shape: effectiveShape,
      ),
      child: child,
    );
  }
}
