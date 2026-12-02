import 'package:material_ui/material_ui.dart';
import 'package:planora/core/constants/sizes.dart';
import 'package:planora/core/constants/colors.dart';

class DAppbarTheme {
  DAppbarTheme._();

  // Light Theme for Appbar
  static const lightAppbarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: DColors.lightInkPrimary,
      size: DSizes.iconMd,
    ),
  );

  // Dark Theme For Appbar
  static const darkAppbarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: false,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: DColors.darkInkPrimary,
      size: DSizes.iconMd,
    ),
  );
}
