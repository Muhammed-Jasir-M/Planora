import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/lock_service.dart';
import 'package:planora/features/profile/widgets/pin_pad.dart';

/// What the PIN sheet is being used for.
enum DPinEntryMode { setup, verify }

/// Finora-style PIN sheet used for creating a PIN (with confirmation) and for
/// verifying the current PIN before a sensitive security change.
///
/// The PIN itself is still handled entirely by [LockService]; this widget only
/// collects digits and reports success through its callback or future result.
class DPinEntrySheet extends StatefulWidget {
  const DPinEntrySheet({
    super.key,
    required this.mode,
    this.onCompleted,
    this.verifyPin,
    this.verifyTitle = 'Enter current PIN',
    this.verifySubtitle = 'Verify your identity before continuing',
  }) : assert(
         mode != DPinEntryMode.setup || onCompleted != null,
         'Setup mode requires onCompleted',
       ),
       assert(
         mode != DPinEntryMode.verify || verifyPin != null,
         'Verify mode requires verifyPin',
       );

  final DPinEntryMode mode;
  final Future<void> Function(String pin)? onCompleted;
  final Future<bool> Function(String pin)? verifyPin;
  final String verifyTitle;
  final String verifySubtitle;

  static Future<bool?> show(
    BuildContext context, {
    required DPinEntryMode mode,
    Future<void> Function(String pin)? onCompleted,
    Future<bool> Function(String pin)? verifyPin,
    String verifyTitle = 'Enter current PIN',
    String verifySubtitle = 'Verify your identity before continuing',
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DSizes.borderRadiusLg),
        ),
      ),
      builder:
          (ctx) => DPinEntrySheet(
            mode: mode,
            onCompleted: onCompleted,
            verifyPin: verifyPin,
            verifyTitle: verifyTitle,
            verifySubtitle: verifySubtitle,
          ),
    );
  }

  @override
  State<DPinEntrySheet> createState() => _DPinEntrySheetState();
}

class _DPinEntrySheetState extends State<DPinEntrySheet> {
  String _entry = '';
  String? _setupPin;
  bool _confirming = false;
  bool _isBusy = false;
  String? _errorMessage;

  bool get _isSetup => widget.mode == DPinEntryMode.setup;

  String get _title {
    if (!_isSetup) return widget.verifyTitle;
    return _confirming ? 'Confirm PIN' : 'Create PIN';
  }

  String get _subtitle {
    if (!_isSetup) return widget.verifySubtitle;
    return _confirming
        ? 'Re-enter your PIN to confirm'
        : 'Choose a ${LockService.pinLength}-digit PIN';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? DColors.darkBorder : DColors.lightBorder;
    final secondaryColor =
        isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? DColors.cardDark : DColors.cardLight,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(DSizes.borderRadiusLg),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(
            DSizes.defaultSpace,
            DSizes.md,
            DSizes.defaultSpace,
            DSizes.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: DSizes.xl,
                height: DSizes.dividerHeight,
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusSm),
                ),
              ),
              const SizedBox(height: DSizes.lg),
              Text(
                _title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: DSizes.xs),
              Text(
                _subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: secondaryColor),
              ),
              const SizedBox(height: DSizes.lg),
              DPinDots(
                length: LockService.pinLength,
                filledCount: _entry.length,
                hasError: _errorMessage != null,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: DSizes.sm),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: DSizes.lg),
              if (_isBusy)
                const Padding(
                  padding: EdgeInsets.all(DSizes.lg),
                  child: CircularProgressIndicator(),
                )
              else
                DPinKeypad(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                  onCancel: () => Navigator.pop(context, false),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _onDigit(String digit) {
    if (_isBusy || _entry.length >= LockService.pinLength) return;
    setState(() {
      _errorMessage = null;
      _entry += digit;
    });
    if (_entry.length == LockService.pinLength) {
      _submit();
    }
  }

  void _onBackspace() {
    if (_isBusy || _entry.isEmpty) return;
    setState(() {
      _errorMessage = null;
      _entry = _entry.substring(0, _entry.length - 1);
    });
  }

  Future<void> _submit() async {
    setState(() => _isBusy = true);

    try {
      if (_isSetup) {
        if (!_confirming) {
          setState(() {
            _setupPin = _entry;
            _entry = '';
            _confirming = true;
            _isBusy = false;
          });
          return;
        }

        if (_entry != _setupPin) {
          _showError('PINs do not match. Try again.');
          setState(() {
            _confirming = false;
            _setupPin = null;
          });
          return;
        }

        await widget.onCompleted!(_entry);
        if (mounted) Navigator.pop(context, true);
        return;
      }

      final valid = await widget.verifyPin!(_entry);
      if (!mounted) return;
      if (!valid) {
        _showError('Incorrect PIN. Try again.');
        return;
      }
      Navigator.pop(context, true);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showError(String message) {
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    setState(() {
      _errorMessage = message;
      _entry = '';
      _isBusy = false;
    });
  }
}
