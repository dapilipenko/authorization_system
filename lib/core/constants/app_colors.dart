import 'package:flutter/material.dart';

/// App color palette — Mint / Teal / Blue / Navy gradient
class AppColors {
  AppColors._();

  // Primary palette
  /// Mint — #A8FBD3 — rgb(168, 251, 211)
  static const Color mint = Color(0xFFA8FBD3);

  /// Teal — #4FB7B3 — rgb(79, 183, 179)
  static const Color teal = Color(0xFF4FB7B3);

  /// Blue — #637AB9 — rgb(99, 122, 185)
  static const Color blue = Color(0xFF637AB9);

  /// Navy — #31326F — rgb(49, 50, 111)
  static const Color navy = Color(0xFF31326F);

  // Material color swatches built from the palette
  static const MaterialColor mintSwatch = MaterialColor(0xFFA8FBD3, {
    50: Color(0xFFE8FEF3),
    100: Color(0xFFD0FDE7),
    200: Color(0xFFA8FBD3),
    300: Color(0xFF7CF5BC),
    400: Color(0xFF52EEA5),
    500: Color(0xFF33D98E),
    600: Color(0xFF27B574),
    700: Color(0xFF1C905B),
    800: Color(0xFF136C44),
    900: Color(0xFF0B4D30),
  });

  static const MaterialColor tealSwatch = MaterialColor(0xFF4FB7B3, {
    50: Color(0xFFE6F6F5),
    100: Color(0xFFC0E9E8),
    200: Color(0xFF97DBDA),
    300: Color(0xFF6ECCCB),
    400: Color(0xFF4FB7B3),
    500: Color(0xFF3EA39F),
    600: Color(0xFF33908C),
    700: Color(0xFF297C79),
    800: Color(0xFF1F6866),
    900: Color(0xFF154F4D),
  });

  static const MaterialColor blueSwatch = MaterialColor(0xFF637AB9, {
    50: Color(0xFFECEFF7),
    100: Color(0xFFCFD5EB),
    200: Color(0xFFB0BADE),
    300: Color(0xFF919FD1),
    400: Color(0xFF7A8CC7),
    500: Color(0xFF637AB9),
    600: Color(0xFF5569A5),
    700: Color(0xFF465790),
    800: Color(0xFF37457B),
    900: Color(0xFF283366),
  });

  static const MaterialColor navySwatch = MaterialColor(0xFF31326F, {
    50: Color(0xFFE8E8F0),
    100: Color(0xFFC5C5DA),
    200: Color(0xFF9F9FC2),
    300: Color(0xFF7979AB),
    400: Color(0xFF5B5C99),
    500: Color(0xFF31326F),
    600: Color(0xFF2C2D65),
    700: Color(0xFF252658),
    800: Color(0xFF1F204C),
    900: Color(0xFF161740),
  });

  // Semantic / functional colors
  static const Color success = Color(0xFF33D98E);
  static const Color warning = Color(0xFFF5A623);
  static const Color error = Color(0xFFE05263);
  static const Color info = Color(0xFF637AB9);

  // Light theme surface helpers
  static const Color lightBackground = Color(0xFFF8FCFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0F4F2);

  // Dark theme surface helpers
  static const Color darkBackground = Color(0xFF0F1033);
  static const Color darkSurface = Color(0xFF1A1B4A);
  static const Color darkSurfaceVariant = Color(0xFF252658);
}
