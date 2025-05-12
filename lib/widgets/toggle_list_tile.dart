import 'package:dedo/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class DToggleListTile extends StatelessWidget {
  const DToggleListTile({
    super.key,
    required this.onChanged,
    this.isEnabled = false,
    required this.title,
    required this.iconEnabled,
    required this.iconDisabled,
  });

  final bool isEnabled;
  final String title;
  final IconData iconEnabled, iconDisabled;
  final Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DSizes.md),
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(isEnabled ? 'Enabled' : 'Disabled'),
        value: isEnabled,
        onChanged: onChanged,
        secondary: Icon(
          isEnabled ? iconEnabled : iconDisabled,
          color: isEnabled ? Colors.green : Colors.grey,
        ),
      ),
    );
  }
}
