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
import 'package:dedo/features/home/widgets/productivity_card.dart';
import 'package:dedo/features/home/widgets/task_list.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/section_heading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Home dashboard with a neutral editorial productivity card, category
/// preview and today's focused task list.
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

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    context.read<TaskBloc>().add(RefreshAllData());
    context.read<CategoryBloc>().add(LoadCategories());
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  @override
  Widget build(BuildContext context) {
    final username = UserService.username;

    return Scaffold(
      appBar: tabScreenAppBar(context, title: DTexts.appName),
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
        child: RefreshIndicator(
          color: DColors.primary,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              DSizes.sm,
              DSizes.defaultSpace,
              DSizes.defaultSpace,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

                    return DProductivityCard(
                      username: username,
                      tasks: tasks,
                      streakDays: streakDays,
                    );
                  },
                ),
                const SizedBox(height: DSizes.lg),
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
      ),
    );
  }
}
