import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';

class DTextTheme {
  DTextTheme._();

  static const _fontFamily = 'Poppins';

  static TextStyle _style({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  // Light Theme For Text
  static TextTheme lightTextTheme = TextTheme(
    headlineLarge: _style(
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: DColors.dark,
    ),
    headlineMedium: _style(
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    headlineSmall: _style(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleLarge: _style(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleMedium: _style(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleSmall: _style(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: DColors.dark,
    ),
    bodyLarge: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    bodyMedium: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: DColors.dark,
    ),
    bodySmall: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
    labelLarge: _style(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    labelMedium: _style(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
    labelSmall: _style(
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
  );

  // Dark Theme For Text
  static TextTheme darkTextTheme = TextTheme(
    headlineLarge: _style(
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: DColors.light,
    ),
    headlineMedium: _style(
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    headlineSmall: _style(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleLarge: _style(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleMedium: _style(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleSmall: _style(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: DColors.light,
    ),
    bodyLarge: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    bodyMedium: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: DColors.light,
    ),
    bodySmall: _style(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
    labelLarge: _style(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    labelMedium: _style(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
    labelSmall: _style(
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
  );
}
