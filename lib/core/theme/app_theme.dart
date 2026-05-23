import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    textTheme: GoogleFonts.interTextTheme(),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primary,
      onPrimary: Color(0xFF1200A9),
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: Color(0xFFFAF7FF),
      secondary: Color(0xFFFFD393),
      onSecondary: Color(0xFF432C00),
      secondaryContainer: Color(0xFFFDAF00),
      onSecondaryContainer: Color(0xFF694600),
      tertiary: Color(0xFF4AE183),
      onTertiary: Color(0xFF003919),
      tertiaryContainer: Color(0xFF008343),
      onTertiaryContainer: Color(0xFFE2FFE4),
      error: AppColors.error,
      onError: Color(0xFF690005),
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerHighest: Color(0xFF353534),
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: AppColors.onSurface,
      onInverseSurface: Color(0xFF313030),
      inversePrimary: AppColors.inversePrimary,
    ),
    textTheme: GoogleFonts.interTextTheme().apply(
      bodyColor: AppColors.onSurface,
      displayColor: AppColors.onSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
  );
}
