import 'package:dedo/core/theme/bloc/theme_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/text.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
      title: isSearching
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
                        color: isDark ? DColors.grey : DColors.darkGrey.withValues(alpha: 0.6),
                      ),
                ),
              ),
            )
          : Text(
              DTexts.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),

      // Action buttons on the right side of the AppBar
      actions: isSearching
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
              /// Search Trigger Button
              IconButton(
                icon: Icon(
                  Icons.search,
                  color: isDark ? DColors.light : DColors.dark,
                ),
                onPressed: onSearchToggled,
              ),

              /// Theme Switcher Button (toggles light/dark mode)
              BlocBuilder<ThemeBloc, ThemeMode>(
                builder: (context, state) {
                  return IconButton(
                    icon: Icon(
                      // Icon changes based on current theme mode
                      state == ThemeMode.dark
                          ? Icons.nightlight_round
                          : Icons.wb_sunny,
                      // Icon color adjusts for visibility depending on theme
                      color: state == ThemeMode.dark ? DColors.light : DColors.dark,
                    ),
                    onPressed: () async {
                      // Dispatch ThemeChangedEvent to toggle theme mode
                      context.read<ThemeBloc>().add(
                            ThemeChangedEvent(state == ThemeMode.dark ? false : true),
                          );
                    },
                  );
                },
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
                  DHelperFunctions.navigateToScreen(context, const CategoryScreen());
                },
              ),
            ],
    );
  }

  // Required override for PreferredSizeWidget to define AppBar height
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
