import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/features/focus/focus_timer_service.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:planora/shared/widgets/option_chip.dart';

/// Opens the integrated Pomodoro / Focus Timer bottom sheet backed by
/// [FocusTimerService.instance] so sessions persist if the sheet is closed.
Future<void> showFocusTimerSheet(
  BuildContext context, {
  TaskModel? initialTask,
}) {
  final timerService = FocusTimerService.instance;
  if (initialTask != null && !timerService.hasActiveSession) {
    timerService.setLinkedTask(initialTask.id, initialTask.title);
  }

  final isDark = DHelperFunctions.isDarkMode(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _FocusTimerSheet(),
  );
}

class _FocusTimerSheet extends StatelessWidget {
  const _FocusTimerSheet();

  Future<void> _onPresetTap(
    BuildContext context,
    FocusTimerService service,
    FocusTimerPreset preset,
  ) async {
    if (service.preset == preset) return;
    if (service.hasActiveSession) {
      final confirmed = await DConfirmDialog.show(
        context: context,
        title: 'Switch Timer Mode?',
        message:
            'Your current ${service.preset.label} session (${service.formattedTime} left) will be reset.',
        confirmLabel: 'Switch',
        icon: Icons.swap_horiz_rounded,
      );
      if (confirmed != true) return;
    }
    HapticFeedback.selectionClick();
    service.switchPreset(preset);
  }

  Future<void> _openTaskPicker(
    BuildContext context,
    FocusTimerService service,
    List<TaskModel> pendingTasks,
  ) async {
    final isDark = DHelperFunctions.isDarkMode(context);
    final selected = await showModalBottomSheet<TaskModel?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => _TaskPickerSheet(
            tasks: pendingTasks,
            selectedTaskId: service.linkedTaskId,
          ),
    );
    if (selected != null) {
      service.setLinkedTask(
        selected.id == -1 ? null : selected.id,
        selected.id == -1 ? null : selected.title,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final service = FocusTimerService.instance;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        return BlocBuilder<TaskBloc, TaskState>(
          builder: (context, taskState) {
            List<TaskModel> pendingTasks = [];
            if (taskState is TaskDataLoaded) {
              pendingTasks =
                  taskState.tasks
                      .where((t) => !t.isCompleted && t.id != null)
                      .toList();
            } else if (taskState is TaskSuccess) {
              pendingTasks =
                  taskState.tasks
                      .where((t) => !t.isCompleted && t.id != null)
                      .toList();
            }

            final linkedTask =
                service.linkedTaskId == null
                    ? null
                    : pendingTasks
                        .where((t) => t.id == service.linkedTaskId)
                        .firstOrNull;
            final linkedLabel =
                linkedTask?.title ??
                service.linkedTaskTitle ??
                'No linked task';

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  DSizes.defaultSpace,
                  DSizes.sm,
                  DSizes.defaultSpace,
                  DSizes.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: DSizes.sm),
                        decoration: BoxDecoration(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Focus Timer',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (service.completedSessions > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isDark ? DColors.sageDark : DColors.sageLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${service.completedSessions} done',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: DColors.forestSage,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: DSizes.md),
                    Wrap(
                      spacing: DSizes.xs,
                      runSpacing: DSizes.xs,
                      children:
                          FocusTimerPreset.values.map((p) {
                            return DOptionChip(
                              label: p.label,
                              selected: service.preset == p,
                              onTap: () => _onPresetTap(context, service, p),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: DSizes.lg),
                    SizedBox(
                      width: 170,
                      height: 170,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 170,
                            height: 170,
                            child: CircularProgressIndicator(
                              value: service.progress,
                              strokeWidth: 8,
                              backgroundColor:
                                  isDark
                                      ? DColors.darkSurfaceSubtle
                                      : DColors.lightSurfaceSubtle,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                DColors.primary,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                service.formattedTime,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                service.preset.label,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color:
                                      isDark
                                          ? DColors.darkInkSecondary
                                          : DColors.lightInkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DSizes.lg),
                    if (pendingTasks.isNotEmpty) ...[
                      InkWell(
                        onTap:
                            () =>
                                _openTaskPicker(context, service, pendingTasks),
                        borderRadius: BorderRadius.circular(
                          DSizes.borderRadiusLg,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: DSizes.md,
                            vertical: DSizes.sm + 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isDark
                                    ? DColors.darkSurfaceSubtle
                                    : DColors.lightSurfaceSubtle,
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusLg,
                            ),
                            border: Border.all(
                              color:
                                  isDark
                                      ? DColors.darkBorder
                                      : DColors.lightBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.link_rounded,
                                size: 18,
                                color: DColors.primary,
                              ),
                              const SizedBox(width: DSizes.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Linked task (optional)',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall?.copyWith(
                                        color:
                                            isDark
                                                ? DColors.darkInkSecondary
                                                : DColors.lightInkSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      linkedLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: DSizes.xs),
                              const Icon(Icons.expand_more_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DSizes.md),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              service.reset();
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('Reset'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor:
                                  isDark
                                      ? DColors.darkInkPrimary
                                      : DColors.lightInkPrimary,
                              side: BorderSide(
                                color:
                                    isDark
                                        ? DColors.darkBorder
                                        : DColors.lightBorder,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  DSizes.buttonRadius,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: DSizes.sm),
                        Expanded(
                          flex: 2,
                          child: DButton(
                            btnTitle: service.isRunning ? 'Pause' : 'Start',
                            width: double.infinity,
                            icon:
                                service.isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              service.toggleStartPause();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TaskPickerSheet extends StatelessWidget {
  const _TaskPickerSheet({required this.tasks, required this.selectedTaskId});

  final List<TaskModel> tasks;
  final int? selectedTaskId;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: DSizes.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DSizes.defaultSpace,
                DSizes.md,
                DSizes.defaultSpace,
                DSizes.xs,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Link a Task',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  DSizes.defaultSpace,
                  DSizes.xs,
                  DSizes.defaultSpace,
                  DSizes.md,
                ),
                children: [
                  _TaskPickerOptionCard(
                    label: 'No linked task',
                    icon: Icons.link_off_rounded,
                    isSelected: selectedTaskId == null,
                    isDark: isDark,
                    onTap:
                        () => Navigator.of(
                          context,
                        ).pop(TaskModel(id: -1, title: '', note: '', color: 0)),
                  ),
                  ...tasks.map(
                    (t) => _TaskPickerOptionCard(
                      label: t.title,
                      accentColor: Color(t.color),
                      isSelected: selectedTaskId == t.id,
                      isDark: isDark,
                      onTap: () => Navigator.of(context).pop(t),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskPickerOptionCard extends StatelessWidget {
  const _TaskPickerOptionCard({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
    this.icon,
    this.accentColor,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: DSizes.xs),
      decoration: BoxDecoration(
        color:
            isSelected
                ? DColors.primary.withValues(alpha: isDark ? 0.14 : 0.08)
                : (isDark
                    ? DColors.darkSurfaceSubtle
                    : DColors.lightSurfaceSubtle),
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
        border: Border.all(
          color:
              isSelected
                  ? DColors.primary
                  : (isDark ? DColors.darkBorder : DColors.lightBorder),
          width: isSelected ? 1.3 : 1.0,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DSizes.md,
            vertical: DSizes.sm + 4,
          ),
          child: Row(
            children: [
              if (icon != null)
                Icon(
                  icon,
                  size: 18,
                  color:
                      isSelected
                          ? DColors.primary
                          : (isDark
                              ? DColors.darkInkSecondary
                              : DColors.lightInkSecondary),
                )
              else
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: accentColor ?? DColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: DSizes.sm + 2),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: DColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
