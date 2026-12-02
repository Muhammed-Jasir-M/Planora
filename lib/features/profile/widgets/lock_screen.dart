import 'package:planora/core/constants/app_branding.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/profile/widgets/pin_pad.dart';
import 'package:flutter/material.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.lockService,
    required this.onUnlocked,
    required this.onBiometricAuthStateChanged,
  });

  final LockService lockService;
  final VoidCallback onUnlocked;
  final ValueChanged<bool> onBiometricAuthStateChanged;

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

    // Auto-trigger the biometric prompt when the user enabled it.
    if (canUse && UserService.biometricEnabled) {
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
        reason: 'Authenticate to unlock ${AppBranding.displayName}',
      );
      if (success && mounted) {
        widget.onUnlocked();
      }
    } on LockException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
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
    final matches = await widget.lockService.verifyPin(_enteredPin);
    if (!mounted) return;
    if (matches) {
      widget.onUnlocked();
    } else {
      setState(() {
        _errorMessage = 'Invalid PIN code. Please try again.';
        _enteredPin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final showBiometricButton =
        _canUseBiometrics && UserService.biometricEnabled;
    final subtitle =
        showBiometricButton
            ? 'Use biometrics or enter PIN'
            : 'Enter your PIN to continue';

    return Scaffold(
      backgroundColor: isDark ? DColors.bgDark : DColors.bgLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DSizes.defaultSpace),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                padding: const EdgeInsets.all(DSizes.lg),
                decoration: BoxDecoration(
                  color: DColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  showBiometricButton
                      ? Icons.fingerprint_rounded
                      : Icons.lock_outline_rounded,
                  size: DSizes.iconLg,
                  color: DColors.primary,
                ),
              ),
              const SizedBox(height: DSizes.lg),
              Text(
                AppBranding.displayName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      isDark
                          ? DColors.darkInkSecondary
                          : DColors.lightInkSecondary,
                ),
              ),
              if (showBiometricButton) ...[
                const SizedBox(height: DSizes.md),
                OutlinedButton.icon(
                  onPressed: _authenticateWithBiometrics,
                  icon: const Icon(
                    Icons.fingerprint_rounded,
                    size: DSizes.iconSm,
                  ),
                  label: const Text('Unlock with biometrics'),
                ),
              ],
              const SizedBox(height: DSizes.lg),
              DPinDots(
                length: LockService.pinLength,
                filledCount: _enteredPin.length,
                hasError: _errorMessage.isNotEmpty,
              ),
              if (_errorMessage.isNotEmpty) ...[
                const SizedBox(height: DSizes.sm),
                Text(
                  _errorMessage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(),
              DPinKeypad(
                onDigit: _onDigitPressed,
                onBackspace: _onBackPressed,
                onBiometric:
                    showBiometricButton ? _authenticateWithBiometrics : null,
              ),
              const SizedBox(height: DSizes.lg),
            ],
          ),
        ),
      ),
    );
  }
}
