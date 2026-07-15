import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/shared/widgets/toggle_list_tile.dart';
import 'package:flutter/material.dart';

/// A section widget for settings in the profile screen
/// Includes toggles for enabling/disabling dark mode, App PIN lock, biometrics, and local backup/restore actions.
class DSettingsSection extends StatelessWidget {
  const DSettingsSection({
    super.key,
    required this.darkModeEnabled,
    required this.onDarkModeChanged,
    required this.lockEnabled,
    required this.onLockChanged,
    required this.biometricEnabled,
    required this.onBiometricChanged,
    required this.canUseBiometrics,
    required this.onExportBackup,
    required this.onImportBackup,
  });

  final bool darkModeEnabled;
  final ValueChanged<bool> onDarkModeChanged;
  final bool lockEnabled;
  final ValueChanged<bool> onLockChanged;
  final bool biometricEnabled;
  final ValueChanged<bool> onBiometricChanged;
  final bool canUseBiometrics;
  final VoidCallback onExportBackup;
  final VoidCallback onImportBackup;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title "Settings"
        Text(
          "Settings",
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: DSizes.sm),

        // Toggle for dark mode; updates the ThemeBloc when changed
        DToggleListTile(
          title: "Dark Mode",
          iconEnabled: Icons.wb_sunny,
          iconDisabled: Icons.nightlight_outlined,
          initialValue: darkModeEnabled,
          onChanged: onDarkModeChanged,
        ),
        const SizedBox(height: DSizes.sm),

        // Toggle for App Lock
        DToggleListTile(
          title: "App Lock (PIN Passcode)",
          iconEnabled: Icons.lock,
          iconDisabled: Icons.lock_open,
          initialValue: lockEnabled,
          onChanged: onLockChanged,
        ),

        // Toggle for Biometric Unlock (shown only if App Lock is enabled and supported)
        if (lockEnabled && canUseBiometrics) ...[
          const SizedBox(height: DSizes.sm),
          DToggleListTile(
            title: "Biometric Unlock (Fingerprint / Face ID)",
            iconEnabled: Icons.fingerprint,
            iconDisabled: Icons.fingerprint_outlined,
            initialValue: biometricEnabled,
            onChanged: onBiometricChanged,
          ),
        ],

        const SizedBox(height: DSizes.md),

        // Section title "Data Management"
        Text(
          "Data Management (Offline)",
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: DSizes.sm),

        // Export Backup Card/ListTile
        Card(
          elevation: 1,
          child: ListTile(
            leading: const Icon(Icons.backup_outlined, color: Colors.blue),
            title: const Text("Export Backup ZIP"),
            subtitle: const Text("Compiles and shares a ZIP file containing your database"),
            onTap: onExportBackup,
          ),
        ),
        const SizedBox(height: DSizes.xs),

        // Import Backup Card/ListTile
        Card(
          elevation: 1,
          child: ListTile(
            leading: const Icon(Icons.restore_outlined, color: Colors.green),
            title: const Text("Restore Backup ZIP"),
            subtitle: const Text("Restores Dedo categories and tasks from a ZIP backup"),
            onTap: onImportBackup,
          ),
        ),
      ],
    );
  }
}
