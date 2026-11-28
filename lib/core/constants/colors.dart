import 'package:flutter/material.dart';

/// Planora Design System Tokens — Hybrid Modern Editorial.
/// Combines Finora's signature brand primary (#00B2E7 Cyan) with tactile archival
/// paper surfaces, deep slate charcoal, hairline borders, and purposeful semantic tones.
class DColors {
  DColors._();

  // Brand Accents — Exact Finora Twin Palette
  static const Color primary = Color(0xFF00B2E7); // Finora Cyan
  static const Color secondary = Color(0xFFD97706); // Warm Amber - harmonious opposing complement
  static const Color tertiary = Color(0xFFFF8D6C);
  static const Color accent = primary;
  static const Color primaryColor = primary;

  // Light Palette — Warm Archival Paper & Ink
  static const Color bgLight = Color(0xFFFBFBFA);
  static const Color parchment = bgLight;
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF4F3EF);
  static const Color lightDivider = Color(0xFFE8E7E3);
  static const Color lightBorder = Color(0xFFC5C2BC); // Crisp visible outline

  static const Color lightInkPrimary = Color(0xFF191918); // Archival Sumi Ink
  static const Color lightInkSecondary = Color(0xFF686862); // Slate Ink
  static const Color lightInkTertiary = Color(0xFF9E9D97);

  // Dark Palette — Deep Slate Charcoal & Soft Milk Ink
  static const Color bgDark = Color(0xFF131312);
  static const Color cardDark = Color(0xFF1C1C1A);
  static const Color darkSurfaceSubtle = Color(0xFF262624);
  static const Color darkDivider = Color(0xFF2C2C29);
  static const Color darkBorder = Color(0xFF383834);

  static const Color darkInkPrimary = Color(0xFFEBEBE8);
  static const Color darkInkSecondary = Color(0xFF9C9C94);
  static const Color darkInkTertiary = Color(0xFF6B6B65);

  // Purposeful Editorial Semantics
  static const Color forestSage = Color(0xFF264E36); // Completed tasks, streaks, success
  static const Color sageLight = Color(0xFFEBF2ED);
  static const Color sageDark = Color(0xFF1A3324);
  static const Color success = forestSage;

  static const Color terracotta = Color(0xFFB3542B); // High priority, overdue, destructive
  static const Color terracottaLight = Color(0xFFFAECE6);
  static const Color terracottaDark = Color(0xFF3D1E10);
  static const Color error = terracotta;

  static const Color warmAmber = Color(0xFFD97706); // Medium priority, pending, warning
  static const Color amberMuted = Color(0xFF9E7118);
  static const Color warning = warmAmber;
  static const Color info = Color(0xFF1976D2);

  // Legacy & Alias Compatibility
  static const Color light = bgLight;
  static const Color dark = bgDark;
  static const Color primaryBackground = bgLight;
  static const Color lightContainer = cardLight;
  static const Color darkContainer = cardDark;

  // Text Colors
  static const Color textPrimary = lightInkPrimary;
  static const Color textSecondary = lightInkSecondary;
  static const Color textWhite = Colors.white;

  // Button Colors
  static const Color buttonPrimary = primary;
  static const Color buttonSecondary = Color(0xFF6C757D);
  static const Color buttonDisabled = Color(0xFFC4C4C4);

  // Border Colors
  static const Color borderPrimary = lightBorder;
  static const Color borderSecondary = lightDivider;
  static const Color outline = lightBorder;

  // Neutral Shades
  static const Color black = Color(0xFF000000);
  static const Color darkerGrey = Color(0xFF20242C);
  static const Color darkGrey = Color(0xFF2E2E2E);
  static const Color grey = Color(0xFFE0E0E0);
  static const Color softGrey = Color(0xFFF4F4F4);
  static const Color lightGrey = Color(0xFFF0EDED);
  static const Color white = Color(0xFFFFFFFF);

  // Refined Brand Gradients
  static const Gradient floatingButtonGradient = LinearGradient(
    colors: [
      Color(0xFF0096C7),
      primary,
    ],
  );

  static const Gradient linearGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0096C7),
      primary,
      Color(0xFF48CAE4),
    ],
  );

  static const Gradient boxGradient = LinearGradient(
    colors: [
      Color(0xFF0096C7),
      primary,
    ],
  );

  static const Gradient barChartGradient = LinearGradient(
    colors: [
      primary,
      Color(0xFF48CAE4),
    ],
  );

  // Category colors
  static List<Color> categoryColors = [
    Color(0xFFFFCDD2),
    Color(0xFFBBDEFB),
    Color(0xFFC8E6C9),
    Color(0xFFFFF9C4),
    Color(0xFFE1BEE7),
    Color(0xFFF8BBD0),
  ];
}
