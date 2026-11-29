import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/profile/widgets/analytics.dart';
import 'package:dedo/features/profile/widgets/statistics_section.dart';
import 'package:dedo/features/profile/widgets/trend_chart_section.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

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
      appBar: DAppBar(
        title: Text(
          "Insights",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInsightsData,
            tooltip: 'Refresh Insights',
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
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
            onRefresh: () async {
              _loadInsightsData();
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView(
              padding: const EdgeInsets.all(DSizes.sm),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (state is TaskError) _buildErrorMessage(state.message),

                if (state is TaskLoading)
                  const Center(child: CircularProgressIndicator()),

                // Statistics Section (Streak & Completion stats)
                DStatisticsSection(
                  completed: completedTasks,
                  pending: pendingTasks,
                  streak: streakDays,
                  total: totalTasks,
                ),

                const SizedBox(height: DSizes.md),

                // Trend Chart Section (Line chart)
                if (state is TaskDataLoaded)
                  DTrendChartSection(weeklyStats: weeklyStats),

                const SizedBox(height: DSizes.md),

                // Analytics Section (Circular progress analytics)
                DAnalytics(
                  completed: completedTasks,
                  total: totalTasks,
                  weeklyStats: weeklyStats,
                ),

                const SizedBox(height: DSizes.md),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorMessage(String errorMessage) {
    return DContainer(
      margin: const EdgeInsets.symmetric(vertical: DSizes.sm),
      padding: const EdgeInsets.all(DSizes.md),
      backgroundColor: Colors.red.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: DSizes.sm),
          Expanded(
            child: Text(
              errorMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
