import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/app_branding.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/services/app_update_service.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/app_update_dialog.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';

/// Settings card showing Planora's current version and GitHub update status.
class AppUpdatesSection extends StatefulWidget {
  const AppUpdatesSection({super.key});

  @override
  State<AppUpdatesSection> createState() => _AppUpdatesSectionState();
}

class _AppUpdatesSectionState extends State<AppUpdatesSection> {
  final AppUpdateService _updateService = AppUpdateService();

  AppUpdateInfo? _info;
  bool _isChecking = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _info = _updateService.cachedInfo;
    if (_info == null) {
      _checkForUpdates(showFeedback: false);
    }
  }

  Future<void> _checkForUpdates({bool showFeedback = true}) async {
    if (_isChecking) return;
    setState(() {
      _isChecking = true;
      _errorMessage = null;
    });

    try {
      final result = await _updateService.checkForUpdate(
        forceRefresh: showFeedback,
      );
      if (!mounted) return;
      setState(() {
        _info = result;
        _isChecking = false;
      });
      if (showFeedback && result.hasUpdate) {
        await AppUpdateDialog.show(context, result);
      } else if (showFeedback) {
        DHelperFunctions.showSnackBar(
          title: 'Up to date',
          message: 'Planora v${result.currentVersion} is the latest version.',
          icon: Icons.check_circle_outline_rounded,
          context: context,
          bgColor: DColors.forestSage,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isChecking = false;
        _errorMessage = 'Could not reach GitHub';
      });
      if (showFeedback) {
        DHelperFunctions.showSnackBar(
          title: 'Update check failed',
          message: 'Please check your internet connection and try again.',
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

    final hasUpdate = _info?.hasUpdate ?? false;
    final badgeLabel = _isChecking
        ? 'CHECKING'
        : _info == null
        ? 'CHECK'
        : hasUpdate
        ? 'UPDATE'
        : 'LATEST';
    final badgeColor = _isChecking
        ? DColors.primary
        : _info == null
        ? secondaryInk
        : hasUpdate
        ? DColors.primary
        : DColors.forestSage;

    final subtitleText = _isChecking
        ? 'Checking GitHub releases...'
        : _errorMessage != null
        ? 'Tap to retry (v${AppBranding.version})'
        : _info == null
        ? 'Tap to check for updates (v${AppBranding.version})'
        : hasUpdate
        ? 'v${_info!.latestVersion} available (current v${_info!.currentVersion})'
        : 'App is up to date (v${_info!.currentVersion})';

    final subtitleColor = hasUpdate ? DColors.primary : secondaryInk;

    return DSettingsSectionCard(
      title: 'App Updates',
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
          onTap: _isChecking
              ? null
              : () => _checkForUpdates(showFeedback: true),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: DColors.primary.withValues(
                      alpha: isDark ? 0.16 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                  ),
                  child: _isChecking
                      ? const Padding(
                          padding: EdgeInsets.all(10),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: DColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.sync_rounded,
                          color: DColors.primary,
                          size: 20,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Check for Updates',
                        style: theme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        style: theme.bodySmall?.copyWith(color: subtitleColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(
                      DSizes.borderRadiusSm + 2,
                    ),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.4),
                      width: DSizes.hairlineBorder,
                    ),
                  ),
                  child: Text(
                    badgeLabel,
                    style: theme.labelSmall?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
