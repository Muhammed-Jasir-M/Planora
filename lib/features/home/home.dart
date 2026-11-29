import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/enum.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/constants/text.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/features/home/widgets/category_list_section.dart';
import 'package:dedo/features/home/widgets/task_list.dart';
import 'package:dedo/features/task/add_task.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/section_heading.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Redesigned HomeScreen with Finora-style Productivity Hero Card,
/// category carousel, and today's focused task list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
    context.read<TaskBloc>().add(LoadStreak());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    final username = UserService.username;

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: false,
        title: Text(
          DTexts.appName,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Categories',
            onPressed:
                () => DHelperFunctions.navigateToScreen(
                  context,
                  const CategoryScreen(),
                ),
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.add),
            tooltip: 'Add Task',
            onPressed:
                () => DHelperFunctions.navigateToScreen(
                  context,
                  const AddTaskScreen(),
                ),
          ),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskSuccess) {
            DHelperFunctions.showSnackBar(
              title: 'Success',
              message: state.message,
              icon: Icons.check_circle,
              context: context,
              bgColor: DColors.forestSage,
            );
            context.read<TaskBloc>().add(LoadTasks());
          }
          if (state is TaskError) {
            DHelperFunctions.showSnackBar(
              title: 'Error',
              message: state.message,
              icon: Icons.error,
              context: context,
              bgColor: DColors.terracotta,
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: DSizes.sm),

              // Productivity Hero Card
              BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  List<TaskModel> tasks = [];
                  int streakDays = 0;

                  if (state is TaskDataLoaded) {
                    tasks = state.tasks;
                    streakDays = state.streakDays;
                  } else if (state is TaskSuccess) {
                    tasks = state.tasks;
                  }

                  final todayStr = DateFormat(
                    'dd/MM/yyyy',
                  ).format(DateTime.now());
                  final todayTasks =
                      tasks.where((t) => t.date == todayStr).toList();
                  final todayTotal = todayTasks.length;
                  final todayCompleted =
                      todayTasks.where((t) => t.isCompleted).length;
                  final todayProgress =
                      todayTotal == 0 ? 0.0 : todayCompleted / todayTotal;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(DSizes.md),
                    decoration: BoxDecoration(
                      gradient: DColors.floatingButtonGradient,
                      borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      boxShadow: [
                        BoxShadow(
                          color: DColors.primary.withValues(alpha: 0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat(
                                    'EEEE, d MMMM',
                                  ).format(DateTime.now()),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Hello, $username',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            if (streakDays > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department,
                                      size: 16,
                                      color: Colors.amberAccent,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$streakDays day${streakDays > 1 ? 's' : ''}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: DSizes.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              todayTotal == 0
                                  ? 'No tasks scheduled for today'
                                  : '$todayCompleted of $todayTotal tasks completed',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${(todayProgress * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: todayProgress,
                            minHeight: 7,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.25,
                            ),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: DSizes.lg),

              // Categories Section
              DSectionHeading(
                title: 'Categories',
                buttontitle: 'Manage',
                onPressed:
                    () => DHelperFunctions.navigateToScreen(
                      context,
                      const CategoryScreen(),
                    ),
              ),
              const SizedBox(height: DSizes.xs),
              const DCategoryListSection(),

              const SizedBox(height: DSizes.lg),

              // Today's Tasks Section
              const DSectionHeading(
                title: "Today's Tasks",
                showActionbutton: false,
              ),
              const SizedBox(height: DSizes.xs),

              DTaskList(
                selectedDate: DateTime.now(),
                currentFilter: TaskFilter.all,
                searchQuery: '',
                currentSort: SortOption.newest,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
