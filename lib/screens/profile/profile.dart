import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/bloc/theme/theme_bloc.dart';
import 'package:dedo/screens/profile/widgets/stat_card.dart';
import 'package:dedo/screens/profile/widgets/todo_trend_chart.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/container.dart';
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
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadWeeklyStats());
    context.read<TaskBloc>().add(LoadStreak());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar(
        title: Text(
          "Profile",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),

      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          int completedTasks = 0;
          int pendingTasks = 0;
          int streakDays = 0;

          List<double> weeklyStats = List.filled(7, 0);

          if (state is TaskLoaded) {
            completedTasks =
                state.tasks.where((task) => task.isCompleted).length;
            pendingTasks =
                state.tasks.where((task) => !task.isCompleted).length;
          }

          if (state is StreakLoaded) {
            streakDays = state.streakDays;
          }

          if (state is WeeklyStatsLoaded) {
            weeklyStats = state.weeklyStats;
          }

          return ListView(
            padding: const EdgeInsets.all(DSizes.sm),
            children: [
              Column(
                children: const [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: AssetImage("assets/images/dp.png"),
                  ),
                  SizedBox(height: DSizes.sm),
                  Text(
                    "John Doe",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: DSizes.md),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DSizes.sm),
                child: Row(
                  children: [
                    StatCard(
                      title: 'Done',
                      value: completedTasks,
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                    SizedBox(height: DSizes.sm),
                    StatCard(
                      title: 'Pending',
                      value: pendingTasks,
                      icon: Icons.access_time,
                      color: Colors.orange,
                    ),
                    SizedBox(height: DSizes.sm),
                    StatCard(
                      title: 'Streak',
                      value: streakDays,
                      icon: Icons.local_fire_department,
                      color: Colors.red,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: DSizes.md),

              // Graph Card
              DContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Todo Completion Trend",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),

                    const SizedBox(height: DSizes.md),

                    DTodoTrendChart(weeklyData: weeklyStats),
                  ],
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

              const SizedBox(height: DSizes.spaceBtwItems),
            ],
          );
        },
      ),
    );
  }
}
