import 'package:flutter/material.dart';
import 'package:dedo/core/constants/colors.dart';

/// Standardized editorial section header with title and optional trailing action.
class DSectionHeading extends StatelessWidget {
  const DSectionHeading({
    super.key,
    this.onPressed,
    this.textColor,
    this.buttontitle = 'View all',
    required this.title,
    this.showActionbutton = true,
  });

  final Color? textColor;
  final bool showActionbutton;
  final String title, buttontitle;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Heading Text
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // Action Button
        if (showActionbutton)
          TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: DColors.primary,
              textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            child: Text(buttontitle),
          ),
      ],
    );
  }
}
