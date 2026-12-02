import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/features/profile/widgets/lock_screen.dart';
import 'package:material_ui/material_ui.dart';

class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child, this.lockService});

  final Widget child;
  final LockService? lockService;

  @override
  State<LockGate> createState() => LockGateState();
}

class LockGateState extends State<LockGate> with WidgetsBindingObserver {
  late final LockService _lockService = widget.lockService ?? LockService();

  bool _isLocked = false;
  bool _initialized = false;
  bool _wentToBackground = false;
  bool _biometricAuthInProgress = false;
  DateTime? _unlockedAt;
  DateTime? _pausedAt;

  LockService get lockService => _lockService;

  void setBiometricAuthInProgress(bool inProgress) {
    _biometricAuthInProgress = inProgress;
  }

  void unlock() {
    setState(() {
      _isLocked = false;
      _initialized = true;
      _wentToBackground = false;
      _biometricAuthInProgress = false;
      _unlockedAt = DateTime.now();
      _pausedAt = null;
    });
  }

  void lock() {
    if (!UserService.lockEnabled) return;
    setState(() => _isLocked = true);
  }

  bool get _lockEnabled => UserService.lockEnabled;

  bool get _shouldShowLock => _isLocked || (!_initialized && _lockEnabled);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeLockState());
  }

  Future<void> _initializeLockState() async {
    if (!_lockEnabled) {
      if (!mounted) return;
      setState(() {
        _isLocked = false;
        _initialized = true;
      });
      return;
    }

    var hasPin = false;
    try {
      hasPin = await _lockService.hasPin();
    } on LockException {
      hasPin = false;
    }
    if (!mounted) return;

    setState(() {
      _isLocked = hasPin;
      _initialized = true;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only lock when app is paused/hidden (actually in background)
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wentToBackground = true;
      _pausedAt = DateTime.now();
      return;
    }

    if (state != AppLifecycleState.resumed || !_wentToBackground) return;

    _wentToBackground = false;

    // Do not lock if biometrics dialog just dismissed/succeeded
    if (_biometricAuthInProgress) return;

    final unlockedAt = _unlockedAt;
    if (unlockedAt != null &&
        DateTime.now().difference(unlockedAt) < const Duration(seconds: 2)) {
      return;
    }

    // A configured grace period keeps the app unlocked for quick switches.
    // 0 (the default) preserves the original immediate re-lock behavior.
    final delaySeconds = UserService.autoLockDelaySeconds;
    if (delaySeconds > 0) {
      final pausedAt = _pausedAt;
      if (pausedAt == null ||
          DateTime.now().difference(pausedAt) <
              Duration(seconds: delaySeconds)) {
        return;
      }
    }

    if (_lockEnabled) {
      setState(() => _isLocked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showLock = _shouldShowLock;

    return Stack(
      children: [
        // Hide child layout if locked
        Offstage(offstage: showLock, child: widget.child),
        if (showLock)
          Positioned.fill(
            child: LockScreen(
              lockService: _lockService,
              onUnlocked: unlock,
              onBiometricAuthStateChanged: setBiometricAuthInProgress,
            ),
          ),
      ],
    );
  }
}
