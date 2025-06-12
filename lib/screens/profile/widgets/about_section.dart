import 'dart:ui';
import 'package:dedo/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A stateless widget that displays the "About" section of the app.
/// Includes details like app name, version, description, developer info, and support email.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Adds rounded corners and a subtle gradient background with shadow
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.9),
            DColors.primary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 2,
            offset: Offset(0, 6), // Soft shadow from below
          ),
        ],
      ),
      child: ClipRRect(
        // Ensures child content is clipped to rounded corners
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          // Adds a blur effect behind the container to create a glassmorphic style
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section title styled with bold and larger font
                Text(
                  "About",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),

                // Reusable tile components displaying app info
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
                  value: "Softwar Solutions",
                ),
                _divider(),

                _aboutTile(
                  context,
                  icon: Icons.support_agent_rounded,
                  title: "Support & Feedback",
                  value: "sdedodedo80@gmail.com",
                  isLink: true, // Indicates this value should be clickable
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Returns a styled divider widget used between tiles
  static Widget _divider() =>
      const Divider(height: 20, thickness: 0.6, color: Colors.grey);

  /// Builds an individual row for an about detail entry
  ///
  /// Parameters:
  /// - [icon]: Icon to represent the tile type
  /// - [title]: Label for the row
  /// - [value]: Content value
  /// - [isLink]: If true, makes the value a tappable email link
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
              // Bold label title
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),

              // Conditionally render clickable, underlined email or plain text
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
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
