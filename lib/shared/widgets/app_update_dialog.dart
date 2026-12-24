import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/app_update_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:url_launcher/url_launcher.dart';

/// Editorial update prompt shown when a newer GitHub release is available.
class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({super.key, required this.info});

  final AppUpdateInfo info;

  static Future<void> show(BuildContext context, AppUpdateInfo info) {
    return showAppSheet<void>(
      context: context,
      builder: (_) => AppUpdateDialog(info: info),
    );
  }

  Future<void> _openUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (context.mounted) {
      if (launched) {
        Navigator.of(context).pop();
      } else {
        DHelperFunctions.showSnackBar(
          title: 'Could not open link',
          message: 'Please open $rawUrl in your browser.',
          icon: Icons.error_outline_rounded,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    }
  }

  static String? _extractChangelogUrl(String notes) {
    final match = RegExp(r'https://\S+').firstMatch(notes);
    return match?.group(0);
  }

  static String _formatReleaseNotes(String notes) {
    final lines = notes.split('\n');
    final cleaned = <String>[];
    for (final line in lines) {
      var trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.toLowerCase().contains('full changelog')) continue;
      trimmed = trimmed
          .replaceAll(RegExp(r'^#+\s*'), '')
          .replaceAll('**', '')
          .replaceAll('__', '');
      if (trimmed.isNotEmpty) cleaned.add(trimmed);
    }
    return cleaned.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context).textTheme;
    final secondaryInk = isDark
        ? DColors.darkInkSecondary
        : DColors.lightInkSecondary;
    final cleanedNotes = _formatReleaseNotes(info.releaseNotes);
    final changelogUrl = _extractChangelogUrl(info.releaseNotes);
    final sizeLabel = info.formattedSize;
    final downloadLabel = sizeLabel == null
        ? 'Download Update'
        : 'Download Update ($sizeLabel)';

    return DSheetBody(
      title: 'Update Available',
      subtitle: 'v${info.currentVersion} → v${info.latestVersion}',
      icon: Icons.system_update_rounded,
      accentColor: DColors.primary,
      scrollable: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (cleanedNotes.isNotEmpty)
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
                  cleanedNotes,
                  style: theme.bodySmall?.copyWith(
                    color: secondaryInk,
                    height: 1.45,
                  ),
                ),
              ),
            )
          else
            Text(
              'A newer version of Planora is ready to download from GitHub.',
              style: theme.bodySmall?.copyWith(color: secondaryInk),
            ),
          if (changelogUrl != null) ...[
            const SizedBox(height: DSizes.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _openUrl(context, changelogUrl),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('View full changelog on GitHub'),
                style: TextButton.styleFrom(
                  foregroundColor: DColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DSizes.xs,
                    vertical: 4,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: DSizes.md),
          DButton(
            btnTitle: downloadLabel,
            icon: Icons.download_rounded,
            width: double.infinity,
            btnColor: DColors.primary,
            textColor: DColors.black,
            iconColor: DColors.black,
            onTap: () => _openUrl(context, info.downloadUrl),
          ),
          const SizedBox(height: DSizes.sm),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Maybe later'),
            ),
          ),
        ],
      ),
    );
  }
}
