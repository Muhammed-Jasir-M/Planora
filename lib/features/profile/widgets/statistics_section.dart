import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/features/profile/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class DStatisticsSection extends StatelessWidget {
  const DStatisticsSection({
    super.key,
    required this.completed,
    required this.pending,
    required this.streak,
    required this.total,
  });

  final int completed;
  final int pending;
  final int streak;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Completed',
            value: completed,
            icon: Icons.check_circle_rounded,
            color: DColors.forestSage,
            subtitle:
                total > 0
                    ? '${((completed / total) * 100).toStringAsFixed(0)}%'
                    : '0%',
          ),
        ),
        const SizedBox(width: DSizes.sm),
        Expanded(
          child: StatCard(
            title: 'Pending',
            value: pending,
            icon: Icons.schedule_rounded,
            color: DColors.warmAmber,
            subtitle:
                total > 0
                    ? '${((pending / total) * 100).toStringAsFixed(0)}%'
                    : '0%',
          ),
        ),
        const SizedBox(width: DSizes.sm),
        Expanded(
          child: StatCard(
            title: 'Streak',
            value: streak,
            icon: Icons.local_fire_department_rounded,
            color: streak > 0 ? DColors.terracotta : DColors.warmAmber,
            subtitle: _getStreakMessage(streak),
          ),
        ),
      ],
    );
  }

  // Returns streak message based on the streak count
  String _getStreakMessage(int streak) {
    if (streak == 0) return 'Start today!';
    if (streak == 1) return 'Great start!';
    if (streak < 7) return 'Keep going!';
    if (streak < 30) return 'On fire!';
    return 'Legendary!';
  }
}
