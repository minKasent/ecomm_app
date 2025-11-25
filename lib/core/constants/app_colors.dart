import 'package:flutter/material.dart';

class AppColors {
  // Minimalist Premium Color Scheme - Beige & Black

  // Primary Colors
  static const Color primary = primaryBlack; // Added alias
  static const Color primaryBeige = Color(0xFFF5F1E8);
  static const Color primaryBlack = Color(0xFF1A1A1A);
  static const Color secondaryBeige = Color(0xFFE8E1D3);
  static const Color accentGold = Color(0xFFD4AF37);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF8F8F8);
  static const Color mediumGray = Color(0xFFBDBDBD);
  static const Color darkGray = Color(0xFF757575);
  static const Color charcoal = Color(0xFF424242);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Text Colors
  static const Color textPrimary = primaryBlack;
  static const Color textSecondary = Color(0xFF616161);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textOnDark = white;

  // Background Colors
  static const Color background = primaryBeige;
  static const Color surface = white;
  static const Color surfaceVariant = lightGray;

  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  // Shadow Colors
  static const Color shadow = Color(0x1A000000);
  static const Color shadowLight = Color(0x0D000000);
}
