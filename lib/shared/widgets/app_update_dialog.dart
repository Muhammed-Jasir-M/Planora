import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/app_update_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:url_launcher/url_launcher.dart';

/// Editorial update prompt shown when a newer GitHub release is available.
class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({super.key, required this.info});

  final AppUpdateInfo info;

  static Future<void> show(BuildContext context, AppUpdateInfo info) {
    return showDialog<void>(
      context: context,
      builder: (_) => AppUpdateDialog(info: info),
    );
  }

  Future<void> _openDownload(BuildContext context) async {
    final uri = Uri.tryParse(info.downloadUrl);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (context.mounted) {
      if (launched) {
        Navigator.of(context).pop();
      } else {
        DHelperFunctions.showSnackBar(
          title: 'Could not open link',
          message: 'Please open ${info.downloadUrl} in your browser.',
          icon: Icons.error_outline_rounded,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;

    return Dialog(
      backgroundColor: isDark ? DColors.cardDark : DColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusXl),
        side: BorderSide(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: DColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  ),
                  child: const Icon(
                    Icons.system_update_rounded,
                    color: DColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: DSizes.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Available',
                        style: theme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'v${info.currentVersion} → v${info.latestVersion}',
                        style: theme.bodySmall?.copyWith(
                          color: DColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: DSizes.md),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 160),
                padding: const EdgeInsets.all(DSizes.sm + 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? DColors.darkSurfaceSubtle
                      : DColors.lightSurfaceSubtle,
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  border: Border.all(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: DSizes.hairlineBorder,
                  ),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    info.releaseNotes,
                    style: theme.bodySmall?.copyWith(
                      color: secondaryInk,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ] else ...[
              const SizedBox(height: DSizes.sm + 2),
              Text(
                'A newer version of Planora is ready to download from GitHub.',
                style: theme.bodySmall?.copyWith(color: secondaryInk),
              ),
            ],
            const SizedBox(height: DSizes.lg),
            Row(
              children: [
                Expanded(
                  child: DButton(
                    btnTitle: 'Later',
                    icon: Icons.schedule_rounded,
                    width: double.infinity,
                    btnColor: isDark
                        ? DColors.darkSurfaceSubtle
                        : DColors.lightSurfaceSubtle,
                    textColor: isDark
                        ? DColors.darkInkPrimary
                        : DColors.lightInkPrimary,
                    showBorder: true,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: DSizes.sm),
                Expanded(
                  child: DButton(
                    btnTitle: 'Download',
                    icon: Icons.download_rounded,
                    width: double.infinity,
                    btnColor: DColors.primary,
                    textColor: DColors.black,
                    iconColor: DColors.black,
                    onTap: () => _openDownload(context),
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
