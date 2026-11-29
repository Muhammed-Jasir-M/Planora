import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: isDark ? DColors.cardDark : DColors.cardLight,
          border: Border(
            top: BorderSide(
              color: isDark ? DColors.darkBorder : DColors.lightBorder,
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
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
        isDark ? DColors.darkInkTertiary : DColors.lightInkTertiary;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap(index);
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 28,
                alignment: Alignment.center,
                decoration:
                    selected
                        ? BoxDecoration(
                          color: DColors.primary.withValues(alpha: 0.14),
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
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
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
