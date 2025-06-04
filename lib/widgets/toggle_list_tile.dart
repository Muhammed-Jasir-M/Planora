import 'package:dedo/utils/constants/colors.dart';
import 'package:dedo/utils/constants/sizes.dart';
import 'package:dedo/utils/helper_functions.dart';
import 'package:dedo/widgets/container.dart';
import 'package:flutter/material.dart';

class DToggleListTile extends StatefulWidget {
  const DToggleListTile({
    super.key,
    required this.onChanged,
    this.initialValue = false,
    required this.title,
    required this.iconEnabled,
    required this.iconDisabled,
  });

  final bool initialValue;
  final String title;
  final IconData iconEnabled, iconDisabled;
  final Function(bool) onChanged;

  @override
  State<DToggleListTile> createState() => _DToggleListTileState();
}

class _DToggleListTileState extends State<DToggleListTile> {
  late bool _isEnabled;

  @override
  void initState() {
    super.initState();
    _isEnabled = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: DSizes.sm,
        horizontal: DSizes.sm,
      ),
      child: Card(
        elevation: 0,
        color:
            DHelperFunctions.isDarkMode(context)
                ? DColors.darkGrey
                : DColors.lightGrey,
        child: SwitchListTile(
          title: Text(widget.title),
          subtitle: Text(_isEnabled ? 'Enabled' : 'Disabled'),
          value: _isEnabled,
          onChanged: (value) {
            setState(() => _isEnabled = value);
            widget.onChanged(value);
          },
          secondary: DContainer(
            backgroundColor: _isEnabled ? DColors.primary : Colors.grey,
            shape: BoxShape.circle,
            padding: const EdgeInsets.all(DSizes.sm),
            child: Icon(
              _isEnabled ? widget.iconEnabled : widget.iconDisabled,
              color: _isEnabled ? Colors.green : Colors.white,
            ),
          ),
          activeColor: DColors.primary,
          activeTrackColor: DColors.primary.withValues(alpha: 0.5),
          inactiveThumbColor: Colors.grey,
          inactiveTrackColor: Colors.grey.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
