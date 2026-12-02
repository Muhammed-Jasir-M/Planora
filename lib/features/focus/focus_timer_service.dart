import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/data/datasources/local/db_helper.dart';
import 'package:planora/data/models/focus_session_model.dart';
import 'package:planora/data/repositories/focus_repository.dart';

enum FocusTimerPreset {
  focus('Focus 25m', 25, 'focus'),
  shortBreak('Short 5m', 5, 'short_break'),
  longBreak15('Long 15m', 15, 'long_break'),
  longBreak30('Long 30m', 30, 'long_break');

  const FocusTimerPreset(this.label, this.minutes, this.sessionType);
  final String label;
  final int minutes;
  final String sessionType;
}

/// Persistent singleton timer service so focus sessions continue running
/// even when the FocusTimerSheet bottom sheet is closed.
class FocusTimerService extends ChangeNotifier {
  FocusTimerService._();

  static final FocusTimerService instance = FocusTimerService._();

  FocusTimerPreset _preset = FocusTimerPreset.focus;
  int _remainingSeconds = FocusTimerPreset.focus.minutes * 60;
  bool _isRunning = false;
  Timer? _ticker;
  int? _linkedTaskId;
  String? _linkedTaskTitle;
  int _completedSessions = 0;

  FocusTimerPreset get preset => _preset;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int? get linkedTaskId => _linkedTaskId;
  String? get linkedTaskTitle => _linkedTaskTitle;
  int get completedSessions => _completedSessions;

  int get totalSeconds => _preset.minutes * 60;
  double get progress =>
      totalSeconds == 0 ? 0.0 : 1.0 - (_remainingSeconds / totalSeconds);

  bool get hasActiveSession =>
      _isRunning ||
      (_remainingSeconds > 0 && _remainingSeconds < _preset.minutes * 60);

  String get formattedTime {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void setLinkedTask(int? taskId, String? title) {
    _linkedTaskId = taskId;
    _linkedTaskTitle = title;
    notifyListeners();
  }

  void switchPreset(FocusTimerPreset preset) {
    _ticker?.cancel();
    _preset = preset;
    _remainingSeconds = preset.minutes * 60;
    _isRunning = false;
    notifyListeners();
  }

  void toggleStartPause() {
    if (_isRunning) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (_isRunning) return;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = _preset.minutes * 60;
    }
    _isRunning = true;
    notifyListeners();

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        _onTimerFinished();
      } else {
        _remainingSeconds--;
        notifyListeners();
      }
    });
  }

  void pause() {
    _ticker?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _isRunning = false;
    _remainingSeconds = _preset.minutes * 60;
    notifyListeners();
  }

  Future<void> _onTimerFinished() async {
    _isRunning = false;
    _remainingSeconds = 0;
    if (_preset == FocusTimerPreset.focus) {
      _completedSessions++;
    }
    notifyListeners();
    HapticFeedback.heavyImpact();

    try {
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
            _preset == FocusTimerPreset.focus
                ? 'Focus session complete!'
                : 'Break complete!',
        body:
            _preset == FocusTimerPreset.focus
                ? 'Great work! Take a short break or start another session.'
                : 'Ready to jump back into focus?',
      );
    } catch (_) {}
  }
}
