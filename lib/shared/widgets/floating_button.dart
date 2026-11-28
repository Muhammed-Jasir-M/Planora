import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dedo/core/constants/colors.dart';
import 'package:dedo/core/utils/helper_functions.dart';
import 'package:dedo/features/task/add_task.dart';

/// Finora-style floating action button with Cyan primary accent, black icon, and haptics.
class DFloatingActionButton extends StatelessWidget {
  const DFloatingActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: DColors.primary,
      elevation: 2,
      onPressed: () {
        HapticFeedback.lightImpact();
        DHelperFunctions.navigateToScreen(
          context,
          const AddTaskScreen(),
        );
      },
      shape: const CircleBorder(),
      child: const Icon(
        CupertinoIcons.add,
        color: Colors.black,
        size: 26,
      ),
    );
  }
}
