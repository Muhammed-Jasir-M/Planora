import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/button.dart';

/// Result for the 3-way unsaved changes dialog.
enum UnsavedChangesAction { save, discard, cancel }

/// Editorial confirmation and alert dialog.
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
      builder: (context) => DConfirmDialog(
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

  /// Shows a 3-way dialog for editors with unsaved changes.
  static Future<UnsavedChangesAction> showUnsavedChanges({
    required BuildContext context,
    String title = 'Save changes?',
    String message = 'You have unsaved edits. Save them before leaving?',
  }) async {
    final result = await showDialog<UnsavedChangesAction>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final isDark = DHelperFunctions.isDarkMode(ctx);
        final messageColor = Theme.of(ctx).textTheme.bodySmall?.color
            ?.withValues(alpha: 0.75);
        return Dialog(
          backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
            side: isDark
                ? BorderSide.none
                : BorderSide(
                    color: DColors.lightBorder.withValues(alpha: 0.35),
                  ),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: DSizes.lg),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DSizes.lg,
              DSizes.lg,
              DSizes.lg,
              DSizes.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: DColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.save_outlined,
                    size: DSizes.iconMd,
                    color: DColors.primary,
                  ),
                ),
                const SizedBox(height: DSizes.md),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: DSizes.sm),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodyMedium
                      ?.copyWith(color: messageColor, height: 1.4),
                ),
                const SizedBox(height: DSizes.lg),
                DButton(
                  btnTitle: 'Save & Exit',
                  icon: Icons.check_rounded,
                  width: double.infinity,
                  height: 46,
                  onTap: () => Navigator.of(ctx).pop(UnsavedChangesAction.save),
                ),
                const SizedBox(height: DSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DColors.terracotta,
                          side: BorderSide(
                            color: DColors.terracotta.withValues(alpha: 0.45),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              DSizes.buttonRadius,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () =>
                            Navigator.of(ctx).pop(UnsavedChangesAction.discard),
                        child: const Text('Discard'),
                      ),
                    ),
                    const SizedBox(width: DSizes.sm),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark
                              ? DColors.white
                              : DColors.lightInkPrimary,
                          side: BorderSide(
                            color: isDark
                                ? DColors.darkBorder
                                : DColors.lightBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              DSizes.buttonRadius,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () =>
                            Navigator.of(ctx).pop(UnsavedChangesAction.cancel),
                        child: const Text('Cancel'),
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
    return result ?? UnsavedChangesAction.cancel;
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
    final messageColor = Theme.of(context).textTheme.bodySmall?.color
        ?.withValues(alpha: 0.75);

    return Dialog(
      backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
        side: isDark
            ? BorderSide.none
            : BorderSide(color: DColors.lightBorder.withValues(alpha: 0.35)),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: DSizes.lg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DSizes.lg,
          DSizes.lg,
          DSizes.lg,
          DSizes.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // one-off: 48dp circular icon badge, shared by every dialog.
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(dialogIcon, size: DSizes.iconMd, color: accent),
            ),
            const SizedBox(height: DSizes.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: DSizes.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: messageColor,
                // one-off: 1.4 line height keeps two-line messages legible.
                height: 1.4,
              ),
            ),
            const SizedBox(height: DSizes.lg),
            Row(
              children: [
                if (showCancel) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? DColors.white
                            : DColors.lightInkPrimary,
                        side: BorderSide(
                          color: isDark
                              ? DColors.darkBorder
                              : DColors.lightBorder,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            DSizes.buttonRadius,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: DSizes.iconSm,
                      ),
                      label: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: DSizes.sm),
                ],
                Expanded(
                  child: DButton(
                    btnTitle: confirmLabel,
                    icon: isDestructive
                        ? Icons.delete_outline_rounded
                        : Icons.check_rounded,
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
