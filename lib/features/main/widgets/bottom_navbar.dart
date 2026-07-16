import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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

  static const double _fabGap = 56.0;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    // Border color
    final borderColor =
        isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.05);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: isDark ? DColors.darkContainer : Colors.white,
          border: Border(
            top: BorderSide(
              color: borderColor,
              width: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            _NavItem(
              index: 0,
              currentIndex: currentIndex,
              icon: CupertinoIcons.home,
              label: 'Home',
              onTap: onIndexChange,
            ),
            _NavItem(
              index: 1,
              currentIndex: currentIndex,
              icon: CupertinoIcons.square_list,
              label: 'Tasks',
              onTap: onIndexChange,
            ),
            const SizedBox(width: _fabGap),
            _NavItem(
              index: 2,
              currentIndex: currentIndex,
              icon: CupertinoIcons.chart_bar,
              label: 'Insights',
              onTap: onIndexChange,
            ),
            _NavItem(
              index: 3,
              currentIndex: currentIndex,
              icon: CupertinoIcons.person,
              label: 'Profile',
              onTap: onIndexChange,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final int index;
  final int currentIndex;
  final IconData icon;
  final String label;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) {
    final selected = currentIndex == index;
    final isDark = DHelperFunctions.isDarkMode(context);
    final inactiveColor =
        isDark ? const Color(0xFF9E9E9E) : DColors.textSecondary;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 28,
                alignment: Alignment.center,
                decoration: selected
                    ? BoxDecoration(
                        color: DColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      )
                    : null,
                child: Icon(
                  icon,
                  size: 22,
                  color: selected ? DColors.primary : inactiveColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? DColors.primary : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
