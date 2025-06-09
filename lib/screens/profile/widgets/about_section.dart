// about_section.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.9),
              Colors.blueAccent.withOpacity(0.1),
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
                  Text(
                    "About",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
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
                    value: "Nihal Mohammed V",
                  ),
                  _divider(),
                  _aboutTile(
                    context,
                    icon: Icons.support_agent_rounded,
                    title: "Support",
                    value: "support@dedoapp.com",
                    isLink: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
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
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              isLink
                  ? GestureDetector(
                    onTap: () async {
                      final uri = Uri.parse("mailto:$value");
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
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
