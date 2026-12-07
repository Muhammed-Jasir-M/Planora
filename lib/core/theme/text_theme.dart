import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';

/// Editorial type scale: Poppins for headings and titles, Lato for body copy.
///
/// Lato ships only Regular (400) and Bold (700); Flutter resolves the
/// intermediate 500/600 weights to the closest bundled face.
class DTextTheme {
  DTextTheme._();

  static const _headingFamily = 'Poppins';
  static const _bodyFamily = 'Lato';

  static TextStyle _heading({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: _headingFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle _body({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return TextStyle(
      fontFamily: _bodyFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  // Light Theme For Text
  static TextTheme lightTextTheme = TextTheme(
    headlineLarge: _heading(
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: DColors.dark,
    ),
    headlineMedium: _heading(
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    headlineSmall: _heading(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleLarge: _heading(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleMedium: _heading(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    titleSmall: _body(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: DColors.dark,
    ),
    bodyLarge: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    bodyMedium: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: DColors.dark,
    ),
    bodySmall: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
    labelLarge: _body(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: DColors.dark,
    ),
    labelMedium: _body(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
    labelSmall: _body(
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: DColors.dark,
    ),
  );

  // Dark Theme For Text
  static TextTheme darkTextTheme = TextTheme(
    headlineLarge: _heading(
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: DColors.light,
    ),
    headlineMedium: _heading(
      fontSize: 24.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    headlineSmall: _heading(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleLarge: _heading(
      fontSize: 18.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleMedium: _heading(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    titleSmall: _body(
      fontSize: 16.0,
      fontWeight: FontWeight.w500,
      color: DColors.light,
    ),
    bodyLarge: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    bodyMedium: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.w500,
      color: DColors.light,
    ),
    bodySmall: _body(
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
    labelLarge: _body(
      fontSize: 12.0,
      fontWeight: FontWeight.w600,
      color: DColors.light,
    ),
    labelMedium: _body(
      fontSize: 12.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
    labelSmall: _body(
      fontSize: 10.0,
      fontWeight: FontWeight.normal,
      color: DColors.light,
    ),
  );
}
