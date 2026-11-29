import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A customizable AppBar widget for the app, styled with
/// transparent, flat editorial top bar.
class DAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DAppBar({
    super.key,
    this.title,
    this.showBackArrow = false,
    this.centerTitle = false,
    this.titleSpacing = 0,
    this.leadingIcon,
    this.actions,
    this.leadingOnPressed,
    this.leadingWidget,
  });

  /// The title widget of the app bar
  final Widget? title;

  /// Whether to show the default back arrow
  final bool showBackArrow;

  /// Whether the title should be centered
  final bool centerTitle;

  /// Horizontal spacing before the title
  final double titleSpacing;

  /// Optional custom leading icon if back arrow is not shown
  final IconData? leadingIcon;

  /// List of widgets to display in the actions area (right side)
  final List<Widget>? actions;

  /// Callback when the leading icon is pressed
  final VoidCallback? leadingOnPressed;

  /// Optional fully custom leading widget
  final Widget? leadingWidget;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      centerTitle: centerTitle || showBackArrow,
      titleSpacing: titleSpacing,
      leadingWidth: 48,
      systemOverlayStyle:
          isDark
              ? const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                statusBarBrightness: Brightness.dark,
              )
              : const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
      leading:
          showBackArrow
              ? IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_circle_left_outlined,
                  color: isDark ? DColors.white : DColors.black,
                  size: 30,
                ),
              )
              : leadingIcon != null
              ? IconButton(onPressed: leadingOnPressed, icon: Icon(leadingIcon))
              : leadingWidget,
      title: title,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(DSizes.appBarHeight);
}

/// Standard tab-screen app bar used by Home, Tasks, Insights and Settings.
PreferredSizeWidget tabScreenAppBar(
  BuildContext context, {
  required String title,
  List<Widget>? actions,
  bool showBackArrow = false,
}) {
  return DAppBar(
    centerTitle: false,
    showBackArrow: showBackArrow,
    titleSpacing: showBackArrow ? 0 : DSizes.defaultSpace,
    title: Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    ),
    actions:
        actions == null ? null : [...actions, const SizedBox(width: DSizes.sm)],
  );
}
