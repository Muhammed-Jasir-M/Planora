import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/bloc/theme/theme_bloc.dart';
import 'package:dedo/models/task_model.dart';
import 'package:dedo/screens/profile/widgets/stat_card.dart';
import 'package:dedo/screens/profile/widgets/todo_trend_chart.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/container.dart';
import 'package:dedo/widgets/toggle_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _loadProfileData() {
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
          "Profile",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfileData,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return _buildProfileContent(context, state);
        },
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, TaskState state) {
    // Initialize default values
    int completedTasks = 0;
    int pendingTasks = 0;
    int totalTasks = 0;
    int streakDays = 0;
    List<double> weeklyStats = List.filled(7, 0);
    bool isLoading = false;
    String? errorMessage;

    // Handle different states
    if (state is TaskLoading) {
      isLoading = true;
    } else if (state is TaskError) {
      errorMessage = state.message;
    }

    if (state is TaskLoaded || state is TaskSuccess) {
      final tasks =
          state is TaskLoaded ? state.tasks : (state as TaskSuccess).tasks;
      completedTasks = tasks.where((task) => task.isCompleted).length;
      pendingTasks = tasks.where((task) => !task.isCompleted).length;
      totalTasks = tasks.length;
    }

    if (state is StreakLoaded) {
      streakDays = state.streakDays;
    }

    if (state is WeeklyStatsLoaded) {
      weeklyStats = state.weeklyStats;
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadProfileData();
        // Wait a bit for the data to load
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView(
        padding: const EdgeInsets.all(DSizes.sm),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Profile Header
          _buildProfileHeader(),

          const SizedBox(height: DSizes.md),

          // Loading indicator
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(DSizes.md),
                child: CircularProgressIndicator(),
              ),
            ),

          // Error message
          if (errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(vertical: DSizes.sm),
              padding: const EdgeInsets.all(DSizes.md),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: DSizes.sm),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),

          // Statistics Cards
          _buildStatisticsSection(
            completedTasks,
            pendingTasks,
            streakDays,
            totalTasks,
          ),

          const SizedBox(height: DSizes.md),

          // Trend Chart
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is TaskDataLoaded) {
                final tasks = state.tasks;
                final weeklyStats = getWeeklyStats(tasks);

                return _buildTrendChartSection(weeklyStats);
              } else {
                return const SizedBox.shrink(); // Or a loading/error widget
              }
            },
          ),

          const SizedBox(height: DSizes.md),

          // Detailed Analytics
          _buildDetailedAnalytics(completedTasks, totalTasks, weeklyStats),

          const SizedBox(height: DSizes.md),

          // Settings Section
          _buildSettingsSection(),

          const SizedBox(height: DSizes.spaceBtwItems),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage("assets/images/dp.png"),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.verified,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DSizes.sm),
        const Text(
          "John Doe",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(
    int completed,
    int pending,
    int streak,
    int total,
  ) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Completed',
            value: completed,
            icon: Icons.check_circle,
            color: Colors.green,
            subtitle:
                total > 0
                    ? '${((completed / total) * 100).toStringAsFixed(1)}%'
                    : '0%',
          ),
        ),
        const SizedBox(width: DSizes.sm),
        Expanded(
          child: StatCard(
            title: 'Pending',
            value: pending,
            icon: Icons.access_time,
            color: Colors.orange,
            subtitle:
                total > 0
                    ? '${((pending / total) * 100).toStringAsFixed(1)}%'
                    : '0%',
          ),
        ),
        const SizedBox(width: DSizes.sm),
        Expanded(
          child: StatCard(
            title: 'Streak',
            value: streak,
            icon: Icons.local_fire_department,
            color: streak > 0 ? Colors.red : Colors.grey,
            subtitle: _getStreakMessage(streak),
          ),
        ),
      ],
    );
  }

  String _getStreakMessage(int streak) {
    if (streak == 0) return 'Start today!';
    if (streak == 1) return 'Great start!';
    if (streak < 7) return 'Keep going!';
    if (streak < 30) return 'On fire! 🔥';
    return 'Legendary! 🏆';
  }

  List<double> getWeeklyStats(List<TaskModel> tasks) {
    final today = DateTime.now();
    List<double> stats = List.filled(7, 0); // One for each day (Mon-Sun)

    for (var task in tasks) {
      DateTime taskDate = DateFormat('dd/MM/yyyy').parse(task.date);
      int dayDiff = today.difference(taskDate).inDays;

      if (dayDiff >= 0 && dayDiff < 7) {
        int index = 6 - dayDiff; // Most recent day is last
        stats[index]++;
      }
    }

    return stats;
  }

  Widget _buildTrendChartSection(List<double> weeklyStats) {
    final totalWeeklyTasks = weeklyStats.fold(0.0, (sum, count) => sum + count);
    final averageDaily = totalWeeklyTasks / 7;

    return DContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Progress at a Glance",
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${totalWeeklyTasks.toInt()} this week',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DSizes.sm),
          Text(
            'Daily Average: ${averageDaily.toStringAsFixed(1)} tasks',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: DSizes.md),
          DTodoTrendChart(weeklyData: weeklyStats),
        ],
      ),
    );
  }

  Widget _buildDetailedAnalytics(
    int completed,
    int total,
    List<double> weeklyStats,
  ) {
    final completionRate = total > 0 ? (completed / total) * 100 : 0.0;
    final bestDay =
        weeklyStats.isNotEmpty
            ? weeklyStats.indexOf(weeklyStats.reduce((a, b) => a > b ? a : b))
            : -1;
    final dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return DContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Analytics",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: DSizes.md),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticItem(
                  'Completion Rate',
                  '${completionRate.toStringAsFixed(1)}%',
                  Icons.trending_up,
                  completionRate > 70
                      ? Colors.green
                      : completionRate > 40
                      ? Colors.orange
                      : Colors.red,
                ),
              ),
              const SizedBox(width: DSizes.md),
              Expanded(
                child: _buildAnalyticItem(
                  'Best Day',
                  bestDay >= 0 ? dayNames[bestDay].substring(0, 3) : 'N/A',
                  Icons.star,
                  Colors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(DSizes.sm),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DSizes.sm),
          child: Text(
            "Settings",
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: DSizes.sm),
        DToggleListTile(
          title: "Notifications",
          iconEnabled: Icons.notifications_active,
          iconDisabled: Icons.notifications_off,
          initialValue: _notificationsEnabled,
          onChanged: (value) {
            setState(() => _notificationsEnabled = value);
            // Here you could add notification preference saving logic
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Notifications ${value ? 'enabled' : 'disabled'}',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        ),
        DToggleListTile(
          title: "Dark Mode",
          iconEnabled: Icons.nightlight_round,
          iconDisabled: Icons.nightlight_outlined,
          initialValue: _darkModeEnabled,
          onChanged: (value) {
            setState(() => _darkModeEnabled = value);
            context.read<ThemeBloc>().add(ThemeChangedEvent(value));
          },
        ),
      ],
    );
  }
}
