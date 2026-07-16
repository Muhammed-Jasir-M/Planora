import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/home/widgets/category_list_section.dart';
import 'package:dedo/features/home/widgets/task_list.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/enum.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/core/services/user_services.dart';
import 'package:dedo/core/theme/bloc/theme_bloc.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/features/category/category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// HomeScreen is the user's dashboard showing today's tasks and category progresses.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // State to track if categories section is expanded
  bool _showCategories = true;

  @override
  void initState() {
    super.initState();
    // Refresh tasks and categories when the screen is viewed
    context.read<TaskBloc>().add(LoadTasks());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final username = UserService.username;

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: false,
        title: Text(
          "Dedo",
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          /// Theme Switcher Button (toggles light/dark mode)
          BlocBuilder<ThemeBloc, ThemeMode>(
            builder: (context, state) {
              return IconButton(
                icon: Icon(
                  state == ThemeMode.dark ? Icons.nightlight_round : Icons.wb_sunny,
                ),
                onPressed: () {
                  context.read<ThemeBloc>().add(
                        ThemeChangedEvent(state == ThemeMode.dark ? false : true),
                      );
                },
              );
            },
          ),

          /// Category Manager Screen Launcher
          IconButton(
            icon: const Icon(Icons.category_outlined),
            onPressed: () {
              DHelperFunctions.navigateToScreen(context, const CategoryScreen());
            },
          ),
        ],
      ),

      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskSuccess) {
            DHelperFunctions.showSnackBar(
              title: "Success",
              message: state.message,
              icon: Icons.check_circle,
              context: context,
              bgColor: Colors.green,
            );
            context.read<TaskBloc>().add(LoadTasks());
          }

          if (state is TaskError) {
            DHelperFunctions.showSnackBar(
              title: "Error",
              message: state.message,
              icon: Icons.error,
              context: context,
              bgColor: Colors.red,
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: DSizes.sm),

              // Personalized User Greeting
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(DSizes.md),
                decoration: BoxDecoration(
                  color: isDark ? DColors.darkContainer : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: isDark
                      ? null
                      : Border.all(color: Colors.black.withValues(alpha: 0.05)),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DColors.primary.withValues(alpha: 0.15),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: DColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: DSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Welcome back,",
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: isDark ? Colors.white60 : DColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            username,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: DSizes.md),

              // Section header for categories with expand/collapse toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Categories",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: Icon(
                      _showCategories ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    ),
                    onPressed: () {
                      setState(() {
                        _showCategories = !_showCategories;
                      });
                    },
                  ),
                ],
              ),

              if (_showCategories) ...[
                const SizedBox(height: DSizes.xs),
                // Category list section displaying category cards with task progress
                DCategoryListSection(),
              ],
              const SizedBox(height: DSizes.md),

              // Header for today's tasks
              Text(
                "Today's Tasks",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: DSizes.sm),

              // Today's Task list
              DTaskList(
                selectedDate: DateTime.now(),
                currentFilter: TaskFilter.all,
                searchQuery: "",
                currentSort: SortOption.newest,
              ),
              const SizedBox(height: DSizes.md),
            ],
          ),
        ),
      ),
    );
  }
}
