import 'package:dedo/core/constants/app_branding.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// A redesigned reusable widget that displays app information matching the application design system.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: 1.0,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(DSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section title
          Text(
            "About",
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: DColors.primary,
                ),
          ),
          const SizedBox(height: DSizes.md),

          // Information tiles
          _aboutTile(
            context,
            icon: Icons.apps_rounded,
            title: "App Name",
            value: AppBranding.displayName,
          ),
          _divider(isDark),

          _aboutTile(
            context,
            icon: Icons.system_update_alt_rounded,
            title: "Version",
            value: "1.0.0",
          ),
          _divider(isDark),

          _aboutTile(
            context,
            icon: Icons.description_outlined,
            title: "Description",
            value:
                "Dedo is a sleek task management app built to organize tasks, track progress, and boost productivity.",
          ),
          _divider(isDark),

          _aboutTile(
            context,
            icon: Icons.person_outline_rounded,
            title: "Developed by",
            value: "VNJ Softworks",
          ),
          _divider(isDark),

          _aboutTile(
            context,
            icon: Icons.alternate_email_rounded,
            title: "Support & Feedback",
            value: "Contact Support",
            isLink: true, // Launches email on tap
          ),
        ],
      ),
    );
  }

  // Reusable divider between items
  static Widget _divider(bool isDark) => Divider(
    height: 24,
    thickness: 0.5,
    color: isDark ? Colors.white12 : Colors.black12,
  );

  // Widget that displays a single row with an icon, title and value
  static Widget _aboutTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    bool isLink = false, // If true, value is tap-to-email
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: DColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              isLink
                  ? GestureDetector(
                      onTap: () async {
                        final Uri emailLaunchUri = Uri(
                          scheme: 'mailto',
                          path: 'sdedodedo80@gmail.com',
                          queryParameters: {
                            'subject': 'Dedo Support & Feedback'
                          },
                        );
                        if (await canLaunchUrl(emailLaunchUri)) {
                          await launchUrl(emailLaunchUri);
                        } else {
                          await Clipboard.setData(const ClipboardData(text: 'sdedodedo80@gmail.com'));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Support email copied to clipboard'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        value,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.blueAccent,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    )
                  : Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isDark ? Colors.white54 : DColors.textSecondary,
                      ),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
