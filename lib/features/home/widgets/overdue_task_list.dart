import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/main/main_page.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/option_chip.dart';
import 'package:planora/shared/widgets/section_heading.dart';
import 'package:planora/shared/widgets/task_tile.dart';

/// Contextual list of overdue tasks for the Home screen.
/// Supports multi-select mode to bulk-reschedule overdue tasks.
/// Renders nothing (SizedBox.shrink) when there are no overdue tasks.
class DOverdueTaskList extends StatefulWidget {
  const DOverdueTaskList({super.key});

  @override
  State<DOverdueTaskList> createState() => _DOverdueTaskListState();
}

class _DOverdueTaskListState extends State<DOverdueTaskList> {
  bool _isSelectionMode = false;
  final Set<int> _selectedIds = {};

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
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, taskState) {
        List<TaskModel> allTasks = [];
        if (taskState is TaskDataLoaded) {
          allTasks = taskState.tasks;
        } else if (taskState is TaskSuccess) {
          allTasks = taskState.tasks;
        }

        final now = DateTime.now();
        final startOfToday = DateTime(now.year, now.month, now.day);

        // Find overdue one-off tasks (recurring habits do not accumulate overdue state)
        final overdueTasks =
            allTasks.where((task) {
              if (task.isCompleted || task.isRecurring) return false;
              final date = DHelperFunctions.parseDate(task.date);
              return date != null && date.isBefore(startOfToday);
            }).toList();

        // If no overdue tasks, return zero-height shrink widget
        if (overdueTasks.isEmpty) {
          return const SizedBox.shrink();
        }

        // Sort overdue tasks oldest first (most urgently overdue at the top)
        overdueTasks.sort((a, b) {
          final da = DHelperFunctions.parseDate(a.date) ?? DateTime(2000);
          final db = DHelperFunctions.parseDate(b.date) ?? DateTime(2000);
          final cmp = da.compareTo(db);
          if (cmp != 0) return cmp;
          return DHelperFunctions.parseTimeToMinutes(
            a.startTime,
          ).compareTo(DHelperFunctions.parseTimeToMinutes(b.startTime));
        });

        return BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, catState) {
            List<CategoryModel> categories = [];
            if (catState is CategoryLoaded) {
              categories = catState.categories;
            } else if (catState is CategorySuccess) {
              categories = catState.categories;
            }

            CategoryModel? getCategory(String? categoryId) {
              if (categoryId == null) return null;
              final match = categories.where((c) => c.id == categoryId);
              return match.isEmpty ? null : match.first;
            }

            final tomorrow = startOfToday.add(const Duration(days: 1));
            final nextWeek = startOfToday.add(const Duration(days: 7));

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DSectionHeading(
                  title:
                      _isSelectionMode
                          ? '${_selectedIds.length} selected'
                          : 'Overdue (${overdueTasks.length})',
                  textColor: DColors.terracotta,
                  buttontitle: _isSelectionMode ? 'Cancel' : 'Select',
                  showActionbutton: true,
                  onPressed: () {
                    setState(() {
                      if (_isSelectionMode) {
                        _isSelectionMode = false;
                        _selectedIds.clear();
                      } else {
                        _isSelectionMode = true;
                        _selectedIds.addAll(
                          overdueTasks
                              .take(5)
                              .map((t) => t.id)
                              .whereType<int>(),
                        );
                      }
                    });
                  },
                ),
                if (_isSelectionMode) ...[
                  const SizedBox(height: DSizes.xs),
                  Wrap(
                    spacing: DSizes.xs,
                    runSpacing: DSizes.xs,
                    children: [
                      DOptionChip(
                        label: 'Today',
                        icon: Icons.today_rounded,
                        selected: false,
                        onTap: () => _rescheduleSelected(startOfToday),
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
                      DOptionChip(
                        label: 'View All',
                        selected: false,
                        onTap: () => MainPage.switchTab(context, 1),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: DSizes.xs),
                ...overdueTasks.take(5).map((task) {
                  final cat = getCategory(task.categoryId);
                  final id = task.id;
                  return DTaskTile(
                    task: task,
                    category: cat,
                    showDate: true,
                    isSelectionMode: _isSelectionMode,
                    isSelected: id != null && _selectedIds.contains(id),
                    onSelectToggle:
                        id == null ? null : () => _toggleSelection(id),
                    onLongPress:
                        id == null
                            ? null
                            : () {
                              setState(() {
                                _isSelectionMode = true;
                                _selectedIds.add(id);
                              });
                            },
                    onToggle:
                        id == null
                            ? null
                            : () => context.read<TaskBloc>().add(
                              ToggleTaskCompletion(id, task.isCompleted),
                            ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}
