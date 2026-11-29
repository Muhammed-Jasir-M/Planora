import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Horizontal curated color palette with an optional custom-color action.
///
/// Shared by the task form, category form sheet and color picker entry points.
class DColorSwatchPicker extends StatelessWidget {
  const DColorSwatchPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.label = 'Color',
    this.onCustomTap,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;
  final String label;
  final VoidCallback? onCustomTap;

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: DSizes.formLabelSize,
                ),
              ),
            ),
            if (onCustomTap != null)
              TextButton.icon(
                onPressed: onCustomTap,
                icon: const Icon(Icons.colorize_rounded, size: 16),
                label: const Text('Custom'),
                style: TextButton.styleFrom(
                  foregroundColor: DColors.primary,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: DSizes.xs),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categoryColorSwatches.length,
            separatorBuilder: (_, __) => const SizedBox(width: DSizes.sm),
            itemBuilder: (context, index) {
              final color = categoryColorSwatches[index];
              final isSelected = selectedColor.toARGB32() == color.toARGB32();

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onColorSelected(color);
                },
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          isSelected
                              ? (isDark ? DColors.white : DColors.black)
                              : Colors.transparent,
                      width: 2.0,
                    ),
                  ),
                  child:
                      isSelected
                          ? Icon(
                            Icons.check_rounded,
                            size: 16,
                            color:
                                color.computeLuminance() > 0.5
                                    ? Colors.black
                                    : Colors.white,
                          )
                          : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
