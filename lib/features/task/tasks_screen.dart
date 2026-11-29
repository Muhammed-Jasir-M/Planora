import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/category/category.dart';
import 'package:dedo/features/task/add_task.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/task/widgets/task_tile.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum TaskPeriodFilter {
  today('Today'),
  upcoming('Upcoming'),
  thisWeek('This Week'),
  overdue('Overdue'),
  completed('Completed'),
  all('All Tasks');

  const TaskPeriodFilter(this.label);
  final String label;
}

/// Redesigned Tasks screen featuring Finora-style Period Filters,
/// real-time search, category chips, summary status banner, and tactile editorial cards.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  TaskPeriodFilter _selectedPeriod = TaskPeriodFilter.today;
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime? _parseTaskDate(String dateStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (_) {}
    return null;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _matchesPeriod(TaskModel task, TaskPeriodFilter period) {
    final taskDate = _parseTaskDate(task.date);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (period == TaskPeriodFilter.completed) {
      return task.isCompleted;
    }

    if (period == TaskPeriodFilter.all) {
      return true;
    }

    if (taskDate == null) {
      return true;
    }

    final taskDay = DateTime(taskDate.year, taskDate.month, taskDate.day);

    switch (period) {
      case TaskPeriodFilter.today:
        return _isSameDay(taskDay, today);
      case TaskPeriodFilter.upcoming:
        return taskDay.isAfter(today) && !task.isCompleted;
      case TaskPeriodFilter.thisWeek:
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return !taskDay.isBefore(startOfWeek) && !taskDay.isAfter(endOfWeek);
      case TaskPeriodFilter.overdue:
        return taskDay.isBefore(today) && !task.isCompleted;
      case TaskPeriodFilter.completed:
      case TaskPeriodFilter.all:
        return true;
    }
  }

  List<TaskModel> _filterTasks(List<TaskModel> allTasks) {
    return allTasks.where((task) {
      // Period filter
      if (!_matchesPeriod(task, _selectedPeriod)) {
        return false;
      }

      // Category filter
      if (_selectedCategoryId != null &&
          task.categoryId != _selectedCategoryId) {
        return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesTitle = task.title.toLowerCase().contains(q);
        final matchesNote = task.note.toLowerCase().contains(q);
        if (!matchesTitle && !matchesNote) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: DAppBar(
        showBackArrow: false,
        title: Text(
          'Tasks',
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
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          List<TaskModel> allTasks = [];
          if (taskState is TaskDataLoaded) {
            allTasks = taskState.tasks;
          } else if (taskState is TaskSuccess) {
            allTasks = taskState.tasks;
          }

          final filteredTasks = _filterTasks(allTasks);

          // Calculate summary counts
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          int pendingCount = 0;
          int doneCount = 0;
          int overdueCount = 0;

          for (final t in allTasks) {
            if (t.isCompleted) {
              doneCount++;
            } else {
              pendingCount++;
              final d = _parseTaskDate(t.date);
              if (d != null && d.isBefore(today)) {
                overdueCount++;
              }
            }
          }

          return Column(
            children: [
              // Search & Period Controls
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.md,
                  DSizes.xs,
                  DSizes.md,
                  0,
                ),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      onChanged:
                          (val) => setState(() => _searchQuery = val.trim()),
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search tasks by title or note...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon:
                            _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: DSizes.md,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor:
                            isDark ? DColors.cardDark : DColors.cardLight,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            DSizes.cardRadius,
                          ),
                          borderSide: BorderSide(
                            color:
                                isDark
                                    ? DColors.darkBorder
                                    : DColors.lightBorder,
                            width: 1.0,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            DSizes.cardRadius,
                          ),
                          borderSide: BorderSide(
                            color:
                                isDark
                                    ? DColors.darkBorder
                                    : DColors.lightBorder,
                            width: 1.0,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            DSizes.cardRadius,
                          ),
                          borderSide: const BorderSide(
                            color: DColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: DSizes.sm),

                    // Period Filter Pills Bar
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: TaskPeriodFilter.values.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final period = TaskPeriodFilter.values[index];
                          final isSelected = _selectedPeriod == period;

                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _selectedPeriod = period);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? DColors.primary
                                        : (isDark
                                            ? DColors.cardDark
                                            : DColors.cardLight),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? DColors.primary
                                          : (isDark
                                              ? DColors.darkBorder
                                              : DColors.lightBorder),
                                  width: 1.0,
                                ),
                              ),
                              child: Text(
                                period.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                  color:
                                      isSelected
                                          ? Colors.black
                                          : (isDark
                                              ? DColors.darkInkPrimary
                                              : DColors.lightInkPrimary),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: DSizes.sm),

                    // Category Filter Pills
                    BlocBuilder<CategoryBloc, CategoryState>(
                      builder: (context, catState) {
                        List<CategoryModel> categories = [];
                        if (catState is CategoryLoaded) {
                          categories = catState.categories;
                        } else if (catState is CategorySuccess) {
                          categories = catState.categories;
                        }

                        if (categories.isEmpty) return const SizedBox.shrink();

                        return SizedBox(
                          height: 32,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _categoryFilterChip(
                                label: 'All Categories',
                                isSelected: _selectedCategoryId == null,
                                color: DColors.primary,
                                onTap:
                                    () => setState(
                                      () => _selectedCategoryId = null,
                                    ),
                              ),
                              ...categories.map(
                                (c) => _categoryFilterChip(
                                  label: c.name,
                                  isSelected: _selectedCategoryId == c.id,
                                  color: Color(c.color),
                                  onTap:
                                      () => setState(
                                        () => _selectedCategoryId = c.id,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: DSizes.xs),

              // Summary Status Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.md,
                  vertical: DSizes.xs,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filteredTasks.length} ${filteredTasks.length == 1 ? 'task' : 'tasks'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color:
                            isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                      ),
                    ),
                    Row(
                      children: [
                        _statusPill('$pendingCount pending', DColors.warmAmber),
                        const SizedBox(width: 6),
                        _statusPill('$doneCount done', DColors.forestSage),
                        if (overdueCount > 0) ...[
                          const SizedBox(width: 6),
                          _statusPill(
                            '$overdueCount overdue',
                            DColors.terracotta,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Task List Area
              Expanded(
                child:
                    filteredTasks.isEmpty
                        ? DEmptyState(
                          icon: Icons.checklist_rounded,
                          title:
                              _searchQuery.isNotEmpty
                                  ? 'No matching tasks'
                                  : 'No ${_selectedPeriod.label.toLowerCase()}',
                          subtitle:
                              _searchQuery.isNotEmpty
                                  ? 'Try searching with different keywords.'
                                  : 'Stay productive by scheduling your next objective.',
                          actionLabel: 'Create Task',
                          onAction:
                              () => DHelperFunctions.navigateToScreen(
                                context,
                                const AddTaskScreen(),
                              ),
                        )
                        : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            DSizes.md,
                            DSizes.sm,
                            DSizes.md,
                            80,
                          ),
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            return DTaskTile(task: task);
                          },
                        ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _categoryFilterChip({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? color.withValues(alpha: 0.16)
                    : (isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isSelected
                      ? color
                      : (isDark ? DColors.darkBorder : DColors.lightBorder),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color:
                      isSelected
                          ? (isDark ? Colors.white : Colors.black)
                          : (isDark
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
