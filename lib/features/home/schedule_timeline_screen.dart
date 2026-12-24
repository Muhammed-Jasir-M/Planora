import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/home/widgets/daily_routine_card.dart';
import 'package:planora/features/home/widgets/daily_routine_skeleton.dart';
import 'package:planora/features/home/widgets/date_timeline.dart';
import 'package:planora/features/home/widgets/monthly_calendar_grid.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/appbar.dart';

enum _CalendarViewMode { week, month }

/// Dedicated Schedule Timeline screen.
/// Allows browsing past, present, and future dates with a weekly timeline
/// or full monthly calendar grid with category-colored dot indicators.
class ScheduleTimelineScreen extends StatefulWidget {
  const ScheduleTimelineScreen({super.key});

  @override
  State<ScheduleTimelineScreen> createState() => _ScheduleTimelineScreenState();
}

class _ScheduleTimelineScreenState extends State<ScheduleTimelineScreen> {
  DateTime _selectedDate = DateTime.now();
  late DateTime _focusedMonth = DateTime(
    _selectedDate.year,
    _selectedDate.month,
    1,
  );
  _CalendarViewMode _viewMode = _CalendarViewMode.week;
  List<TaskModel>? _dateTasks;
  bool _isLoadingDate = false;

  @override
  void initState() {
    super.initState();
    _loadTasksForDate(_selectedDate);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _loadTasksForDate(DateTime date) async {
    final now = DateTime.now();
    if (_isSameDay(date, now)) {
      if (mounted) {
        setState(() {
          _dateTasks = null; // Uses live TaskBloc state for today
          _isLoadingDate = false;
        });
      }
      return;
    }

    setState(() => _isLoadingDate = true);
    try {
      final dateStr = DateFormat('dd/MM/yyyy').format(date);
      final taskRepo = context.read<TaskBloc>().taskRepo;
      final tasks = await taskRepo.getAllTasks(forDate: dateStr);
      if (mounted) {
        setState(() {
          _dateTasks = tasks;
          _isLoadingDate = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingDate = false);
      }
    }
  }

  void _onDateChanged(DateTime date) {
    if (_isSameDay(_selectedDate, date)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDate = date;
      _focusedMonth = DateTime(date.year, date.month, 1);
    });
    _loadTasksForDate(date);
  }

  void _jumpToToday() {
    final now = DateTime.now();
    if (_isSameDay(_selectedDate, now)) return;
    HapticFeedback.lightImpact();
    setState(() {
      _selectedDate = now;
      _focusedMonth = DateTime(now.year, now.month, 1);
    });
    _loadTasksForDate(now);
  }

  @override
  Widget build(BuildContext context) {
    final isToday = _isSameDay(_selectedDate, DateTime.now());

    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Schedule Timeline',
        showBackArrow: true,
        actions: [
          if (!isToday)
            TextButton.icon(
              onPressed: _jumpToToday,
              icon: const Icon(Icons.today_rounded, size: 16),
              label: const Text('Today', style: TextStyle(fontSize: 12.5)),
              style: TextButton.styleFrom(
                foregroundColor: DColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          // If a task is toggled or updated while viewing a non-today date, reload that date
          if (!isToday && (state is TaskDataLoaded || state is TaskSuccess)) {
            _loadTasksForDate(_selectedDate);
          }
        },
        child: RefreshIndicator(
          onRefresh: () async {
            if (isToday) {
              context.read<TaskBloc>().add(RefreshAllData());
            } else {
              await _loadTasksForDate(_selectedDate);
            }
          },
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
                SegmentedButton<_CalendarViewMode>(
                  segments: const [
                    ButtonSegment(
                      value: _CalendarViewMode.week,
                      label: Text('Week'),
                      icon: Icon(Icons.view_week_rounded, size: 16),
                    ),
                    ButtonSegment(
                      value: _CalendarViewMode.month,
                      label: Text('Month'),
                      icon: Icon(Icons.calendar_month_rounded, size: 16),
                    ),
                  ],
                  selected: {_viewMode},
                  onSelectionChanged: (selection) {
                    HapticFeedback.selectionClick();
                    setState(() => _viewMode = selection.first);
                  },
                ),
                const SizedBox(height: DSizes.md),

                // 1. Weekly Horizontal Timeline or Monthly Calendar Grid
                if (_viewMode == _CalendarViewMode.week)
                  DDateTimeline(
                    key: ValueKey(
                      _selectedDate.toIso8601String().split('T')[0],
                    ),
                    initialDate: _selectedDate,
                    onDateChange: _onDateChanged,
                  )
                else
                  BlocBuilder<TaskBloc, TaskState>(
                    builder: (context, taskState) {
                      List<TaskModel> calendarTasks = [];
                      if (taskState is TaskDataLoaded) {
                        calendarTasks = taskState.tasks;
                      } else if (taskState is TaskSuccess) {
                        calendarTasks = taskState.tasks;
                      }
                      return BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, catState) {
                          List<CategoryModel> categories = [];
                          if (catState is CategoryLoaded) {
                            categories = catState.categories;
                          } else if (catState is CategorySuccess) {
                            categories = catState.categories;
                          }
                          return DMonthlyCalendarGrid(
                            focusedMonth: _focusedMonth,
                            selectedDate: _selectedDate,
                            tasks: calendarTasks,
                            categories: categories,
                            onDateSelected: _onDateChanged,
                            onMonthChanged: (month) =>
                                setState(() => _focusedMonth = month),
                          );
                        },
                      );
                    },
                  ),
                const SizedBox(height: DSizes.md),

                // 2. Selected Day's Unified Schedule Checklist
                BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, taskState) {
                    if (_isLoadingDate) {
                      return const DDailyRoutineSkeleton();
                    }

                    List<TaskModel> allTasks = [];
                    if (isToday) {
                      if (taskState is TaskDataLoaded) {
                        allTasks = taskState.tasks;
                      } else if (taskState is TaskSuccess) {
                        allTasks = taskState.tasks;
                      }
                    } else {
                      allTasks = _dateTasks ?? [];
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
                          key: ValueKey(
                            '${_selectedDate.toIso8601String().split('T')[0]}_${allTasks.length}',
                          ),
                          selectedDate: _selectedDate,
                          tasks: allTasks,
                          categories: categories,
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
