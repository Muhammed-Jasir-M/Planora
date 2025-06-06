import 'dart:ui';
import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// A custom bottom navigation bar with a blurred, glass-like effect
class DBottomNavbar extends StatelessWidget {
  const DBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onIndexChange,
  });

  /// The current selected index in the bottom navigation bar
  final int currentIndex;

  /// Callback to handle index changes
  final void Function(int) onIndexChange;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context); // Check current theme

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(30),
      ), // Rounded top corners
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 15,
          sigmaY: 15,
        ), // Glassmorphism blur effect
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color:
                Colors
                    .transparent, // Keep background transparent for glass effect
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3), // Subtle white border
              width: 1.2,
            ),
          ),
          child: NavigationBar(
            height: 80,
            backgroundColor: Colors.transparent, // Transparent to show blur
            elevation: 0, // No shadow
            indicatorColor:
                isDark
                    ? DColors.primary.withValues(alpha: 0.2)
                    : DColors.primary.withValues(
                      alpha: 0.3,
                    ), // Indicator color based on theme
            selectedIndex: currentIndex, // Current selected tab
            onDestinationSelected: onIndexChange, // Update tab selection
            destinations: const [
              NavigationDestination(
                icon: Icon(CupertinoIcons.home), // Home icon
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.person_2_fill), // Profile icon
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
