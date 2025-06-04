import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/bloc/theme/theme_bloc.dart';
import 'package:dedo/screens/profile/widgets/analytics.dart';
import 'package:dedo/screens/profile/widgets/profile_header.dart';
import 'package:dedo/screens/profile/widgets/statistics_section.dart';
import 'package:dedo/screens/profile/widgets/trend_chart_section.dart';
import 'package:dedo/services/permission_handler.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/toggle_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  late bool _darkModeEnabled;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadNotificationStatus();

    final themeMode = context.read<ThemeBloc>().state;
    _darkModeEnabled = themeMode == ThemeMode.dark;
  }

  Future<void> _loadNotificationStatus() async {
    final enabled = await AppPermissions.checkNotificationPermissions();
    setState(() => _notificationsEnabled = enabled);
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
    int completedTasks = 0;
    int pendingTasks = 0;
    int totalTasks = 0;
    int streakDays = 0;
    List<double> weeklyStats = List.filled(7, 0);

    if (state is TaskDataLoaded) {
      final tasks = state.tasks;
      final stats = state.weeklyStats;
      final streak = state.streakDays;

      completedTasks = tasks.where((task) => task.isCompleted).length;
      pendingTasks = tasks.where((task) => !task.isCompleted).length;
      totalTasks = tasks.length;
      weeklyStats = stats;
      streakDays = streak;
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadProfileData();
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView(
        padding: const EdgeInsets.all(DSizes.sm),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          DProfileHeader(),

          const SizedBox(height: DSizes.md),

          if (state is TaskError) _buildErrorMessage(state.message),

          if (state is TaskLoading)
            const Center(child: CircularProgressIndicator()),

          DStatisticsSection(
            completed: completedTasks,
            pending: pendingTasks,
            streak: streakDays,
            total: totalTasks,
          ),

          const SizedBox(height: DSizes.md),

          if (state is TaskDataLoaded)
            DTrendChartSection(weeklyStats: state.weeklyStats),

          const SizedBox(height: DSizes.md),

          DAnalytics(
            completed: completedTasks,
            total: totalTasks,
            weeklyStats: weeklyStats,
          ),

          const SizedBox(height: DSizes.md),

          _buildSettingsSection(),

          const SizedBox(height: DSizes.spaceBtwItems),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String errorMessage) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: DSizes.sm),
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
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
          iconEnabled: Icons.wb_sunny,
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
