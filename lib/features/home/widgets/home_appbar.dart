import 'package:planora/features/category/category.dart';
import 'package:planora/features/focus/widgets/focus_timer_sheet.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/text.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';

// Custom AppBar widget for Home screen implementing PreferredSizeWidget for AppBar sizing
class DHomeAppbar extends StatelessWidget implements PreferredSizeWidget {
  final bool isSearching;
  final TextEditingController searchController;
  final VoidCallback onSearchToggled;
  final ValueChanged<String> onSearchChanged;

  // Constructor
  const DHomeAppbar({
    super.key,
    required this.isSearching,
    required this.searchController,
    required this.onSearchToggled,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Detect if dark mode is active via helper function
    final isDark = DHelperFunctions.isDarkMode(context);

    return DAppBar(
      showBackArrow: false,
      leadingIcon: isSearching ? Icons.arrow_back : null,
      leadingOnPressed: isSearching ? onSearchToggled : null,
      // AppBar title displaying text field when searching, or app name when not
      title:
          isSearching
              ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  controller: searchController,
                  autofocus: true,
                  onChanged: onSearchChanged,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.normal,
                  ),
                  decoration: InputDecoration(
                    hintText: "Search tasks...",
                    border: InputBorder.none,
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color:
                          isDark
                              ? DColors.grey
                              : DColors.darkGrey.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              )
              : Text(
                DTexts.appName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),

      // Action buttons on the right side of the AppBar
      actions:
          isSearching
              ? [
                if (searchController.text.isNotEmpty)
                  IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: isDark ? DColors.light : DColors.dark,
                    ),
                    onPressed: () {
                      searchController.clear();
                      onSearchChanged('');
                    },
                  ),
              ]
              : [
                /// Focus Timer Trigger Button
                IconButton(
                  tooltip: 'Focus Timer',
                  icon: Icon(
                    Icons.timer_outlined,
                    color: isDark ? DColors.light : DColors.dark,
                  ),
                  onPressed: () => showFocusTimerSheet(context),
                ),

                /// Search Trigger Button
                IconButton(
                  icon: Icon(
                    Icons.search,
                    color: isDark ? DColors.light : DColors.dark,
                  ),
                  onPressed: onSearchToggled,
                ),

                /// Category Screen Icon Button (navigates to Category screen)
                IconButton(
                  icon: Icon(
                    Icons.category_sharp,
                    // Icon color changes based on current theme for contrast
                    color: isDark ? DColors.light : DColors.dark,
                  ),
                  onPressed: () {
                    // Navigate to CategoryScreen using helper navigation function
                    DHelperFunctions.navigateToScreen(
                      context,
                      const CategoryScreen(),
                    );
                  },
                ),
              ],
    );
  }

  // Required override for PreferredSizeWidget to define AppBar height
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
