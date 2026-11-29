import 'package:planora/core/constants/category_colors.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:flutter/material.dart';

/// Bespoke Editorial Color Picker Modal with 24 curated swatches,
/// interactive Hue/Lightness slider, and live preview.
class DColorPickerModal extends StatefulWidget {
  const DColorPickerModal({
    super.key,
    required this.initialColor,
    required this.onColorSelected,
  });

  final Color initialColor;
  final ValueChanged<Color> onColorSelected;

  static Future<Color?> show({
    required BuildContext context,
    required Color initialColor,
  }) async {
    Color selected = initialColor;
    final result = await showModalBottomSheet<Color>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => DColorPickerModal(
            initialColor: initialColor,
            onColorSelected: (c) => selected = c,
          ),
    );
    return result ?? selected;
  }

  @override
  State<DColorPickerModal> createState() => _DColorPickerModalState();
}

class _DColorPickerModalState extends State<DColorPickerModal> {
  late Color _currentColor;
  late double _hue;
  late double _saturation;
  late double _value;

  @override
  void initState() {
    super.initState();
    _currentColor = widget.initialColor;
    final hsv = HSVColor.fromColor(_currentColor);
    _hue = hsv.hue;
    _saturation = hsv.saturation;
    _value = hsv.value;
  }

  void _updateFromHSV() {
    setState(() {
      _currentColor =
          HSVColor.fromAHSV(1.0, _hue, _saturation, _value).toColor();
    });
    widget.onColorSelected(_currentColor);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final hexString =
        '#${_currentColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? DColors.cardDark : DColors.cardLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: 1.0,
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        DSizes.md,
        DSizes.md,
        DSizes.md,
        MediaQuery.of(context).viewInsets.bottom + DSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? DColors.darkBorder : DColors.lightBorder,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: DSizes.md),

          // Header with Live Preview Chip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Choose Color',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _currentColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? DColors.darkBorder : DColors.lightBorder,
                    width: 1.0,
                  ),
                ),
                child: Text(
                  hexString,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:
                        _currentColor.computeLuminance() > 0.5
                            ? Colors.black
                            : Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DSizes.md),

          // 24 Curated Swatches Grid
          Text(
            'Curated Palette',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          const SizedBox(height: DSizes.sm),
          SizedBox(
            height: 110,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: categoryColorSwatches.length,
              itemBuilder: (context, index) {
                final color = categoryColorSwatches[index];
                final isSelected = _currentColor.toARGB32() == color.toARGB32();

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentColor = color;
                      final hsv = HSVColor.fromColor(color);
                      _hue = hsv.hue;
                      _saturation = hsv.saturation;
                      _value = hsv.value;
                    });
                    widget.onColorSelected(color);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            isSelected
                                ? (isDark ? Colors.white : Colors.black)
                                : Colors.transparent,
                        width: isSelected ? 2.5 : 0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child:
                        isSelected
                            ? Icon(
                              Icons.check,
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
          const SizedBox(height: DSizes.sm),

          // Custom Hue Slider
          Text(
            'Custom Hue',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: _hue,
              min: 0.0,
              max: 360.0,
              activeColor: _currentColor,
              onChanged: (val) {
                _hue = val;
                _updateFromHSV();
              },
            ),
          ),

          // Custom Saturation Slider
          Text(
            'Saturation & Intensity',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color:
                  isDark ? DColors.darkInkSecondary : DColors.lightInkSecondary,
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: _saturation,
              min: 0.2,
              max: 1.0,
              activeColor: _currentColor,
              onChanged: (val) {
                _saturation = val;
                _updateFromHSV();
              },
            ),
          ),
          const SizedBox(height: DSizes.md),

          // Confirm Button
          DButton(
            btnTitle: 'Apply Color',
            width: double.infinity,
            height: 48,
            btnColor: _currentColor,
            textColor:
                _currentColor.computeLuminance() > 0.5
                    ? Colors.black
                    : Colors.white,
            onTap: () => Navigator.of(context).pop(_currentColor),
          ),
        ],
      ),
    );
  }
}
