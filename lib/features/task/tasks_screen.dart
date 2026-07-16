import 'dart:async';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/home/widgets/date_timeline.dart';
import 'package:dedo/features/home/widgets/task_list.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/enum.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/shared/widgets/filter_chip.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  DateTime _selectedDate = DateTime.now();
  Timer? _debounceTimer;
  final Duration _debounceDelay = const Duration(milliseconds: 300);

  TaskFilter currentFilter = TaskFilter.all;
  SortOption currentSort = SortOption.newest;
  String searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleDateChange(DateTime date) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDelay, () {
      setState(() => _selectedDate = date);
      context.read<TaskBloc>().add(LoadTasks());
    });
  }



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
                  color:
                      currentSort == sort
                          ? DColors.black
                          : (isDark ? DColors.white : DColors.dark),
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: DSizes.md,
                vertical: DSizes.lg,
              ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: false,
        title: Text(
          "Tasks",
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            onPressed:
                () => DHelperFunctions.navigateToScreen(
                  context,
                  const CategoryScreen(),
                ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: DSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: DSizes.sm),
            DDateTimeline(onDateChange: _handleDateChange),
            const SizedBox(height: DSizes.md),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: "Search tasks",
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon:
                    searchQuery.isEmpty
                        ? null
                        : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => searchQuery = '');
                          },
                        ),
                filled: true,
                fillColor: isDark ? DColors.darkContainer : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: DSizes.md,
                  vertical: DSizes.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color:
                        isDark
                            ? Colors.white10
                            : Colors.black.withValues(alpha: 0.06),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color:
                        isDark
                            ? Colors.white10
                            : Colors.black.withValues(alpha: 0.06),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: DColors.primary,
                    width: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: DSizes.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tasks List",
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: "Sort & Filter",
                  icon: const Icon(Icons.tune),
                  onPressed: _showFilterBottomSheet,
                ),
              ],
            ),
            const SizedBox(height: DSizes.sm),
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
    );
  }
}
