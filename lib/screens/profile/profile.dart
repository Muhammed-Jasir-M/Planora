import 'package:dedo/bloc/task/task_bloc.dart';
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
  @override
  void initState() {
    super.initState();
    // Dispatch event to load weekly stats from BLoC
    context.read<TaskBloc>().add(LoadWeeklyStats());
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
          int streakDays = 7;

          List<double> weeklyCompletion = [2, 3, 1, 4, 3, 5, 2];

          if (state is TaskLoaded) {
            completedTasks =
                state.tasks.where((task) => task.isCompleted).length;
            pendingTasks =
                state.tasks.where((task) => !task.isCompleted).length;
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

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  StatCard(
                    title: 'Done',
                    value: completedTasks,
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  StatCard(
                    title: 'Pending',
                    value: pendingTasks,
                    icon: Icons.access_time,
                    color: Colors.orange,
                  ),
                  StatCard(
                    title: 'Streak',
                    value: streakDays,
                    icon: Icons.local_fire_department,
                    color: Colors.red,
                  ),
                ],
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

                    BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, state) {
                        if (state is TaskLoading || state is TaskInitial) {
                          return const SizedBox(
                            height: 200,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        } else if (state is TaskStatsLoaded) {
                          return DTodoTrendChart(weeklyData: state.weeklyStats);
                        } else if (state is TaskError) {
                          return SizedBox(
                            height: 200,
                            child: Center(
                              child: Text(
                                'Error: ${state.message}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          );
                        } else {
                          // fallback if no stats loaded yet
                          return const SizedBox(
                            height: 200,
                            child: Center(child: Text('No data')),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),

              DToggleListTile(
                title: "Notifications",
                iconEnabled: Icons.notifications_active,
                iconDisabled: Icons.notifications_off,
                onChanged: (value) {},
              ),

              DToggleListTile(
                title: "Dark Mode",
                iconEnabled: Icons.nightlight_round,
                iconDisabled: Icons.nightlight_outlined,
                onChanged: (value) {},
              ),

              const SizedBox(height: DSizes.spaceBtwItems),
            ],
          );
        },
      ),
    );
  }
}
