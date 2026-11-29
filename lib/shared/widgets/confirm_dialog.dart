import 'package:flutter/material.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/button.dart';

/// Editorial confirmation and alert bottom dialog.
class DConfirmDialog extends StatelessWidget {
  const DConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.cancelLabel = 'Cancel',
    required this.confirmLabel,
    this.isDestructive = false,
    this.icon,
    this.showCancel = true,
  });

  final String title;
  final String message;
  final String cancelLabel;
  final String confirmLabel;
  final bool isDestructive;
  final IconData? icon;
  final bool showCancel;

  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String cancelLabel = 'Cancel',
    required String confirmLabel,
    bool isDestructive = false,
    IconData? icon,
    bool showCancel = true,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => DConfirmDialog(
            title: title,
            message: message,
            cancelLabel: cancelLabel,
            confirmLabel: confirmLabel,
            isDestructive: isDestructive,
            icon: icon,
            showCancel: showCancel,
          ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final accent = isDestructive ? DColors.terracotta : DColors.primary;
    final dialogIcon =
        icon ??
        (isDestructive
            ? Icons.delete_outline_rounded
            : Icons.info_outline_rounded);

    return Dialog(
      backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
        side: BorderSide(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 0.8,
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: DSizes.lg),
      child: Padding(
        padding: const EdgeInsets.all(DSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(dialogIcon, size: 24, color: accent),
            ),
            const SizedBox(height: DSizes.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: DSizes.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: DSizes.lg),
            Row(
              children: [
                if (showCancel) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            isDark ? DColors.white : DColors.lightInkPrimary,
                        side: BorderSide(
                          color:
                              isDark ? DColors.darkBorder : DColors.lightBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            DSizes.buttonRadius,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                ],
                Expanded(
                  child: DButton(
                    btnTitle: confirmLabel,
                    width: double.infinity,
                    height: 48,
                    btnColor: accent,
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
