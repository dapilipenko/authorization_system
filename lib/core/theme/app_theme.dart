import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Central theme configuration using the Mint-Teal-Blue-Navy palette.
class AppTheme {
  AppTheme._();

  // ───────────── Light Theme ─────────────

  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      // Navy as primary — the strongest accent
      primary: AppColors.navy,
      onPrimary: Colors.white,
      primaryContainer: AppColors.mint,
      onPrimaryContainer: AppColors.navy,
      // Teal as secondary
      secondary: AppColors.teal,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.teal.withValues(alpha: 0.15),
      onSecondaryContainer: AppColors.teal,
      // Blue as tertiary
      tertiary: AppColors.blue,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.blue.withValues(alpha: 0.15),
      onTertiaryContainer: AppColors.blue,
      // Surfaces
      surface: AppColors.lightSurface,
      onSurface: AppColors.navy,
      surfaceContainerHighest: AppColors.lightSurfaceVariant,
      onSurfaceVariant: AppColors.navy.withValues(alpha: 0.65),
      // Outlines
      outline: AppColors.teal.withValues(alpha: 0.5),
      outlineVariant: AppColors.teal.withValues(alpha: 0.2),
      // Error
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.error.withValues(alpha: 0.12),
      onErrorContainer: AppColors.error,
      // Inverse
      inverseSurface: AppColors.navy,
      onInverseSurface: AppColors.mint,
      inversePrimary: AppColors.mint,
      shadow: Colors.black26,
      scrim: Colors.black54,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: AppColors.teal,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.teal,
          side: const BorderSide(color: AppColors.teal),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.blue),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.mint.withValues(alpha: 0.10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.teal.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.navy, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        labelStyle: TextStyle(color: AppColors.navy.withValues(alpha: 0.7)),
        prefixIconColor: AppColors.teal,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal;
          }
          return null;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.teal.withValues(alpha: 0.2)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.teal,
      ),
      iconTheme: const IconThemeData(color: AppColors.teal),
      dividerTheme: DividerThemeData(
        color: AppColors.teal.withValues(alpha: 0.2),
      ),
    );
  }

  // ───────────── Dark Theme ─────────────

  static ThemeData get dark {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.mint,
      onPrimary: AppColors.navy,
      primaryContainer: AppColors.navy,
      onPrimaryContainer: AppColors.mint,
      secondary: AppColors.teal,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.teal.withValues(alpha: 0.25),
      onSecondaryContainer: AppColors.mint,
      tertiary: AppColors.blue,
      onTertiary: Colors.white,
      tertiaryContainer: AppColors.blue.withValues(alpha: 0.25),
      onTertiaryContainer: Color(0xFFCFD5EB),
      surface: AppColors.darkSurface,
      onSurface: Color(0xFFE8E8F0),
      surfaceContainerHighest: AppColors.darkSurfaceVariant,
      onSurfaceVariant: Color(0xFFB0B1D0),
      outline: AppColors.teal.withValues(alpha: 0.6),
      outlineVariant: AppColors.teal.withValues(alpha: 0.25),
      error: Color(0xFFFF8A95),
      onError: Color(0xFF5C0010),
      errorContainer: AppColors.error.withValues(alpha: 0.25),
      onErrorContainer: Color(0xFFFF8A95),
      inverseSurface: AppColors.mint,
      onInverseSurface: AppColors.navy,
      inversePrimary: AppColors.navy,
      shadow: Colors.black45,
      scrim: Colors.black87,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.mint,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: AppColors.teal,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.mint,
          side: const BorderSide(color: AppColors.teal),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.mint),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navy.withValues(alpha: 0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.teal.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mint, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF8A95)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF8A95), width: 2),
        ),
        labelStyle: const TextStyle(color: Color(0xFFB0B1D0)),
        prefixIconColor: AppColors.teal,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.teal;
          }
          return null;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.teal.withValues(alpha: 0.25)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkSurfaceVariant,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.mint,
      ),
      iconTheme: const IconThemeData(color: AppColors.teal),
      dividerTheme: DividerThemeData(
        color: AppColors.teal.withValues(alpha: 0.25),
      ),
    );
  }
}
