import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/task/add_task.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/features/task/widgets/task_filter_sort_sheet.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:planora/shared/widgets/shimmer_skeleton.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/task_tile.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Redesigned Tasks screen following the Hybrid Modern Editorial design.
/// - Default filter is Pending tasks.
/// - Collapsible search bar toggled from AppBar.
/// - Quick status filter chips with count numbers and no icons.
/// - Removed redundant bottom counter chips and reduced spacing.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  String _searchQuery = '';
  bool _isSearchVisible = true;
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};
  // Default filter set to Pending tasks, sorted earliest to be done first (ascending)
  TaskFilters _filters = const TaskFilters(
    status: TaskStatusFilter.pending,
    sortOrder: SortOption.oldest,
  );

  void _toggleSelection(int taskId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(taskId)) {
        _selectedIds.remove(taskId);
        if (_selectedIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedIds.add(taskId);
      }
    });
  }

  void _rescheduleSelected(DateTime targetDate) {
    if (_selectedIds.isEmpty) return;
    final formatted = DateFormat('dd/MM/yyyy').format(targetDate);
    HapticFeedback.lightImpact();
    context.read<TaskBloc>().add(
      BulkRescheduleTasks(taskIds: _selectedIds.toList(), newDate: formatted),
    );
    setState(() {
      _selectedIds.clear();
      _isSelectionMode = false;
    });
  }

  @override
  void initState() {
    super.initState();
    if (context.read<TaskBloc>().state is TaskInitial) {
      context.read<TaskBloc>().add(RefreshAllData());
    }
    if (context.read<CategoryBloc>().state is CategoryLoading) {
      context.read<CategoryBloc>().add(LoadCategories());
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFiltersOrSort =>
      _filters.hasActiveFilters || _searchQuery.isNotEmpty;

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _matchesStatus(TaskModel task, TaskStatusFilter status) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    return switch (status) {
      TaskStatusFilter.all => true,
      TaskStatusFilter.pending => !task.isRecurring && !task.isCompleted,
      TaskStatusFilter.overdue => () {
        if (task.isRecurring || task.isCompleted) return false;
        final d = DHelperFunctions.parseDate(task.date);
        return d != null && d.isBefore(startOfToday);
      }(),
      TaskStatusFilter.completed => !task.isRecurring && task.isCompleted,
      TaskStatusFilter.habits => task.isRecurring,
    };
  }

  bool _matchesPeriod(TaskModel task, TaskPeriodFilter period) {
    if (period == TaskPeriodFilter.all) return true;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (task.isRecurring) {
      return switch (period) {
        TaskPeriodFilter.today => task.matchesDate(today),
        TaskPeriodFilter.upcoming => true,
        TaskPeriodFilter.thisWeek => () {
          final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
          for (int i = 0; i < 7; i++) {
            if (task.matchesDate(startOfWeek.add(Duration(days: i)))) {
              return true;
            }
          }
          return false;
        }(),
        TaskPeriodFilter.all => true,
      };
    }

    final taskDate = DHelperFunctions.parseDate(task.date);
    if (taskDate == null) return true;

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
          if (_filters.priority != null &&
              task.priority != _filters.priority!.value) {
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
      final dateA = DHelperFunctions.parseDate(a.date);
      final dateB = DHelperFunctions.parseDate(b.date);
      if (dateA != null && dateB != null) {
        final byDate = dateA.compareTo(dateB);
        if (byDate != 0) return byDate;
      }
      final ta = DHelperFunctions.parseTimeToMinutes(a.startTime);
      final tb = DHelperFunctions.parseTimeToMinutes(b.startTime);
      final cmpTime = ta.compareTo(tb);
      if (cmpTime != 0) return cmpTime;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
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
      case SortOption.priorityHighToLow:
        filtered.sort((a, b) {
          final cmp = b.priority.compareTo(a.priority);
          return cmp != 0 ? cmp : compareByDate(a, b);
        });
        break;
      case SortOption.priorityLowToHigh:
        filtered.sort((a, b) {
          final cmp = a.priority.compareTo(b.priority);
          return cmp != 0 ? cmp : compareByDate(a, b);
        });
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
                _filters = const TaskFilters(status: TaskStatusFilter.all);
              });
            },
          ),
    );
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

  void _toggleSearch() {
    HapticFeedback.lightImpact();
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        _searchQuery = '';
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Tasks',
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            tooltip: _isSearchVisible ? 'Hide search' : 'Search tasks',
            icon: Icon(
              _isSearchVisible ? Icons.search_rounded : Icons.search_outlined,
              color: _isSearchVisible ? DColors.primary : null,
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
        buildWhen: (previous, current) => previous != current,
        builder: (context, taskState) {
          if (taskState is TaskLoading) {
            return DShimmer(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.defaultSpace,
                  DSizes.sm,
                  DSizes.defaultSpace,
                  DSizes.xl,
                ),
                itemCount: 6,
                itemBuilder: (context, index) => const DTaskTileSkeleton(),
              ),
            );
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

          int pendingCount = 0;
          int doneCount = 0;
          int habitsCount = 0;

          for (final task in allTasks) {
            if (task.isRecurring) {
              habitsCount++;
            } else if (task.isCompleted) {
              doneCount++;
            } else {
              pendingCount++;
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Collapsible Search Field
              AnimatedCrossFade(
                firstChild: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DSizes.defaultSpace,
                    DSizes.xs,
                    DSizes.defaultSpace,
                    DSizes.xs,
                  ),
                  child: DTextFormField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    title: 'Search',
                    hintText: 'Search title or note...',
                    prefixIcon: Icons.search_rounded,
                    suffixWidget:
                        _searchQuery.isEmpty
                            ? null
                            : IconButton(
                              tooltip: 'Clear',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            ),
                    onChanged:
                        (value) => setState(() => _searchQuery = value.trim()),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
                crossFadeState:
                    _isSearchVisible
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                duration: const Duration(milliseconds: 200),
              ),

              // Status Filter Chips (Order: All, Pending, Completed, Habits)
              _buildQuickFilterChips(
                totalCount: allTasks.length,
                pendingCount: pendingCount,
                doneCount: doneCount,
                habitsCount: habitsCount,
              ),

              const SizedBox(height: DSizes.xs),

              // Task List
              if (_filters.status == TaskStatusFilter.overdue &&
                  filteredTasks.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DSizes.defaultSpace,
                    0,
                    DSizes.defaultSpace,
                    DSizes.xs,
                  ),
                  child: Builder(
                    builder: (context) {
                      final now = DateTime.now();
                      final today = DateTime(now.year, now.month, now.day);
                      final tomorrow = today.add(const Duration(days: 1));
                      final nextWeek = today.add(const Duration(days: 7));
                      return Wrap(
                        spacing: DSizes.xs,
                        runSpacing: DSizes.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DOptionChip(
                            label:
                                _isSelectionMode
                                    ? 'Cancel (${_selectedIds.length})'
                                    : 'Select All',
                            selected: _isSelectionMode,
                            onTap: () {
                              setState(() {
                                if (_isSelectionMode) {
                                  _isSelectionMode = false;
                                  _selectedIds.clear();
                                } else {
                                  _isSelectionMode = true;
                                  _selectedIds.addAll(
                                    filteredTasks
                                        .map((t) => t.id)
                                        .whereType<int>(),
                                  );
                                }
                              });
                            },
                          ),
                          if (_isSelectionMode && _selectedIds.isNotEmpty) ...[
                            DOptionChip(
                              label: 'Today',
                              icon: Icons.today_rounded,
                              selected: false,
                              onTap: () => _rescheduleSelected(today),
                            ),
                            DOptionChip(
                              label: 'Tomorrow',
                              icon: Icons.wb_sunny_outlined,
                              selected: false,
                              onTap: () => _rescheduleSelected(tomorrow),
                            ),
                            DOptionChip(
                              label: 'Next Week',
                              icon: Icons.date_range_rounded,
                              selected: false,
                              onTap: () => _rescheduleSelected(nextWeek),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ],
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
                            DSizes.xs,
                            DSizes.defaultSpace,
                            40,
                          ),
                          itemCount: filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            final id = task.id;
                            return DTaskTile(
                              task: task,
                              category: _categoryFor(task),
                              showDate: true,
                              isSelectionMode: _isSelectionMode,
                              isSelected:
                                  id != null && _selectedIds.contains(id),
                              onSelectToggle:
                                  id == null
                                      ? null
                                      : () => _toggleSelection(id),
                              onLongPress:
                                  _filters.status == TaskStatusFilter.overdue &&
                                          id != null
                                      ? () {
                                        setState(() {
                                          _isSelectionMode = true;
                                          _selectedIds.add(id);
                                        });
                                      }
                                      : null,
                              onToggle:
                                  id == null
                                      ? null
                                      : () => context.read<TaskBloc>().add(
                                        ToggleTaskCompletion(
                                          id,
                                          task.isCompleted,
                                        ),
                                      ),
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

  Widget _buildQuickFilterChips({
    required int totalCount,
    required int pendingCount,
    required int doneCount,
    required int habitsCount,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: DSizes.defaultSpace,
        vertical: DSizes.xs,
      ),
      child: Row(
        children: [
          DOptionChip(
            label: 'All ($totalCount)',
            compact: true,
            selected:
                _filters.status == TaskStatusFilter.all &&
                _filters.period == TaskPeriodFilter.all,
            onTap: () => _selectQuickStatus(TaskStatusFilter.all),
          ),
          const SizedBox(width: DSizes.xs + 2),
          DOptionChip(
            label: 'Pending ($pendingCount)',
            compact: true,
            selected: _filters.status == TaskStatusFilter.pending,
            accentColor: DColors.warmAmber,
            onTap: () => _selectQuickStatus(TaskStatusFilter.pending),
          ),
          const SizedBox(width: DSizes.xs + 2),
          DOptionChip(
            label: 'Completed ($doneCount)',
            compact: true,
            selected: _filters.status == TaskStatusFilter.completed,
            accentColor: DColors.forestSage,
            onTap: () => _selectQuickStatus(TaskStatusFilter.completed),
          ),
          if (habitsCount > 0) ...[
            const SizedBox(width: DSizes.xs + 2),
            DOptionChip(
              label: 'Habits ($habitsCount)',
              compact: true,
              selected: _filters.status == TaskStatusFilter.habits,
              accentColor: DColors.primary,
              onTap: () => _selectQuickStatus(TaskStatusFilter.habits),
            ),
          ],
        ],
      ),
    );
  }
}
