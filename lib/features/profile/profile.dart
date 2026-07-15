import 'package:dedo/core/theme/bloc/theme_bloc.dart';
import 'package:dedo/features/profile/widgets/about_section.dart';
import 'package:dedo/features/profile/widgets/profile_header.dart';
import 'package:dedo/features/profile/widgets/settings_section.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/shared/widgets/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Local state for toggles
  late bool _darkModeEnabled;

  @override
  void initState() {
    super.initState();
    final themeMode = context.read<ThemeBloc>().state;
    _darkModeEnabled = themeMode == ThemeMode.dark;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DAppBar(
        title: Text(
          "Profile",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DSizes.sm),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          // Profile header widget (user info, avatar etc.)
          DProfileHeader(),

          const SizedBox(height: DSizes.md),

          // Settings toggles for notifications and dark mode
          DSettingsSection(
            darkModeEnabled: _darkModeEnabled,
            onChanged: (value) {
              setState(() => _darkModeEnabled = value);
              context.read<ThemeBloc>().add(ThemeChangedEvent(value));
            },
          ),

          const SizedBox(height: DSizes.md),

          // About section with app info, version etc.
          AboutSection(),
        ],
      ),
    );
  }
}
