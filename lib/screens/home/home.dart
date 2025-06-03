import 'dart:async';

import 'package:dedo/bloc/category/category_bloc.dart';
import 'package:dedo/bloc/task/task_bloc.dart';
import 'package:dedo/screens/category/category_detail.dart';
import 'package:dedo/screens/home/widgets/category_container.dart';
import 'package:dedo/screens/home/widgets/date_timeline.dart';
import 'package:dedo/screens/home/widgets/home_appbar.dart';
import 'package:dedo/screens/home/widgets/task_list.dart';
import 'package:dedo/services/notification_service.dart';
import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/enum.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:dedo/widgets/filter_chip.dart';
import 'package:dedo/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();

  Timer? _debounceTimer;
  final Duration _debounceDelay = const Duration(milliseconds: 500);

  TaskFilter currentFilter = TaskFilter.all;
  SortOption currentSort = SortOption.newest;

  String searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleDateChange(DateTime date) {
    // Cancel any previous timer
    _debounceTimer?.cancel();

    // Start a new timer
    _debounceTimer = Timer(_debounceDelay, () {
      setState(() => _selectedDate = date);
      context.read<TaskBloc>().add(LoadTasks());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DHomeAppbar(),
      body: SingleChildScrollView(
        child: BlocListener<TaskBloc, TaskState>(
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
            } else if (state is TaskError) {
              DHelperFunctions.showSnackBar(
                title: "Error",
                message: state.message,
                icon: Icons.error,
                context: context,
                bgColor: Colors.red,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Search bar
                DTextFormField(
                  controller: _searchController,
                  hintText: "Search tasks...",
                  prefixIcon: Icons.search,
                  title: "",
                  suffixIcon: Icons.clear,
                  onIconPressed: () {
                    _searchController.clear();
                    setState(() => searchQuery = '');
                  },
                  onChanged: (value) => setState(() => searchQuery = value),
                ),

                // Date Timeline
                DDateTimeline(onDateChange: _handleDateChange),

                const SizedBox(height: DSizes.sm + DSizes.xs),

                Text(
                  "Categories",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: DSizes.sm),

                /// Category Row
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, state) {
                    // Handle loading state
                    if (state is CategoryLoading) {
                      return const SizedBox(
                        height: 100,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    // Handle error state
                    if (state is CategoryError) {
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error, color: Colors.red),
                              SizedBox(height: 8),
                              Text(state.message),
                            ],
                          ),
                        ),
                      );
                    }

                    // Get categories from either CategoryLoaded or CategorySuccess state
                    List<dynamic> categories = [];
                    if (state is CategoryLoaded) {
                      categories = state.categories;
                    } else if (state is CategorySuccess) {
                      categories = state.categories;
                    }

                    // Handle empty categories
                    if (categories.isEmpty) {
                      return SizedBox(
                        height: 100,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 32,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No categories available',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Build category list with task counts
                    return BlocBuilder<TaskBloc, TaskState>(
                      builder: (context, taskState) {
                        // Get tasks from either TaskLoaded or TaskSuccess state
                        List<dynamic> tasks = [];
                        if (taskState is TaskDataLoaded) {
                          tasks = taskState.tasks;
                        } else if (taskState is TaskSuccess) {
                          tasks = taskState.tasks;
                        }

                        return SizedBox(
                          height: 100,
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const ClampingScrollPhysics(),
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];

                              final categoryTasks =
                                  tasks
                                      .where(
                                        (task) =>
                                            task.categoryId == category.id,
                                      )
                                      .toList();

                              final totalTasks = categoryTasks.length;

                              final completedTasks =
                                  categoryTasks
                                      .where((task) => task.isCompleted)
                                      .length;

                              final double progress =
                                  totalTasks == 0
                                      ? 0
                                      : completedTasks / totalTasks;

                              return DCategoryContainer(
                                category: category,
                                taskCount: totalTasks,
                                completedTasks: completedTasks,
                                progress: progress,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => CategoryDetailScreen(
                                            category: category,
                                          ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: DSizes.sm),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Tasks",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Row(
                      children: [
                        PopupMenuButton<SortOption>(
                          tooltip: "Sort Tasks",
                          icon: const Icon(Icons.sort),
                          onSelected: (SortOption sort) {
                            setState(() {
                              currentSort = sort;
                            });
                          },
                          itemBuilder:
                              (context) => [
                                const PopupMenuItem(
                                  value: SortOption.newest,
                                  child: Text("Newest First"),
                                ),
                                const PopupMenuItem(
                                  value: SortOption.oldest,
                                  child: Text("Oldest First"),
                                ),
                                const PopupMenuItem(
                                  value: SortOption.titleAsc,
                                  child: Text("Title (A-Z)"),
                                ),
                                const PopupMenuItem(
                                  value: SortOption.titleDesc,
                                  child: Text("Title (Z-A)"),
                                ),
                              ],
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: DSizes.sm),

                /// Task status chip
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip("All", TaskFilter.all),
                      const SizedBox(width: DSizes.xs),
                      _buildFilterChip("Pending", TaskFilter.pending),
                      const SizedBox(width: DSizes.xs),
                      _buildFilterChip("Completed", TaskFilter.completed),
                      ElevatedButton(
                        onPressed: () async {
                          await NotificationService().scheduleNotification(
                            id: 9999,
                            title: 'Test Notification',
                            body: 'This is a test notification',
                            scheduledTime: DateTime.now().add(
                              Duration(seconds: 10),
                            ),
                          );
                          print(
                            'Test notification scheduled for 10 seconds from now',
                          );
                        },
                        child: Text('Test Notification'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: DSizes.sm),

                /// Task List
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: DTaskList(
                    selectedDate: _selectedDate,
                    currentFilter: currentFilter,
                    searchQuery: searchQuery,
                    currentSort: currentSort,
                  ),
                ),

                const SizedBox(height: DSizes.spaceBtwItems),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget for filter chip
  Widget _buildFilterChip(String label, TaskFilter filter) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DFilterChip(
      label: label,
      isSelected: currentFilter == filter,
      onSelected: (selected) {
        setState(() => currentFilter = filter);
      },
      backgroundColor: isDark ? DColors.dark : DColors.light,
      selectedColor: DColors.primary,
      selectedTextColor: DColors.black,
    );
  }
}
