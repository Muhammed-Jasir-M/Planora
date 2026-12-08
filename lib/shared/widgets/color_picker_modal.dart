import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/utils/helper_functions.dart';
import 'package:planora/shared/widgets/app_sheet.dart';
import 'package:planora/shared/widgets/button.dart';
import 'package:material_ui/material_ui.dart';

/// Bespoke Editorial Color Picker Modal: a saturation/brightness plane, a hue
/// strip, and a live preview chip — no horizontal scrolling.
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
    final result = await showAppSheet<Color>(
      context: context,
      builder: (ctx) => DColorPickerModal(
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
  static const double _planeHeight = 170;
  static const double _hueBarHeight = 26;
  static const double _thumbSize = 20;

  static const List<Color> _hueColors = [
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF00FFFF),
    Color(0xFF0000FF),
    Color(0xFFFF00FF),
    Color(0xFFFF0000),
  ];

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

  void _syncColor() {
    setState(() {
      _currentColor = HSVColor.fromAHSV(
        1.0,
        _hue,
        _saturation,
        _value,
      ).toColor();
    });
    widget.onColorSelected(_currentColor);
  }

  void _handlePlane(Offset local, Size size) {
    _saturation = (local.dx / size.width).clamp(0.0, 1.0);
    _value = 1 - (local.dy / size.height).clamp(0.0, 1.0);
    _syncColor();
  }

  void _handleHue(Offset local, Size size) {
    _hue = (local.dx / size.width).clamp(0.0, 1.0) * 360;
    _syncColor();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final hexString =
        '#${_currentColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

    return DSheetBody(
      title: 'Custom Color',
      subtitle: 'Pick a custom accent color',
      icon: Icons.palette_outlined,
      scrollable: false,
      trailing: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DSizes.sm + DSizes.xs,
          vertical: DSizes.xs,
        ),
        decoration: BoxDecoration(
          color: _currentColor,
          borderRadius: BorderRadius.circular(DSizes.cardRadius),
          border: Border.all(
            color: isDark ? DColors.darkBorder : DColors.lightBorder,
            width: DSizes.hairlineBorder,
          ),
        ),
        child: Text(
          hexString,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: _currentColor.computeLuminance() > 0.5
                ? Colors.black
                : Colors.white,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPlane(context),
          const SizedBox(height: DSizes.md),
          _buildHueBar(context),
          const SizedBox(height: DSizes.lg),
          DButton(
            btnTitle: 'Select Color',
            icon: Icons.check_circle_outline,
            width: double.infinity,
            onTap: () => Navigator.of(context).pop(_currentColor),
          ),
        ],
      ),
    );
  }

  Widget _buildPlane(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final hueColor = HSVColor.fromAHSV(1.0, _hue, 1.0, 1.0).toColor();
    final radius = BorderRadius.circular(DSizes.borderRadiusLg);

    return Container(
      height: _planeHeight,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: isDark ? DColors.darkBorder : DColors.lightBorder,
          width: DSizes.hairlineBorder,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, _planeHeight);
          final thumbLeft = (_saturation * size.width).clamp(
            _thumbSize / 2,
            size.width - _thumbSize / 2,
          );
          final thumbTop = ((1 - _value) * size.height).clamp(
            _thumbSize / 2,
            size.height - _thumbSize / 2,
          );

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _handlePlane(details.localPosition, size),
            onPanUpdate: (details) => _handlePlane(details.localPosition, size),
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: hueColor)),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: thumbLeft - _thumbSize / 2,
                    top: thumbTop - _thumbSize / 2,
                    child: Container(
                      width: _thumbSize,
                      height: _thumbSize,
                      decoration: BoxDecoration(
                        color: _currentColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHueBar(BuildContext context) {
    final isDark = DHelperFunctions.isDarkMode(context);
    final radius = BorderRadius.circular(_hueBarHeight / 2);

    return SizedBox(
      height: _hueBarHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, _hueBarHeight);
          final thumbCenter = (_hue / 360 * size.width).clamp(
            _hueBarHeight / 2,
            size.width - _hueBarHeight / 2,
          );

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => _handleHue(details.localPosition, size),
            onPanUpdate: (details) => _handleHue(details.localPosition, size),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Align(
                  child: Container(
                    height: DSizes.borderRadiusLg,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: _hueColors),
                      borderRadius: BorderRadius.circular(
                        DSizes.borderRadiusSm,
                      ),
                      border: Border.all(
                        color: isDark
                            ? DColors.darkBorder
                            : DColors.lightBorder,
                        width: DSizes.hairlineBorder,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: thumbCenter - _hueBarHeight / 2,
                  child: Container(
                    width: _hueBarHeight,
                    height: _hueBarHeight,
                    decoration: BoxDecoration(
                      color: HSVColor.fromAHSV(
                        1.0,
                        _hue,
                        _saturation,
                        _value,
                      ).toColor(),
                      borderRadius: radius,
                      border: Border.all(
                        color: isDark ? DColors.white : DColors.black,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
