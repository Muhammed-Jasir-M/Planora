import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:planora/core/constants/app_branding.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/core/services/notification_service.dart';
import 'package:planora/core/services/secret_vault_service.dart';
import 'package:planora/core/services/user_services.dart';
import 'package:planora/core/theme/bloc/theme_bloc.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/features/category/bloc/category_bloc.dart';
import 'package:planora/features/checklists/bloc/checklists_bloc.dart';
import 'package:planora/features/notes/bloc/notes_bloc.dart';
import 'package:planora/features/profile/widgets/pin_pad.dart';
import 'package:planora/features/task/bloc/task_bloc.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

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

  Future<void> _showForgotPinSheet() async {
    await showAppSheet<void>(
      context: context,
      builder: (sheetContext) {
        return DSheetBody(
          title: 'Forgot PIN?',
          subtitle:
              '${AppBranding.displayName} stores all data offline on your device with no cloud PIN recovery.',
          icon: Icons.help_outline_rounded,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(DSizes.cardRadius),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _confirmResetAndRemovePin();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(DSizes.md),
                    decoration: BoxDecoration(
                      color: DColors.terracotta.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(DSizes.cardRadius),
                      border: Border.all(
                        color: DColors.terracotta.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: DColors.terracotta.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusMd,
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_forever_outlined,
                            color: DColors.terracotta,
                            size: DSizes.iconSm,
                          ),
                        ),
                        const SizedBox(width: DSizes.sm + DSizes.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reset all data & remove PIN',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: DColors.terracotta,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Erase all tasks, categories, notes, and quick lists, and clear the PIN',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmResetAndRemovePin() async {
    final confirm = await DConfirmDialog.show(
      context: context,
      title: 'Reset All Data?',
      message: 'This will permanently erase all tasks, categories, notes, quick lists, local settings, and your PIN.',
      confirmLabel: 'Reset',
      isDestructive: true,
      icon: Icons.warning_amber_rounded,
    );
    if (confirm != true || !mounted) return;

    context.read<TaskBloc>().add(const ClearTasks(completedOnly: false));
    context.read<CategoryBloc>().add(ClearAllCategories());
    context.read<NotesBloc>().add(const ClearNotes());
    context.read<ChecklistsBloc>().add(const ClearChecklists());
    context.read<ThemeBloc>().add(const ThemeChangedEvent(ThemeMode.system));

    await widget.lockService.clearPin();
    await SecretVaultService().clearVault();
    await GetStorage().erase();
    await NotificationService().cancelAllNotifications(
      keepBackupReminder: false,
    );

    if (mounted) {
      widget.onUnlocked();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final showBiometricButton =
        _canUseBiometrics && UserService.biometricEnabled;
    final subtitle = showBiometricButton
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
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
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
                onBiometric: showBiometricButton
                    ? _authenticateWithBiometrics
                    : null,
              ),
              const SizedBox(height: DSizes.md),
              TextButton.icon(
                onPressed: _showForgotPinSheet,
                icon: const Icon(
                  Icons.help_outline_rounded,
                  size: DSizes.iconSm,
                  color: DColors.primary,
                ),
                label: Text(
                  'Forgot PIN?',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: DColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: DSizes.sm),
            ],
          ),
        ),
      ),
    );
  }
}
