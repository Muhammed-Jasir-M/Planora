import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/features/profile/widgets/analytics.dart';
import 'package:dedo/features/profile/widgets/statistics_section.dart';
import 'package:dedo/features/profile/widgets/trend_chart_section.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, this.showBackArrow = false});

  final bool showBackArrow;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    _loadInsightsData();
  }

  void _loadInsightsData() {
    final taskBloc = context.read<TaskBloc>();
    taskBloc.add(LoadTasks());
    taskBloc.add(LoadWeeklyStats());
    taskBloc.add(LoadStreak());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Insights',
        showBackArrow: widget.showBackArrow,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadInsightsData,
            tooltip: 'Refresh insights',
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TaskError) {
            return DEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load insights',
              subtitle: state.message,
              actionLabel: 'Try again',
              onAction: _loadInsightsData,
            );
          }

          int completedTasks = 0;
          int pendingTasks = 0;
          int totalTasks = 0;
          int streakDays = 0;
          List<double> weeklyStats = List.filled(7, 0);

          if (state is TaskDataLoaded) {
            final tasks = state.tasks;
            completedTasks = tasks.where((task) => task.isCompleted).length;
            pendingTasks = tasks.where((task) => !task.isCompleted).length;
            totalTasks = tasks.length;
            weeklyStats = state.weeklyStats;
            streakDays = state.streakDays;
          }

          return RefreshIndicator(
            color: DColors.primary,
            onRefresh: () async {
              _loadInsightsData();
              await Future<void>.delayed(const Duration(milliseconds: 500));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                DSizes.sm,
                DSizes.defaultSpace,
                DSizes.lg,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                DStatisticsSection(
                  completed: completedTasks,
                  pending: pendingTasks,
                  streak: streakDays,
                  total: totalTasks,
                ),
                const SizedBox(height: DSizes.md),
                DTrendChartSection(weeklyStats: weeklyStats),
                const SizedBox(height: DSizes.md),
                DAnalytics(
                  completed: completedTasks,
                  total: totalTasks,
                  weeklyStats: weeklyStats,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
