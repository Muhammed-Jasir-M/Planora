import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:planora/core/constants/colors.dart';

/// Tactile floating action button with Cyan primary accent, dark icon, and haptics.
class DFloatingActionButton extends StatelessWidget {
  const DFloatingActionButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      backgroundColor: DColors.primary,
      elevation: 2,
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed?.call();
      },
      shape: const CircleBorder(),
      child: const Icon(CupertinoIcons.add, color: Colors.black, size: 26),
    );
  }
}
