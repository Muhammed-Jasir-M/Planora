import 'package:flutter/foundation.dart';
import 'package:planora/core/constants/app_branding.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/settings_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// About section with app branding, privacy note and feedback action.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const String _feedbackEmail = 'jasirmm307@gmail.com';

  Future<void> _sendFeedback(BuildContext context) async {
    final subject = Uri.encodeComponent(
      'Planora App Feedback (v${AppBranding.version})',
    );
    final body = Uri.encodeComponent('Here is my feedback for Planora:\n\n');
    final emailLaunchUri = Uri.parse(
      'mailto:$_feedbackEmail?subject=$subject&body=$body',
    );

    try {
      final success = await launchUrl(
        emailLaunchUri,
        mode: LaunchMode.externalApplication,
      );
      if (!success && context.mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Could not send email',
          message: 'Please email your feedback directly to $_feedbackEmail',
          icon: Icons.error_outline,
          context: context,
          bgColor: DColors.terracotta,
        );
      }
    } catch (_) {
      await Clipboard.setData(const ClipboardData(text: _feedbackEmail));
      if (context.mounted) {
        DHelperFunctions.showSnackBar(
          title: 'Email copied',
          message:
              'No email client found. $_feedbackEmail copied to clipboard.',
          icon: Icons.copy_rounded,
          context: context,
          bgColor: DColors.primary,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return DSettingsSectionCard(
      title: 'About',
      children: [
        Container(
          padding: const EdgeInsets.all(DSizes.md),
          decoration: BoxDecoration(
            color: DColors.primary.withValues(alpha: isDark ? 0.12 : 0.08),
            borderRadius: BorderRadius.circular(DSizes.cardRadius),
            border: Border.all(
              color: DColors.primary.withValues(alpha: isDark ? 0.25 : 0.18),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: DColors.primary,
                  borderRadius: BorderRadius.circular(DSizes.borderRadiusMd),
                ),
                child: const Icon(
                  Icons.task_alt_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          AppBranding.displayName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark
                                    ? DColors.darkInkPrimary
                                    : DColors.lightInkPrimary,
                          ),
                        ),
                        const SizedBox(width: DSizes.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(
                              DSizes.borderRadiusSm,
                            ),
                          ),
                          child: Text(
                            'v${AppBranding.version}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: DColors.primary,
                            ),
                          ),
                        ),
                        if (kDebugMode) ...[
                          const SizedBox(width: DSizes.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: DColors.terracotta.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(
                                DSizes.borderRadiusSm,
                              ),
                            ),
                            child: const Text(
                              'DEBUG',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: DColors.terracotta,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Tasks, habits & focus — offline & private.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color:
                            isDark
                                ? DColors.darkInkSecondary
                                : DColors.lightInkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DSizes.sm),
        const DSettingsDivider(),
        DSettingsTile(
          icon: Icons.offline_bolt_outlined,
          title: 'Offline & private',
          subtitle:
              'All data stays strictly on your device. Zero trackers, no cloud sync.',
          iconColor:
              isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
          showChevron: false,
        ),
        const DSettingsDivider(),
        DSettingsTile(
          icon: Icons.feedback_outlined,
          title: 'Send feedback',
          subtitle:
              'Report bugs or share feature ideas directly with the developer',
          iconColor:
              isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
          onTap: () => _sendFeedback(context),
        ),
      ],
    );
  }
}
