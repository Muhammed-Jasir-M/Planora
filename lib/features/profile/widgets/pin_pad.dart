import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';

/// Feature-local PIN progress dots, styled for the lock screen.
class DPinDots extends StatelessWidget {
  const DPinDots({
    super.key,
    required this.length,
    required this.filledCount,
    this.hasError = false,
  });

  final int length;
  final int filledCount;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        hasError ? Theme.of(context).colorScheme.error : DColors.primary;
    final emptyBorder = isDark ? DColors.darkBorder : DColors.lightBorder;
    final dotSize = DSizes.sm * 2 + (filledCount > 0 ? DSizes.xs : 0.0);

    return Semantics(
      label: 'PIN progress: $filledCount of $length digits entered',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(length, (index) {
          final filled = index < filledCount;
          return AnimatedContainer(
            duration: const Duration(
              milliseconds: 180,
            ), // one-off: PIN feedback
            width: filled ? dotSize : DSizes.sm * 2,
            height: filled ? dotSize : DSizes.sm * 2,
            margin: const EdgeInsets.symmetric(horizontal: DSizes.sm),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? accent : Colors.transparent,
              border: Border.all(
                color: filled ? accent : emptyBorder,
                width:
                    filled ? DSizes.hairlineBorder : DSizes.hairlineBorder * 2,
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Feature-local numeric keypad used for PIN entry.
class DPinKeypad extends StatelessWidget {
  const DPinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onBiometric,
    this.onCancel,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onBiometric;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final keySize = DSizes.buttonHeight + DSizes.md;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: DSizes.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final digit in row)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: DSizes.xs),
                    child: _PinKey(label: digit, onTap: () => onDigit(digit)),
                  ),
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DSizes.xs),
              child:
                  onBiometric != null
                      ? _PinKey(
                        icon: Icons.fingerprint_rounded,
                        semanticLabel: 'Unlock with biometrics',
                        onTap: onBiometric,
                      )
                      : onCancel != null
                      ? _PinKey(
                        icon: Icons.close_rounded,
                        semanticLabel: 'Cancel PIN entry',
                        onTap: onCancel,
                      )
                      : SizedBox(width: keySize, height: keySize),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DSizes.xs),
              child: _PinKey(label: '0', onTap: () => onDigit('0')),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DSizes.xs),
              child: _PinKey(
                icon: Icons.backspace_outlined,
                semanticLabel: 'Delete last digit',
                onTap: onBackspace,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    this.label,
    this.icon,
    this.semanticLabel,
    required this.onTap,
  });

  final String? label;
  final IconData? icon;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keySize = DSizes.buttonHeight + DSizes.md;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap?.call();
          },
          borderRadius: BorderRadius.circular(keySize / 2),
          child: Container(
            width: keySize,
            height: keySize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? DColors.cardDark : DColors.cardLight,
              border: Border.all(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                width: DSizes.hairlineBorder,
              ),
            ),
            child:
                icon != null
                    ? Icon(icon, size: DSizes.iconMd, color: DColors.primary)
                    : Text(
                      label ?? '',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
          ),
        ),
      ),
    );
  }
}
