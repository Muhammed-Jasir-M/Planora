import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/focus_session_model.dart';
import 'package:planora/data/models/task_model.dart';
import 'package:planora/data/repositories/focus_repository.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:planora/shared/widgets/option_chip.dart';

/// Opens the integrated Pomodoro / Focus Timer bottom sheet.
Future<void> showFocusTimerSheet(
  BuildContext context, {
  TaskModel? initialTask,
}) {
  final isDark = DHelperFunctions.isDarkMode(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FocusTimerSheet(initialTask: initialTask),
  );
}

enum _TimerPreset {
  focus('Focus 25m', 25, 'focus'),
  shortBreak('Short 5m', 5, 'short_break'),
  longBreak15('Long 15m', 15, 'long_break'),
  longBreak30('Long 30m', 30, 'long_break');

  const _TimerPreset(this.label, this.minutes, this.sessionType);
  final String label;
  final int minutes;
  final String sessionType;
}

class _FocusTimerSheet extends StatefulWidget {
  const _FocusTimerSheet({this.initialTask});

  final TaskModel? initialTask;

  @override
  State<_FocusTimerSheet> createState() => _FocusTimerSheetState();
}

class _FocusTimerSheetState extends State<_FocusTimerSheet> {
  _TimerPreset _preset = _TimerPreset.focus;
  late int _remainingSeconds = _preset.minutes * 60;
  bool _isRunning = false;
  Timer? _ticker;
  int? _linkedTaskId;
  int _completedSessionsInSheet = 0;

  @override
  void initState() {
    super.initState();
    _linkedTaskId = widget.initialTask?.id;
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _selectPreset(_TimerPreset preset) {
    _ticker?.cancel();
    HapticFeedback.selectionClick();
    setState(() {
      _preset = preset;
      _remainingSeconds = preset.minutes * 60;
      _isRunning = false;
    });
  }

  void _toggleStartPause() {
    HapticFeedback.lightImpact();
    if (_isRunning) {
      _ticker?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _onTimerFinished();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    _ticker?.cancel();
    HapticFeedback.selectionClick();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _preset.minutes * 60;
    });
  }

  Future<void> _onTimerFinished() async {
    HapticFeedback.heavyImpact();
    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
      if (_preset == _TimerPreset.focus) {
        _completedSessionsInSheet++;
      }
    });

    await FocusRepository(DBHelper.instance).insertSession(
      FocusSessionModel(
        taskId: _linkedTaskId,
        durationMinutes: _preset.minutes,
        sessionType: _preset.sessionType,
        completedAt: DateTime.now().toIso8601String(),
      ),
    );

    await NotificationService().showImmediateNotification(
      id: 900001,
      title:
          _preset == _TimerPreset.focus
              ? 'Focus session complete!'
              : 'Break complete!',
      body:
          _preset == _TimerPreset.focus
              ? 'Great work! Take a short break or start another session.'
              : 'Ready to jump back into focus?',
    );
  }

  String _formatSeconds(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final totalSeconds = _preset.minutes * 60;
    final progress =
        totalSeconds == 0 ? 0.0 : 1.0 - (_remainingSeconds / totalSeconds);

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

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              DSizes.defaultSpace,
              DSizes.md,
              DSizes.defaultSpace,
              DSizes.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Focus Timer',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_completedSessionsInSheet > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DColors.sageLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '$_completedSessionsInSheet done',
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
                      _TimerPreset.values.map((p) {
                        return DOptionChip(
                          label: p.label,
                          selected: _preset == p,
                          onTap: () => _selectPreset(p),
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
                          value: progress,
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
                            _formatSeconds(_remainingSeconds),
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
                            _preset.label,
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
                  DropdownButtonFormField<int?>(
                    initialValue:
                        pendingTasks.any((t) => t.id == _linkedTaskId)
                            ? _linkedTaskId
                            : null,
                    decoration: const InputDecoration(
                      labelText: 'Linked task (optional)',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('No linked task'),
                      ),
                      ...pendingTasks.map(
                        (t) => DropdownMenuItem<int?>(
                          value: t.id,
                          child: Text(t.title, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (val) => setState(() => _linkedTaskId = val),
                  ),
                  const SizedBox(height: DSizes.md),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      flex: 2,
                      child: DButton(
                        btnTitle: _isRunning ? 'Pause' : 'Start',
                        width: double.infinity,
                        icon:
                            _isRunning
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                        onTap: _toggleStartPause,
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
  }
}
