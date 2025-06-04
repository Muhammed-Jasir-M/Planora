import 'dart:ui';
import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DBottomNavbar extends StatelessWidget {
  const DBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onIndexChange,
  });

  final int currentIndex;
  final void Function(int) onIndexChange;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1.2,
            ),
          ),
          child: NavigationBar(
            height: 80,
            backgroundColor: Colors.transparent,
            elevation: 0,
            indicatorColor:
                isDark
                    ? DColors.primary.withValues(alpha: 0.2)
                    : DColors.primary.withValues(alpha: 0.3),
            selectedIndex: currentIndex,
            onDestinationSelected: onIndexChange,
            destinations: const [
              NavigationDestination(
                icon: Icon(CupertinoIcons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(CupertinoIcons.person_2_fill),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
