import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/theme/text_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/colors.dart';
import 'package:planora/core/theme/appbar_theme.dart';

class DAppTheme {
  DAppTheme._();

  static ButtonStyle _segmentedStyle({
    required Color accent,
    required Color base,
    required Color labelColor,
  }) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accent.withValues(alpha: 0.14);
        }
        return base;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return labelColor;
        }
        return labelColor.withValues(alpha: 0.65);
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: accent, width: 1.0);
        }
        return BorderSide.none;
      }),
    );
  }

  // Light Theme configuration
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.light,
    primaryColor: DColors.primary,
    scaffoldBackgroundColor: DColors.bgLight,
    disabledColor: DColors.lightGrey,
    dividerColor: DColors.lightDivider,
    dividerTheme: const DividerThemeData(
      color: DColors.lightDivider,
      thickness: 1.0,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: DColors.cardLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        side: const BorderSide(color: DColors.lightBorder, width: 1.0),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DColors.cardLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.lightBorder, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.lightBorder, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.terracotta, width: 1.0),
      ),
    ),
    appBarTheme: DAppbarTheme.lightAppbarTheme,
    textTheme: DTextTheme.lightTextTheme.apply(
      bodyColor: DColors.lightInkPrimary,
      displayColor: DColors.lightInkPrimary,
    ),
    iconTheme: const IconThemeData(
      color: DColors.darkGrey,
      size: DSizes.iconMd,
    ),
    colorScheme: const ColorScheme.light(
      surface: DColors.bgLight,
      onSurface: DColors.lightInkPrimary,
      primary: DColors.primary,
      secondary: DColors.secondary,
      tertiary: DColors.tertiary,
      surfaceContainerHighest: DColors.cardLight,
      outline: DColors.lightBorder,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: _segmentedStyle(
        accent: DColors.primary,
        base: DColors.cardLight,
        labelColor: DColors.black,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: DColors.primary,
      foregroundColor: Colors.black,
      elevation: 2,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: DColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DColors.cardLight,
      modalBackgroundColor: DColors.cardLight,
      showDragHandle: true,
      dragHandleColor: DColors.lightBorder,
      dragHandleSize: Size(DSizes.sheetHandleWidth, DSizes.sheetHandleHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DSizes.sheetRadius),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: DColors.primary,
      selectionColor: DColors.primary.withValues(alpha: 0.25),
      selectionHandleColor: DColors.primary,
    ),
  );

  // Dark Theme configuration
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',
    brightness: Brightness.dark,
    primaryColor: DColors.primary,
    scaffoldBackgroundColor: DColors.bgDark,
    disabledColor: DColors.darkGrey,
    dividerColor: DColors.darkDivider,
    dividerTheme: const DividerThemeData(
      color: DColors.darkDivider,
      thickness: 1.0,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: DColors.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        side: const BorderSide(color: DColors.darkBorder, width: 1.0),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DColors.cardDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.darkBorder, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.darkBorder, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DSizes.cardRadius),
        borderSide: const BorderSide(color: DColors.terracotta, width: 1.0),
      ),
    ),
    appBarTheme: DAppbarTheme.darkAppbarTheme,
    textTheme: DTextTheme.darkTextTheme.apply(
      bodyColor: DColors.darkInkPrimary,
      displayColor: DColors.darkInkPrimary,
    ),
    iconTheme: const IconThemeData(color: DColors.white, size: DSizes.iconMd),
    colorScheme: const ColorScheme.dark(
      surface: DColors.bgDark,
      onSurface: DColors.darkInkPrimary,
      primary: DColors.primary,
      secondary: DColors.secondary,
      tertiary: DColors.tertiary,
      surfaceContainerHighest: DColors.cardDark,
      outline: DColors.darkBorder,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: _segmentedStyle(
        accent: DColors.primary,
        base: DColors.cardDark,
        labelColor: DColors.white,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: DColors.primary,
      foregroundColor: Colors.black,
      elevation: 2,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: DColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DColors.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DSizes.borderRadiusLg),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DColors.cardDark,
      modalBackgroundColor: DColors.cardDark,
      showDragHandle: true,
      dragHandleColor: DColors.darkBorder,
      dragHandleSize: Size(DSizes.sheetHandleWidth, DSizes.sheetHandleHeight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DSizes.sheetRadius),
        ),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: DColors.primary,
      selectionColor: DColors.primary.withValues(alpha: 0.30),
      selectionHandleColor: DColors.primary,
    ),
  );
}
