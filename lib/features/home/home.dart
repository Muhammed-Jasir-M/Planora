import 'dart:async';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/home/widgets/category_list_section.dart';
import 'package:dedo/features/home/widgets/date_timeline.dart';
import 'package:dedo/features/home/widgets/home_appbar.dart';
import 'package:dedo/features/home/widgets/task_list.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/enum.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/shared/widgets/filter_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// HomePage is the main screen displaying tasks and categories.
/// It manages filtering, sorting, and search functionalities,
/// while interacting with TaskBloc and CategoryBloc for state management.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Tracks the currently selected date to filter tasks
  DateTime _selectedDate = DateTime.now();

  // Timer used to debounce date changes to avoid rapid reloading
  Timer? _debounceTimer;
  final Duration _debounceDelay = const Duration(milliseconds: 500);

  // Current filter applied to task list (e.g., all, pending, completed)
  TaskFilter currentFilter = TaskFilter.all;

  // Current sorting option applied to the task list
  SortOption currentSort = SortOption.newest;

  // Current text entered in the search bar
  String searchQuery = '';

  // Controller for the search input to manage text programmatically
  final _searchController = TextEditingController();

  // State to track if user is currently searching in the App Bar
  bool _isSearching = false;

  // State to track if categories section is expanded
  bool _showCategories = true;

  @override
  void initState() {
    super.initState();
    // Initial loading of tasks and categories when the screen is created
    context.read<TaskBloc>().add(LoadTasks());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    // Properly cancel the debounce timer if active and dispose text controller
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Handles date changes from the timeline widget.
  /// Uses debounce to delay action and reduce unnecessary state rebuilds and data fetching.
  void _handleDateChange(DateTime date) {
    // Cancel previous debounce timer to reset delay
    _debounceTimer?.cancel();

    // Set a new debounce timer to update selected date and reload tasks after delay
    _debounceTimer = Timer(_debounceDelay, () {
      setState(() => _selectedDate = date);
      // Notify TaskBloc to reload tasks for the new date filter
      context.read<TaskBloc>().add(LoadTasks());
    });
  }

  // Returns user-friendly status filter text for label indicator
  String _getFilterName(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return "All";
      case TaskFilter.pending:
        return "Pending";
      case TaskFilter.completed:
        return "Completed";
    }
  }

  // Returns user-friendly sort option text for label indicator
  String _getSortName(SortOption sort) {
    switch (sort) {
      case SortOption.newest:
        return "Newest First";
      case SortOption.oldest:
        return "Oldest First";
      case SortOption.titleAsc:
        return "Title (A-Z)";
      case SortOption.titleDesc:
        return "Title (Z-A)";
    }
  }

  // Shows a premium Bottom Sheet for consolidated status filtering and sorting
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = DHelperFunctions.isDarkMode(context);

            Widget buildModalFilterChip(String label, TaskFilter filter) {
              return DFilterChip(
                label: label,
                isSelected: currentFilter == filter,
                onSelected: (selected) {
                  setModalState(() {
                    setState(() {
                      currentFilter = filter;
                    });
                  });
                },
                backgroundColor: isDark ? DColors.dark : DColors.light,
                selectedColor: DColors.primary,
                selectedTextColor: DColors.black,
              );
            }

            Widget buildModalSortChip(String label, SortOption sort) {
              return ChoiceChip(
                label: Text(label),
                selected: currentSort == sort,
                onSelected: (selected) {
                  if (selected) {
                    setModalState(() {
                      setState(() {
                        currentSort = sort;
                      });
                    });
                  }
                },
                selectedColor: DColors.primary,
                backgroundColor: isDark ? DColors.dark : DColors.light,
                labelStyle: TextStyle(
                  color: currentSort == sort
                      ? DColors.black
                      : (isDark ? DColors.white : DColors.dark),
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: DSizes.md, vertical: DSizes.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    "Sort & Filter Tasks",
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    "Status Filter",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: DSizes.sm),
                  Row(
                    children: [
                      buildModalFilterChip("All", TaskFilter.all),
                      const SizedBox(width: DSizes.xs),
                      buildModalFilterChip("Pending", TaskFilter.pending),
                      const SizedBox(width: DSizes.xs),
                      buildModalFilterChip("Completed", TaskFilter.completed),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Text(
                    "Sort Options",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: DSizes.sm),
                  Wrap(
                    spacing: DSizes.sm,
                    runSpacing: DSizes.xs,
                    children: [
                      buildModalSortChip("Newest First", SortOption.newest),
                      buildModalSortChip("Oldest First", SortOption.oldest),
                      buildModalSortChip("Title (A-Z)", SortOption.titleAsc),
                      buildModalSortChip("Title (Z-A)", SortOption.titleDesc),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DHomeAppbar(
        isSearching: _isSearching,
        searchController: _searchController,
        onSearchToggled: () {
          setState(() {
            _isSearching = !_isSearching;
            if (!_isSearching) {
              _searchController.clear();
              searchQuery = '';
            }
          });
          // Refresh list on toggle
          context.read<TaskBloc>().add(LoadTasks());
        },
        onSearchChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
      ),

      // Listen to TaskBloc state changes to show feedback messages (success or error)
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskSuccess) {
            // Show green success snackbar and refresh task list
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
            // Show red error snackbar with relevant message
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

              // Horizontal date selector for filtering tasks by selected date
              DDateTimeline(onDateChange: _handleDateChange),
              const SizedBox(height: DSizes.md),

              // Section header for categories with expand/collapse toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Categories",
                    style: Theme.of(context).textTheme.headlineSmall,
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
                // Category list section displaying all categories with task counts
                DCategoryListSection(),
              ],
              const SizedBox(height: DSizes.md),

              // Header row for task list with consolidated sort/filter tune button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tasks",
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${_getFilterName(currentFilter)} · ${_getSortName(currentSort)}",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: DColors.darkGrey.withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),

                  // Consolidated Sort & Filter bottom sheet trigger
                  IconButton(
                    tooltip: "Sort & Filter",
                    icon: const Icon(Icons.tune),
                    onPressed: _showFilterBottomSheet,
                  ),
                ],
              ),
              const SizedBox(height: DSizes.sm),

              // Main task list widget with all active filters and sorting applied
              DTaskList(
                selectedDate: _selectedDate,
                currentFilter: currentFilter,
                searchQuery: searchQuery,
                currentSort: currentSort,
              ),
              const SizedBox(height: DSizes.md),
            ],
          ),
        ),
      ),
    );
  }
}
