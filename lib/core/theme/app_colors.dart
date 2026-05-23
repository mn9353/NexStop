import 'package:flutter/material.dart';

/// Source of truth: the provided Tailwind config in the design HTML.
abstract final class AppColors {
  static const background = Color(0xFF0F0F0F);
  static const surface = Color(0xFF131313);
  static const surfaceContainerLow = Color(0xFF1C1B1B);
  static const surfaceContainerHigh = Color(0xFF2A2A2A);
  static const surfaceVariant = Color(0xFF353534);

  static const primary = Color(0xFFC1C1FF);
  static const primaryContainer = Color(0xFF5D5FEF);
  static const inversePrimary = Color(0xFF4849DA);

  static const tertiary = Color(0xFF4AE183);

  static const onBackground = Color(0xFFE5E2E1);
  static const onSurface = Color(0xFFE5E2E1);
  static const onSurfaceVariant = Color(0xFFC7C4D7);

  static const outline = Color(0xFF908FA0);
  static const outlineVariant = Color(0xFF464555);

  static const error = Color(0xFFFFB4AB);
  static const errorContainer = Color(0xFF93000A);
  static const onErrorContainer = Color(0xFFFFDAD6);
}
