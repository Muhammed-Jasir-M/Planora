import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/bloc/theme/theme_bloc.dart';
import 'package:dedo/screens/profile/widgets/about_section.dart';
import 'package:dedo/screens/profile/widgets/analytics.dart';
import 'package:dedo/screens/profile/widgets/profile_header.dart';
import 'package:dedo/screens/profile/widgets/statistics_section.dart';
import 'package:dedo/screens/profile/widgets/trend_chart_section.dart';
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
  // Local state for toggles
  late bool _darkModeEnabled;

  @override
  void initState() {
    super.initState();
    // Load profile related data when the screen initializes
    _loadProfileData();

    final themeMode = context.read<ThemeBloc>().state;
    _darkModeEnabled = themeMode == ThemeMode.dark;
  }

  // Method to trigger loading of task-related data from the TaskBloc
  void _loadProfileData() {
    final taskBloc = context.read<TaskBloc>();
    taskBloc.add(LoadTasks()); // Load all tasks
    taskBloc.add(LoadWeeklyStats()); // Load weekly stats for tasks
    taskBloc.add(LoadStreak()); // Load user's task streak days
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
            onPressed: _loadProfileData, // Reload data on pressing refresh
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      // Listen to TaskBloc state and rebuild UI accordingly
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return _buildProfileContent(context, state);
        },
      ),
    );
  }

  // Builds the main content of the profile screen based on the current TaskState
  Widget _buildProfileContent(BuildContext context, TaskState state) {
    // Default values before data loads
    int completedTasks = 0;
    int pendingTasks = 0;
    int totalTasks = 0;
    int streakDays = 0;
    List<double> weeklyStats = List.filled(7, 0);

    if (state is TaskDataLoaded) {
      // Extract data from loaded state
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
      // Pull to refresh triggers data reload
      onRefresh: () async {
        _loadProfileData();
        await Future.delayed(
          const Duration(milliseconds: 500),
        ); // Small delay for smooth UX
      },
      child: ListView(
        padding: const EdgeInsets.all(DSizes.sm),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Profile header widget (user info, avatar etc.)
          DProfileHeader(),

          const SizedBox(height: DSizes.md),

          // Show error message if TaskError state
          if (state is TaskError) _buildErrorMessage(state.message),

          // Show loading spinner while loading
          if (state is TaskLoading)
            const Center(child: CircularProgressIndicator()),

          // Show statistics section with task counts and streak
          DStatisticsSection(
            completed: completedTasks,
            pending: pendingTasks,
            streak: streakDays,
            total: totalTasks,
          ),

          const SizedBox(height: DSizes.md),

          // Show trend chart only when data is loaded
          if (state is TaskDataLoaded)
            DTrendChartSection(weeklyStats: state.weeklyStats),

          const SizedBox(height: DSizes.md),

          // Show analytics widget summarizing completed tasks
          DAnalytics(
            completed: completedTasks,
            total: totalTasks,
            weeklyStats: weeklyStats,
          ),

          const SizedBox(height: DSizes.md),

          // Settings toggles for notifications and dark mode
          _buildSettingsSection(),

          const SizedBox(height: DSizes.spaceBtwItems),
          AboutSection(),
        ],
      ),
    );
  }

  // Widget to show an error message box with a red border and icon
  Widget _buildErrorMessage(String errorMessage) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: DSizes.sm),
      padding: const EdgeInsets.all(DSizes.md),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1), // Light red background
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.3),
        ), // Red border with transparency
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red), // Error icon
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

  // Builds the settings section containing toggle switches for user preferences
  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title "Settings"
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

        // Toggle for dark mode; updates the ThemeBloc when changed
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

  // Widget _buildAboutSection() {
  //   return Padding(
  //     padding: const EdgeInsets.all(16.0),
  //     child: Card(
  //       elevation: 4,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       child: Padding(
  //         padding: const EdgeInsets.all(16.0),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Text(
  //               "About",
  //               style: Theme.of(context).textTheme.titleLarge?.copyWith(
  //                 fontWeight: FontWeight.bold,
  //                 color: Theme.of(context).primaryColor,
  //               ),
  //             ),
  //             const SizedBox(height: 16),
  //
  //             _aboutTile(icon: Icons.apps, title: "App Name", value: "Dedo"),
  //             _aboutTile(
  //               icon: Icons.verified,
  //               title: "Version",
  //               value: "1.0.0",
  //             ),
  //             _aboutTile(
  //               icon: Icons.description,
  //               title: "Description",
  //               value:
  //                   "Dedo is a task management app designed to help users stay organized, track their daily progress, and improve productivity.",
  //             ),
  //             _aboutTile(
  //               icon: Icons.person,
  //               title: "Developed by",
  //               value: "Nihal Mohammed V",
  //             ),
  //             _aboutTile(
  //               icon: Icons.support_agent,
  //               title: "Support",
  //               value: "support@dedoapp.com",
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  //
  // Widget _aboutTile({
  //   required IconData icon,
  //   required String title,
  //   required String value,
  // }) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Icon(icon, color: Colors.blueAccent),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 title,
  //                 style: Theme.of(
  //                   context,
  //                 ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
  //               ),
  //               const SizedBox(height: 4),
  //               Text(value, style: Theme.of(context).textTheme.bodyMedium),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
