import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/constants/text.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/category/category.dart';
import 'package:planora/features/home/schedule_timeline_screen.dart';
import 'package:planora/features/home/widgets/category_card_container.dart';
import 'package:planora/features/home/widgets/daily_routine_card.dart';
import 'package:planora/features/home/widgets/daily_routine_skeleton.dart';
import 'package:planora/features/home/widgets/overdue_task_list.dart';
import 'package:planora/features/home/widgets/productivity_card.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/container.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Redesigned Home screen following the Hybrid Modern Editorial design.
/// Features top greeting with formatted date, Today's Focus card without progress bar,
/// expandable Category card, and a Priority Action List.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenNotes,
    required this.onOpenChecklists,
  });

  /// Opens the notes screen. Supplied by [MainPage] so this feature does not
  /// import another feature's screen directly.
  final VoidCallback onOpenNotes;

  /// Opens the reusable quick lists screen, also supplied by [MainPage].
  final VoidCallback onOpenChecklists;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final taskBloc = context.read<TaskBloc>();
    if (taskBloc.state is TaskInitial) {
      taskBloc.add(RefreshAllData());
    }
    final categoryBloc = context.read<CategoryBloc>();
    if (categoryBloc.state is CategoryLoading) {
      categoryBloc.add(LoadCategories());
    }
  }

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    context.read<TaskBloc>().add(RefreshAllData());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    final username = UserService.username;
    final isDark = DHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: DTexts.appName,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            tooltip: 'Schedule Timeline',
            onPressed: () => DHelperFunctions.navigateToScreen(
              context,
              const ScheduleTimelineScreen(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Manage Categories',
            onPressed: () => DHelperFunctions.navigateToScreen(
              context,
              const CategoryScreen(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.checklist_rounded),
            tooltip: 'Quick Lists',
            onPressed: widget.onOpenChecklists,
          ),
          IconButton(
            icon: const Icon(Icons.notes_rounded),
            tooltip: 'Notes',
            onPressed: widget.onOpenNotes,
          ),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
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
              DSizes.xs,
              DSizes.defaultSpace,
              DSizes.defaultSpace,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Welcome Card
                DContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DSizes.md,
                    vertical: DSizes.sm + DSizes.xs,
                  ),
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusXl),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: DColors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back!',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: isDark
                                        ? DColors.darkInkSecondary
                                        : DColors.lightInkSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            const SizedBox(height: DSizes.xs),
                            Text(
                              username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: DSizes.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DSizes.sm + DSizes.xs,
                          vertical: DSizes.xs,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? DColors.darkSurfaceSubtle
                              : DColors.lightSurfaceSubtle,
                          borderRadius: BorderRadius.circular(
                            DSizes.cardRadius,
                          ),
                          border: Border.all(
                            color: isDark
                                ? DColors.darkBorder
                                : DColors.lightBorder,
                            width: DSizes.hairlineBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: DSizes.iconXs,
                              color: DColors.primary,
                            ),
                            const SizedBox(width: DSizes.xs),
                            Text(
                              DateFormat('EEE, d MMM').format(DateTime.now()),
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: isDark
                                        ? DColors.darkInkSecondary
                                        : DColors.lightInkSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DSizes.md),

                // 2. Today's Focus Card (Without Progress Bar)
                BlocBuilder<TaskBloc, TaskState>(
                  buildWhen: (previous, current) => previous != current,
                  builder: (context, state) {
                    if (state is TaskInitial || state is TaskLoading) {
                      return const DProductivityCardSkeleton();
                    }

                    List<TaskModel> tasks = [];
                    int streakDays = 0;

                    if (state is TaskDataLoaded) {
                      tasks = state.tasks;
                      streakDays = state.streakDays;
                    } else if (state is TaskSuccess) {
                      tasks = state.tasks;
                    }

                    return DProductivityCard(
                      tasks: tasks,
                      streakDays: streakDays,
                    );
                  },
                ),
                const SizedBox(height: DSizes.md),

                // 3. Today's Schedule Card (Unified today's routines & one-off tasks)
                BlocBuilder<TaskBloc, TaskState>(
                  buildWhen: (previous, current) => previous != current,
                  builder: (context, taskState) {
                    if (taskState is TaskInitial || taskState is TaskLoading) {
                      return const DDailyRoutineSkeleton();
                    }

                    List<TaskModel> tasks = [];
                    if (taskState is TaskDataLoaded) {
                      tasks = taskState.tasks;
                    } else if (taskState is TaskSuccess) {
                      tasks = taskState.tasks;
                    }

                    return BlocBuilder<CategoryBloc, CategoryState>(
                      builder: (context, catState) {
                        List<CategoryModel> categories = [];
                        if (catState is CategoryLoaded) {
                          categories = catState.categories;
                        } else if (catState is CategorySuccess) {
                          categories = catState.categories;
                        }

                        return DailyRoutineCard(
                          selectedDate: DateTime.now(),
                          tasks: tasks,
                          categories: categories,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: DSizes.md),

                // 4. Categories Card (hidden when no categories have tasks)
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, catState) {
                    return BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, taskState) {
                        final isLoading = catState is CategoryLoading;
                        final categories = switch (catState) {
                          CategoryLoaded(:final categories) => categories,
                          CategorySuccess(:final categories) => categories,
                          _ => const <CategoryModel>[],
                        };
                        final tasks = switch (taskState) {
                          TaskDataLoaded(:final tasks) => tasks,
                          TaskSuccess(:final tasks) => tasks,
                          _ => const <TaskModel>[],
                        };
                        final categoryIdsWithTasks = tasks
                            .map((t) => t.categoryId)
                            .whereType<String>()
                            .toSet();
                        final hasNonEmptyCategory = categories.any(
                          (c) => categoryIdsWithTasks.contains(c.id),
                        );
                        if (!isLoading && !hasNonEmptyCategory) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DSectionHeading(
                              title: 'Categories',
                              buttontitle: 'Manage',
                              onPressed: () =>
                                  DHelperFunctions.navigateToScreen(
                                    context,
                                    const CategoryScreen(),
                                  ),
                            ),
                            const SizedBox(height: DSizes.xs),
                            const DCategoryCardContainer(),
                            const SizedBox(height: DSizes.sm),
                          ],
                        );
                      },
                    );
                  },
                ),

                // 5. Overdue Tasks (only appears when one-off overdue tasks exist)
                const DOverdueTaskList(),
                const SizedBox(height: DSizes.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
