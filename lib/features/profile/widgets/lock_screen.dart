import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.lockService,
    required this.onUnlocked,
    required this.onBiometricAuthStateChanged,
    this.isSettingPin = false,
  });

  final LockService lockService;
  final VoidCallback onUnlocked;
  final ValueChanged<bool> onBiometricAuthStateChanged;
  final bool isSettingPin;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _enteredPin = '';
  String _errorMessage = '';
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final canUse = await widget.lockService.canUseBiometrics();
    if (!mounted) return;
    setState(() => _canUseBiometrics = canUse);

    // Auto-trigger biometric prompt if not setting up and enabled
    if (canUse && UserService.biometricEnabled && !widget.isSettingPin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _authenticateWithBiometrics();
        }
      });
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    widget.onBiometricAuthStateChanged(true);
    try {
      final success = await widget.lockService.authenticateWithBiometrics(
        reason: 'Authenticate to unlock Planora',
      );
      if (success) {
        widget.onUnlocked();
      }
    } on LockException catch (e) {
      setState(() => _errorMessage = e.message);
    } finally {
      widget.onBiometricAuthStateChanged(false);
    }
  }

  void _onDigitPressed(String digit) {
    if (_enteredPin.length >= LockService.pinLength) return;

    setState(() {
      _enteredPin += digit;
      _errorMessage = '';
    });

    if (_enteredPin.length == LockService.pinLength) {
      _verifyPin();
    }
  }

  void _onBackPressed() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      _errorMessage = '';
    });
  }

  Future<void> _verifyPin() async {
    if (widget.isSettingPin) {
      // In setup mode, we return the PIN to the caller via onUnlocked/callback or save it
      try {
        await widget.lockService.setPin(_enteredPin);
        widget.onUnlocked();
      } on LockException catch (e) {
        setState(() {
          _errorMessage = e.message;
          _enteredPin = '';
        });
      }
    } else {
      final matches = await widget.lockService.verifyPin(_enteredPin);
      if (matches) {
        widget.onUnlocked();
      } else {
        setState(() {
          _errorMessage = 'Invalid PIN code. Please try again.';
          _enteredPin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Icon(
              widget.isSettingPin ? Icons.lock_outline : Icons.lock,
              size: 64,
              color: DColors.primary,
            ),
            const SizedBox(height: DSizes.md),
            Text(
              widget.isSettingPin ? 'Set Lock PIN' : 'Enter PIN to Unlock',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: DSizes.sm),
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: DSizes.lg),

            // PIN Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(LockService.pinLength, (index) {
                final active = index < _enteredPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: DSizes.sm),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        active
                            ? DColors.primary
                            : (isDark ? Colors.white24 : Colors.black12),
                  ),
                );
              }),
            ),
            const Spacer(),

            // Keypad
            Container(
              padding: const EdgeInsets.symmetric(horizontal: DSizes.lg),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('1'),
                      _buildKeypadButton('2'),
                      _buildKeypadButton('3'),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('4'),
                      _buildKeypadButton('5'),
                      _buildKeypadButton('6'),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('7'),
                      _buildKeypadButton('8'),
                      _buildKeypadButton('9'),
                    ],
                  ),
                  const SizedBox(height: DSizes.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Bottom Left action button (Biometrics or cancel)
                      SizedBox(
                        width: 70,
                        height: 70,
                        child:
                            (_canUseBiometrics &&
                                    UserService.biometricEnabled &&
                                    !widget.isSettingPin)
                                ? IconButton(
                                  icon: const Icon(Icons.fingerprint, size: 36),
                                  color: DColors.primary,
                                  onPressed: _authenticateWithBiometrics,
                                )
                                : (widget.isSettingPin
                                    ? IconButton(
                                      icon: const Icon(Icons.close),
                                      onPressed: () => Navigator.pop(context),
                                    )
                                    : null),
                      ),
                      _buildKeypadButton('0'),
                      // Bottom Right action button (Backspace)
                      SizedBox(
                        width: 70,
                        height: 70,
                        child: IconButton(
                          icon: const Icon(
                            CupertinoIcons.delete_left,
                            size: 28,
                          ),
                          onPressed: _onBackPressed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypadButton(String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
      ),
      child: MaterialButton(
        shape: const CircleBorder(),
        onPressed: () => _onDigitPressed(value),
        child: Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
