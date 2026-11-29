import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/enum.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/data/models/category_model.dart';
import 'package:dedo/data/models/task_model.dart';
import 'package:dedo/features/category/bloc/category_bloc.dart';
import 'package:dedo/features/task/add_task.dart';
import 'package:dedo/features/task/bloc/task_bloc.dart';
import 'package:dedo/features/task/widgets/task_filter_sort_sheet.dart';
import 'package:dedo/shared/widgets/task_tile.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:dedo/shared/widgets/empty_state.dart';
import 'package:dedo/shared/widgets/option_chip.dart';
import 'package:dedo/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Tasks screen with a Finora-style collapsible search, quick status chips,
/// and a dedicated filter & sort sheet.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  String _searchQuery = '';
  TaskFilters _filters = const TaskFilters();
  bool _showSearchAndFilters = true;

  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(LoadTasks());
    context.read<CategoryBloc>().add(LoadCategories());
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFiltersOrSort =>
      _filters.hasActiveFilters || _searchQuery.isNotEmpty;

  DateTime? _parseTaskDate(String value) {
    try {
      final parts = value.split('/');
      if (parts.length == 3) {
        return DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    } catch (_) {}
    return null;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _matchesStatus(TaskModel task, TaskStatusFilter status) {
    final taskDate = _parseTaskDate(task.date);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return switch (status) {
      TaskStatusFilter.all => true,
      TaskStatusFilter.pending => !task.isCompleted,
      TaskStatusFilter.completed => task.isCompleted,
      TaskStatusFilter.overdue =>
        !task.isCompleted && taskDate != null && taskDate.isBefore(today),
    };
  }

  bool _matchesPeriod(TaskModel task, TaskPeriodFilter period) {
    if (period == TaskPeriodFilter.all) return true;

    final taskDate = _parseTaskDate(task.date);
    if (taskDate == null) return true;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(taskDate.year, taskDate.month, taskDate.day);

    return switch (period) {
      TaskPeriodFilter.today => _isSameDay(taskDay, today),
      TaskPeriodFilter.upcoming => taskDay.isAfter(today) && !task.isCompleted,
      TaskPeriodFilter.thisWeek => () {
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return !taskDay.isBefore(startOfWeek) && !taskDay.isAfter(endOfWeek);
      }(),
      TaskPeriodFilter.all => true,
    };
  }

  List<TaskModel> _filterAndSort(List<TaskModel> allTasks) {
    final filtered =
        allTasks.where((task) {
          if (!_matchesPeriod(task, _filters.period)) return false;
          if (!_matchesStatus(task, _filters.status)) return false;
          if (_filters.categoryId != null &&
              task.categoryId != _filters.categoryId) {
            return false;
          }
          if (_searchQuery.isNotEmpty) {
            final query = _searchQuery.toLowerCase();
            final matchesTitle = task.title.toLowerCase().contains(query);
            final matchesNote = task.note.toLowerCase().contains(query);
            if (!matchesTitle && !matchesNote) return false;
          }
          return true;
        }).toList();

    int compareByDate(TaskModel a, TaskModel b) {
      final dateA = _parseTaskDate(a.date);
      final dateB = _parseTaskDate(b.date);
      if (dateA != null && dateB != null) {
        final byDate = dateA.compareTo(dateB);
        if (byDate != 0) return byDate;
      }
      return a.startTime.compareTo(b.startTime);
    }

    switch (_filters.sortOrder) {
      case SortOption.newest:
        filtered.sort((a, b) => compareByDate(b, a));
        break;
      case SortOption.oldest:
        filtered.sort(compareByDate);
        break;
      case SortOption.titleAsc:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case SortOption.titleDesc:
        filtered.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
        break;
    }

    return filtered;
  }

  List<CategoryModel> _currentCategories() {
    final state = context.read<CategoryBloc>().state;
    if (state is CategoryLoaded) return state.categories;
    if (state is CategorySuccess) return state.categories;
    return const [];
  }

  CategoryModel? _categoryFor(TaskModel task) {
    if (task.categoryId == null) return null;
    for (final category in _currentCategories()) {
      if (category.id == task.categoryId) return category;
    }
    return null;
  }

  void _openFiltersSortSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (context.read<CategoryBloc>().state is CategoryLoading) {
      context.read<CategoryBloc>().add(LoadCategories());
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (ctx) => TaskFilterSortSheet(
            filters: _filters,
            categories: _currentCategories(),
            hasActiveSearch: _searchQuery.isNotEmpty,
            onChanged: (filters) => setState(() => _filters = filters),
            onReset: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
                _filters = const TaskFilters();
              });
            },
          ),
    );
  }

  void _toggleSearchAndFilters() {
    HapticFeedback.selectionClick();
    setState(() {
      _showSearchAndFilters = !_showSearchAndFilters;
      if (!_showSearchAndFilters) {
        _searchFocusNode.unfocus();
      }
    });
  }

  void _selectQuickStatus(TaskStatusFilter status) {
    HapticFeedback.selectionClick();
    setState(() {
      _filters = _filters.copyWith(
        period: TaskPeriodFilter.all,
        status: status,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Tasks',
        actions: [
          IconButton(
            onPressed: _toggleSearchAndFilters,
            tooltip:
                _showSearchAndFilters
                    ? 'Hide search & filters'
                    : 'Show search & filters',
            icon: Badge(
              isLabelVisible: !_showSearchAndFilters && _hasActiveFiltersOrSort,
              smallSize: 8,
              child: Icon(
                _showSearchAndFilters
                    ? Icons.search_off_rounded
                    : Icons.search_rounded,
              ),
            ),
          ),
          IconButton(
            onPressed: _openFiltersSortSheet,
            tooltip: 'Filter & sort',
            icon: Badge(
              isLabelVisible: _hasActiveFiltersOrSort,
              smallSize: 8,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          if (taskState is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (taskState is TaskError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(DSizes.defaultSpace),
                child: DEmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load tasks',
                  subtitle: taskState.message,
                  actionLabel: 'Try again',
                  onAction: () => context.read<TaskBloc>().add(LoadTasks()),
                ),
              ),
            );
          }

          List<TaskModel> allTasks = [];
          if (taskState is TaskDataLoaded) {
            allTasks = taskState.tasks;
          } else if (taskState is TaskSuccess) {
            allTasks = taskState.tasks;
          }

          final filteredTasks = _filterAndSort(allTasks);

          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          int pendingCount = 0;
          int doneCount = 0;
          int overdueCount = 0;

          for (final task in allTasks) {
            if (task.isCompleted) {
              doneCount++;
            } else {
              pendingCount++;
              final date = _parseTaskDate(task.date);
              if (date != null && date.isBefore(today)) {
                overdueCount++;
              }
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                sizeCurve: Curves.easeOutCubic,
                crossFadeState:
                    _showSearchAndFilters
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                firstChild: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DSizes.defaultSpace,
                        DSizes.xs,
                        DSizes.defaultSpace,
                        0,
                      ),
                      child: DTextFormField(
                        controller: _searchController,
                        title: 'Search',
                        hintText: 'Title or note',
                        prefixIcon: Icons.search_rounded,
                        suffixWidget:
                            _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                ),
                        onChanged:
                            (value) =>
                                setState(() => _searchQuery = value.trim()),
                      ),
                    ),
                    _buildQuickFilterChips(),
                  ],
                ),
                secondChild: const SizedBox(width: double.infinity),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DSizes.defaultSpace,
                  vertical: DSizes.xs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${filteredTasks.length} ${filteredTasks.length == 1 ? 'task' : 'tasks'}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color:
                              isDark
                                  ? DColors.darkInkSecondary
                                  : DColors.lightInkSecondary,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        _statusPill('$pendingCount pending', DColors.warmAmber),
                        _statusPill('$doneCount done', DColors.forestSage),
                        if (overdueCount > 0)
                          _statusPill(
                            '$overdueCount overdue',
                            DColors.terracotta,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child:
                    filteredTasks.isEmpty
                        ? DEmptyState(
                          icon:
                              allTasks.isEmpty
                                  ? Icons.checklist_rounded
                                  : Icons.search_off_rounded,
                          title:
                              allTasks.isEmpty
                                  ? 'No tasks yet'
                                  : 'No matching tasks',
                          subtitle:
                              allTasks.isEmpty
                                  ? 'Create your first task to get started.'
                                  : 'Try changing your search or filters.',
                          actionLabel: allTasks.isEmpty ? 'Create Task' : null,
                          onAction:
                              allTasks.isEmpty
                                  ? () => DHelperFunctions.navigateToScreen(
                                    context,
                                    const AddTaskScreen(),
                                  )
                                  : null,
                        )
                        : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            DSizes.defaultSpace,
                            DSizes.sm,
                            DSizes.defaultSpace,
                            80,
                          ),
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            return DTaskTile(
                              task: task,
                              category: _categoryFor(task),
                              showDate: true,
                            );
                          },
                        ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuickFilterChips() {
    final isAllSelected =
        _filters.period == TaskPeriodFilter.all &&
        _filters.status == TaskStatusFilter.all;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        DSizes.defaultSpace,
        DSizes.sm,
        DSizes.defaultSpace,
        DSizes.sm,
      ),
      child: Row(
        children: [
          DOptionChip(
            label: 'All',
            icon: Icons.tune_rounded,
            compact: true,
            selected: isAllSelected,
            onTap: () => _selectQuickStatus(TaskStatusFilter.all),
          ),
          const SizedBox(width: DSizes.xs + 2),
          DOptionChip(
            label: 'Pending',
            icon: Icons.pending_actions_rounded,
            compact: true,
            selected: _filters.status == TaskStatusFilter.pending,
            accentColor: DColors.warmAmber,
            onTap: () => _selectQuickStatus(TaskStatusFilter.pending),
          ),
          const SizedBox(width: DSizes.xs + 2),
          DOptionChip(
            label: 'Completed',
            icon: Icons.check_circle_outline_rounded,
            compact: true,
            selected: _filters.status == TaskStatusFilter.completed,
            accentColor: DColors.forestSage,
            onTap: () => _selectQuickStatus(TaskStatusFilter.completed),
          ),
          const SizedBox(width: DSizes.xs + 2),
          DOptionChip(
            label: 'Overdue',
            icon: Icons.warning_amber_rounded,
            compact: true,
            selected: _filters.status == TaskStatusFilter.overdue,
            accentColor: DColors.terracotta,
            onTap: () => _selectQuickStatus(TaskStatusFilter.overdue),
          ),
        ],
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
