import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Curated color palette with an optional custom-color action.
///
/// The swatches wrap into two rows on phone widths instead of scrolling
/// horizontally, matching the reference category form.
class DColorSwatchPicker extends StatelessWidget {
  const DColorSwatchPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.label = 'Color',
    this.onCustomTap,
  });

  /// Twelve swatches keep the palette at two rows on a 320dp-wide screen.
  static const int visibleSwatchCount = 12;

  // one-off: the swatch size is tuned so 12 circles wrap into two rows.
  static const double _swatchSize = 38;
  static const double _swatchBorderWidth = 2;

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
                icon: const Icon(Icons.colorize_rounded, size: DSizes.iconSm),
                label: const Text('Custom'),
                style: TextButton.styleFrom(
                  foregroundColor: isDark
                      ? DColors.primary
                      : DColors.lightInkSecondary,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: DSizes.xs),
        Builder(
          builder: (context) {
            final presets = categoryColorSwatches
                .take(visibleSwatchCount)
                .toList();
            final isCustomColor = !presets.any(
              (c) => c.toARGB32() == selectedColor.toARGB32(),
            );
            final displaySwatches = isCustomColor
                ? [selectedColor, ...presets]
                : presets;
            return Wrap(
              spacing: DSizes.sm,
              runSpacing: DSizes.sm,
              children: [
                for (final color in displaySwatches)
                  _ColorSwatch(
                    color: color,
                    isSelected: selectedColor.toARGB32() == color.toARGB32(),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      if (isCustomColor &&
                          color.toARGB32() == selectedColor.toARGB32() &&
                          onCustomTap != null) {
                        onCustomTap!();
                      } else {
                        onColorSelected(color);
                      }
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final contrast = color.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: DColorSwatchPicker._swatchSize,
        height: DColorSwatchPicker._swatchSize,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? contrast : Colors.transparent,
            width: DColorSwatchPicker._swatchBorderWidth,
          ),
        ),
        child: isSelected
            ? Icon(Icons.check_rounded, size: DSizes.iconSm, color: contrast)
            : null,
      ),
    );
  }
}
