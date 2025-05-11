import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/screens/profile/widgets/stat_card.dart';
import 'package:dedo/screens/profile/widgets/todo_trend_chart.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:dedo/widgets/appbar.dart';
import 'package:dedo/widgets/container.dart';
import 'package:dedo/widgets/toggle_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar(title: const Text("Profile")),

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
            padding: const EdgeInsets.all(DSizes.md),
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

              const SizedBox(height: DSizes.spaceBtwSections),

              // Graph Card
              DContainer(
                boxShadow: [
                  BoxShadow(
                    color:
                        DHelperFunctions.isDarkMode(context)
                            ? Colors.white54
                            : Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
                padding: const EdgeInsets.all(DSizes.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Todo Completion Trend",
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    const SizedBox(height: DSizes.md),

                    DTodoTrendChart(weeklyData: weeklyCompletion),
                  ],
                ),
              ),

              const SizedBox(height: DSizes.md),

              DToggleListTile(
                title: "Notifications",
                iconEnabled: Icons.notifications_active,
                iconDisabled: Icons.notifications_off,
                onChanged: (value) {},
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
            ],
          );
        },
      ),
    );
  }
}
