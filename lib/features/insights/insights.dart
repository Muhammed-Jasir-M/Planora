import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/category_model.dart';
import 'package:planora/data/models/focus_session_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/focus_repository.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/insights/widgets/category_breakdown_card.dart';
import 'package:planora/features/insights/widgets/insights_kpi_grid.dart';
import 'package:planora/features/insights/widgets/insights_skeleton.dart';
import 'package:planora/features/insights/widgets/productivity_peak_badge.dart';
import 'package:planora/features/insights/widgets/productivity_trend_card.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/appbar.dart';
import 'package:planora/shared/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum InsightsTimeFrame { week, month, all }

/// Redesigned Insights screen following the Hybrid Modern Editorial design.
/// Features a time-frame segmented filter, 4 KPI cards, activity trend chart,
/// visual category breakdown progress bars, and peak productivity insights.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, this.showBackArrow = false});

  final bool showBackArrow;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  InsightsTimeFrame _selectedTimeFrame = InsightsTimeFrame.week;
  List<FocusSessionModel> _focusSessions = const [];

  @override
  void initState() {
    super.initState();
    _loadInsightsData();
  }

  void _loadInsightsData() {
    final taskBloc = context.read<TaskBloc>();
    if (taskBloc.state is TaskInitial) {
      taskBloc.add(RefreshAllData());
    }
    if (context.read<CategoryBloc>().state is CategoryLoading) {
      context.read<CategoryBloc>().add(LoadCategories());
    }
    _loadFocusSessions();
  }

  Future<void> _loadFocusSessions() async {
    try {
      final sessions = await FocusRepository(DBHelper.instance)
          .getFocusSessions();
      if (mounted) {
        setState(() => _focusSessions = sessions);
      }
    } catch (_) {}
  }

  List<FocusSessionModel> _filterFocusByTimeFrame() {
    if (_selectedTimeFrame == InsightsTimeFrame.all) return _focusSessions;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final since = _selectedTimeFrame == InsightsTimeFrame.week
        ? today.subtract(Duration(days: today.weekday - 1))
        : DateTime(today.year, today.month, 1);
    return _focusSessions.where((s) {
      final dt = DateTime.tryParse(s.completedAt);
      return dt != null && !dt.isBefore(since);
    }).toList();
  }

  List<TaskModel> _filterTasksByTimeFrame(List<TaskModel> tasks) {
    if (_selectedTimeFrame == InsightsTimeFrame.all) return tasks;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_selectedTimeFrame == InsightsTimeFrame.week) {
      final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
      final endOfWeek = startOfWeek.add(
        const Duration(days: 6, hours: 23, minutes: 59),
      );
      return tasks.where((t) {
        final d = DHelperFunctions.parseDate(t.date);
        if (d == null) return false;
        return !d.isBefore(startOfWeek) && !d.isAfter(endOfWeek);
      }).toList();
    } else {
      // Month
      final startOfMonth = DateTime(today.year, today.month, 1);
      final endOfMonth = DateTime(today.year, today.month + 1, 0, 23, 59);
      return tasks.where((t) {
        final d = DHelperFunctions.parseDate(t.date);
        if (d == null) return false;
        return !d.isBefore(startOfMonth) && !d.isAfter(endOfMonth);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: tabScreenAppBar(
        context,
        title: 'Insights',
        showBackArrow: widget.showBackArrow,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              HapticFeedback.lightImpact();
              _loadInsightsData();
            },
            tooltip: 'Refresh insights',
          ),
        ],
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, taskState) {
          if (taskState is TaskLoading) {
            return const DInsightsSkeleton();
          }

          if (taskState is TaskError) {
            return DEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load insights',
              subtitle: taskState.message,
              actionLabel: 'Try again',
              onAction: _loadInsightsData,
            );
          }

          List<TaskModel> allTasks = [];
          List<double> weeklyStats = List.filled(7, 0);
          int streakDays = 0;

          if (taskState is TaskDataLoaded) {
            allTasks = taskState.tasks;
            weeklyStats = taskState.weeklyStats;
            streakDays = taskState.streakDays;
          } else if (taskState is TaskSuccess) {
            allTasks = taskState.tasks;
          }

          final filteredTasks = _filterTasksByTimeFrame(allTasks);
          final completedCount = filteredTasks
              .where((t) => t.isCompleted)
              .length;
          final totalCount = filteredTasks.length;

          // Compute on-time completions
          int onTimeCount = 0;
          for (final t in filteredTasks) {
            if (!t.isCompleted) continue;
            if (t.completedAt == null || t.completedAt!.isEmpty) {
              onTimeCount++;
              continue;
            }
            try {
              final compDate = DateTime.parse(t.completedAt!);
              final taskDate = DHelperFunctions.parseDate(t.date);
              if (taskDate != null) {
                final endOfTaskDay = DateTime(
                  taskDate.year,
                  taskDate.month,
                  taskDate.day,
                  23,
                  59,
                  59,
                );
                if (!compDate.isAfter(endOfTaskDay)) {
                  onTimeCount++;
                }
              } else {
                onTimeCount++;
              }
            } catch (_) {
              onTimeCount++;
            }
          }

          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, catState) {
              List<CategoryModel> categories = [];
              if (catState is CategoryLoaded) {
                categories = catState.categories;
              } else if (catState is CategorySuccess) {
                categories = catState.categories;
              }

              return RefreshIndicator(
                color: DColors.primary,
                onRefresh: () async {
                  context.read<TaskBloc>().add(RefreshAllData());
                  context.read<CategoryBloc>().add(LoadCategories());
                  await _loadFocusSessions();
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    DSizes.defaultSpace,
                    DSizes.xs,
                    DSizes.defaultSpace,
                    DSizes.xl + 8,
                  ),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    // Time-Frame Segmented Filter
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<InsightsTimeFrame>(
                        segments: const [
                          ButtonSegment<InsightsTimeFrame>(
                            value: InsightsTimeFrame.week,
                            label: Text('This Week'),
                          ),
                          ButtonSegment<InsightsTimeFrame>(
                            value: InsightsTimeFrame.month,
                            label: Text('This Month'),
                          ),
                          ButtonSegment<InsightsTimeFrame>(
                            value: InsightsTimeFrame.all,
                            label: Text('All Time'),
                          ),
                        ],
                        selected: {_selectedTimeFrame},
                        onSelectionChanged: (selection) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedTimeFrame = selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: DSizes.md),

                    // Top 4 KPI Cards
                    DInsightsKpiGrid(
                      completedCount: completedCount,
                      totalCount: totalCount,
                      streakDays: streakDays,
                      onTimeCount: onTimeCount,
                    ),
                    const SizedBox(height: DSizes.md),

                    // Focus Time Summary Card
                    Builder(
                      builder: (context) {
                        final focusList = _filterFocusByTimeFrame();
                        final totalMinutes = focusList.fold<int>(
                          0,
                          (sum, s) => sum + s.durationMinutes,
                        );
                        final hours = totalMinutes ~/ 60;
                        final mins = totalMinutes % 60;
                        final formatted = hours > 0
                            ? '${hours}h ${mins}m'
                            : '${mins}m';
                        final isDark = DHelperFunctions.isDarkMode(context);

                        return Container(
                          padding: const EdgeInsets.all(DSizes.md),
                          decoration: BoxDecoration(
                            color: isDark
                                ? DColors.cardDark
                                : DColors.cardLight,
                            borderRadius: BorderRadius.circular(
                              DSizes.cardRadius,
                            ),
                            border: Border.all(
                              color: isDark
                                  ? DColors.darkBorder
                                  : DColors.lightBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: DColors.primary.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.timer_outlined,
                                  color: DColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: DSizes.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Focus Time',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: isDark
                                                ? DColors.darkInkSecondary
                                                : DColors.lightInkSecondary,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$formatted • ${focusList.length} ${focusList.length == 1 ? 'session' : 'sessions'}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: DSizes.md),

                    // Weekly Activity Trend Chart
                    DProductivityTrendCard(weeklyStats: weeklyStats),
                    const SizedBox(height: DSizes.md),

                    // Category Breakdown
                    DCategoryBreakdownCard(
                      categories: categories,
                      tasks: filteredTasks,
                    ),
                    const SizedBox(height: DSizes.md),

                    // Productivity Peak Badge
                    DProductivityPeakBadge(
                      weeklyStats: weeklyStats,
                      completedCount: completedCount,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
