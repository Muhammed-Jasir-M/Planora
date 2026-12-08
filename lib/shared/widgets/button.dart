import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// A tactile button widget adhering to the Hybrid Modern Editorial design system.
class DButton extends StatelessWidget {
  const DButton({
    super.key,
    required this.onTap,
    required this.btnTitle,
    required this.width,
    this.height = 48,
    this.btnColor = DColors.primary,
    this.textColor,
    this.showBorder = false,
    this.icon,
    this.borderRadius,
    this.iconColor,
    this.enabled = true,
  });

  final Function()? onTap; // Callback when button is tapped
  final String btnTitle; // Text displayed on the button
  final double width, height; // Button size
  final double? borderRadius; // Optional border radius override
  final Color? btnColor, textColor, iconColor; // Colors for button, text, icon
  final bool showBorder; // Whether to show a border around the button
  final IconData? icon; // Optional icon to show before the text

  /// Disabled buttons keep their layout but drop the tap, haptics, and color.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final effectiveBg = enabled
        ? (btnColor ?? DColors.primary)
        : DColors.buttonDisabled;
    final isPrimaryCyan = effectiveBg == DColors.primary;
    final effectiveTextColor =
        textColor ??
        (enabled
            ? (isPrimaryCyan
                  ? Colors.black
                  : (isDark ? DColors.white : Colors.white))
            : DColors.black);

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(
          borderRadius ?? DSizes.buttonRadius,
        ),
        elevation: 0,
        child: InkWell(
          onTap: enabled
              ? () {
                  HapticFeedback.lightImpact();
                  onTap?.call();
                }
              : null,
          borderRadius: BorderRadius.circular(
            borderRadius ?? DSizes.buttonRadius,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                borderRadius ?? DSizes.buttonRadius,
              ),
              border: showBorder
                  ? Border.all(
                      color: isDark ? DColors.darkBorder : DColors.lightBorder,
                      width: 1.0,
                    )
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: iconColor ?? effectiveTextColor,
                    size: DSizes.iconSm,
                  ),
                  const SizedBox(width: DSizes.sm),
                ],
                Flexible(
                  child: Text(
                    btnTitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: effectiveTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
