import 'dart:ui';
import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.9),
                DColors.primary.withOpacity(0.1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                spreadRadius: 2,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("About", style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: DSizes.sm),

                    _aboutTile(
                      context,
                      icon: Icons.apps_rounded,
                      title: "App Name",
                      value: "Dedo",
                    ),
                    _divider(),

                    _aboutTile(
                      context,
                      icon: Icons.system_update_alt_rounded,
                      title: "Version",
                      value: "1.0.0",
                    ),
                    _divider(),

                    _aboutTile(
                      context,
                      icon: Icons.description_rounded,
                      title: "Description",
                      value:
                          "Dedo is a sleek task management app built to organize tasks, track progress, and boost productivity.",
                    ),
                    _divider(),

                    _aboutTile(
                      context,
                      icon: Icons.person_rounded,
                      title: "Developed by",
                      value: "VNJ Softworks",
                    ),
                    _divider(),

                    _aboutTile(
                      context,
                      icon: Icons.support_agent_rounded,
                      title: "Support & Feedback",
                      value: "sdedodedo80@gmail.com",
                      isLink: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Shimmer.fromColors(
              baseColor: Colors.transparent,
              highlightColor: Colors.white.withOpacity(0.3),
              period: const Duration(seconds: 3),
              direction: ShimmerDirection.ltr,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _divider() =>
      const Divider(height: 20, thickness: 0.6, color: Colors.grey);

  static Widget _aboutTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    bool isLink = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: Colors.blueAccent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              isLink
                  ? Tooltip(
                      message: "Tap to copy email",
                      child: GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: value));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Email copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Text(
                          value,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                              ),
                        ),
                      ),
                    )
                  : Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
