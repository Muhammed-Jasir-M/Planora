import 'package:planora/core/constants/category_icons.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/enum.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/text_form_field.dart';
import 'package:planora/shared/widgets/category_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Date-range filter for the Tasks screen.
enum TaskPeriodFilter {
  today('Today'),
  upcoming('Upcoming'),
  thisWeek('This Week'),
  all('All Tasks');

  const TaskPeriodFilter(this.label);
  final String label;
}

/// Status filter for the Tasks screen.
enum TaskStatusFilter {
  all('All'),
  pending('Pending'),
  overdue('Overdue'),
  completed('Completed'),
  habits('Habits');

  const TaskStatusFilter(this.label);
  final String label;
}

/// Immutable filter/sort configuration for the Tasks screen.
class TaskFilters {
  const TaskFilters({
    this.period = TaskPeriodFilter.all,
    this.status = TaskStatusFilter.pending,
    this.categoryId,
    this.priority,
    this.sortOrder = SortOption.oldest,
  });

  final TaskPeriodFilter period;
  final TaskStatusFilter status;
  final String? categoryId;
  final TaskPriority? priority;
  final SortOption sortOrder;

  bool get hasActiveFilters =>
      period != TaskPeriodFilter.all ||
      status != TaskStatusFilter.pending ||
      categoryId != null ||
      priority != null ||
      sortOrder != SortOption.oldest;

  TaskFilters copyWith({
    TaskPeriodFilter? period,
    TaskStatusFilter? status,
    String? categoryId,
    bool clearCategory = false,
    TaskPriority? priority,
    bool clearPriority = false,
    SortOption? sortOrder,
  }) {
    return TaskFilters(
      period: period ?? this.period,
      status: status ?? this.status,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      priority: clearPriority ? null : (priority ?? this.priority),
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// Editorial filter and sort bottom sheet for tasks.
class TaskFilterSortSheet extends StatefulWidget {
  const TaskFilterSortSheet({
    super.key,
    required this.filters,
    required this.categories,
    required this.hasActiveSearch,
    required this.onChanged,
    required this.onReset,
  });

  final TaskFilters filters;
  final List<CategoryModel> categories;
  final bool hasActiveSearch;
  final ValueChanged<TaskFilters> onChanged;
  final VoidCallback onReset;

  @override
  State<TaskFilterSortSheet> createState() => _TaskFilterSortSheetState();
}

class _TaskFilterSortSheetState extends State<TaskFilterSortSheet> {
  late TaskFilters _filters = widget.filters;

  void _update(TaskFilters next) {
    setState(() => _filters = next);
    widget.onChanged(next);
  }

  CategoryModel? get _selectedCategory {
    if (_filters.categoryId == null) return null;
    for (final category in widget.categories) {
      if (category.id == _filters.categoryId) return category;
    }
    return null;
  }

  Future<void> _openCategoryPicker() async {
    final result = await showCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedCategory: _selectedCategory,
      allowAllOption: true,
    );

    if (!mounted || result == null) return;
    if (result == CategoryPickerAction.all) {
      _update(_filters.copyWith(clearCategory: true));
    } else if (result is CategoryModel) {
      _update(_filters.copyWith(categoryId: result.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _selectedCategory;
    final iconIndex =
        selectedCategory == null
            ? 0
            : selectedCategory.iconIndex.clamp(0, categoryIcons.length - 1);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.sm,
            DSizes.defaultSpace,
            DSizes.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter & sort',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_filters.hasActiveFilters || widget.hasActiveSearch)
                    TextButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _filters = const TaskFilters());
                        widget.onReset();
                      },
                      child: const Text('Reset all'),
                    ),
                ],
              ),
              const SizedBox(height: DSizes.md),
              const _SectionLabel('Period'),
              const SizedBox(height: DSizes.sm),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children:
                    TaskPeriodFilter.values.map((period) {
                      return DOptionChip(
                        label: period.label,
                        selected: _filters.period == period,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _update(
                            _filters.copyWith(
                              period: period,
                              status: TaskStatusFilter.all,
                            ),
                          );
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: DSizes.md),
              const _SectionLabel('Status'),
              const SizedBox(height: DSizes.sm),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children:
                    TaskStatusFilter.values.map((status) {
                      return DOptionChip(
                        label: status.label,
                        selected: _filters.status == status,
                        accentColor: _statusColor(status),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _update(_filters.copyWith(status: status));
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: DSizes.md),
              const _SectionLabel('Priority'),
              const SizedBox(height: DSizes.sm),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children: [
                  DOptionChip(
                    label: 'All',
                    selected: _filters.priority == null,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _update(_filters.copyWith(clearPriority: true));
                    },
                  ),
                  ...TaskPriority.values.reversed.map((priority) {
                    return DOptionChip(
                      label: priority.label,
                      selected: _filters.priority == priority,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _update(_filters.copyWith(priority: priority));
                      },
                    );
                  }),
                ],
              ),
              const SizedBox(height: DSizes.md),
              DTextFormField(
                title: 'Category',
                hintText: 'All categories',
                prefixIcon:
                    selectedCategory == null
                        ? Icons.category_outlined
                        : categoryIcons[iconIndex],
                readOnly: true,
                onTap: _openCategoryPicker,
                suffixWidget:
                    selectedCategory == null
                        ? const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.chevron_right_rounded, size: 20),
                        )
                        : IconButton(
                          tooltip: 'Clear category',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed:
                              () => _update(
                                _filters.copyWith(clearCategory: true),
                              ),
                        ),
              ),
              const SizedBox(height: DSizes.sm),
              const _SectionLabel('Sort by'),
              const SizedBox(height: DSizes.sm),
              Wrap(
                spacing: DSizes.sm,
                runSpacing: DSizes.sm,
                children: [
                  DOptionChip(
                    label: 'Earliest first',
                    selected: _filters.sortOrder == SortOption.oldest,
                    onTap:
                        () => _update(
                          _filters.copyWith(sortOrder: SortOption.oldest),
                        ),
                  ),
                  DOptionChip(
                    label: 'Latest first',
                    selected: _filters.sortOrder == SortOption.newest,
                    onTap:
                        () => _update(
                          _filters.copyWith(sortOrder: SortOption.newest),
                        ),
                  ),
                  DOptionChip(
                    label: 'Title A-Z',
                    selected: _filters.sortOrder == SortOption.titleAsc,
                    onTap:
                        () => _update(
                          _filters.copyWith(sortOrder: SortOption.titleAsc),
                        ),
                  ),
                  DOptionChip(
                    label: 'Title Z-A',
                    selected: _filters.sortOrder == SortOption.titleDesc,
                    onTap:
                        () => _update(
                          _filters.copyWith(sortOrder: SortOption.titleDesc),
                        ),
                  ),
                  DOptionChip(
                    label: 'Priority: High → Low',
                    selected:
                        _filters.sortOrder == SortOption.priorityHighToLow,
                    onTap:
                        () => _update(
                          _filters.copyWith(
                            sortOrder: SortOption.priorityHighToLow,
                          ),
                        ),
                  ),
                  DOptionChip(
                    label: 'Priority: Low → High',
                    selected:
                        _filters.sortOrder == SortOption.priorityLowToHigh,
                    onTap:
                        () => _update(
                          _filters.copyWith(
                            sortOrder: SortOption.priorityLowToHigh,
                          ),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(TaskStatusFilter status) {
    return switch (status) {
      TaskStatusFilter.all => DColors.primary,
      TaskStatusFilter.pending => DColors.warmAmber,
      TaskStatusFilter.overdue => DColors.terracotta,
      TaskStatusFilter.completed => DColors.forestSage,
      TaskStatusFilter.habits => DColors.primary,
    };
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        fontSize: DSizes.formLabelSize,
      ),
    );
  }
}

enum CategoryPickerAction { all, manage }
