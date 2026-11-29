import 'package:flutter/material.dart';
import 'package:dedo/core/constants/sizes.dart';
import 'package:dedo/core/constants/colors.dart';

class DAppbarTheme {
  DAppbarTheme._();

  // Light Theme for Appbar
  static const lightAppbarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: true,
    scrolledUnderElevation: 0,
    backgroundColor: DColors.bgLight,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: DColors.lightInkPrimary,
      size: DSizes.iconMd,
    ),
  );

  // Dark Theme For Appbar
  static const darkAppbarTheme = AppBarTheme(
    elevation: 0,
    centerTitle: true,
    scrolledUnderElevation: 0,
    backgroundColor: DColors.bgDark,
    surfaceTintColor: Colors.transparent,
    iconTheme: IconThemeData(
      color: DColors.darkInkPrimary,
      size: DSizes.iconMd,
    ),
  );
}
