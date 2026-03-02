import 'package:flutter/material.dart';

class AppColors {
  // ===== Premium Theme Colors (Order Confirmation Style) =====

  // Primary Yellow/Gold - Main accent color
  static const Color primaryYellow = Color(0xffec6d13); // Vibrant yellow
  static const Color primaryYellowDark = Color(
    0xFFFAB000,
  ); // Darker yellow for hover
  static const Color primaryYellowLight = Color(0xFFFFF9C4); // Light yellow

  // Backgrounds
  static const Color backgroundColor = Color(
    0xFFFAF8F3,
  ); // Cream/beige background
  static const Color cardBackground = Color(0xFFFFFFFF); // Pure white for cards
  static const Color successBackground = Color(
    0xFFFFF3E0,
  ); // Light orange background

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A); // Dark text
  static const Color textSecondary = Color(0xFF6B5B4A); // Muted brown/tan
  static const Color textLight = Color(0xFF9E8B7B); // Light brown
  static const Color textWhite = Color(0xFFFFFFFF); // White text

  // Accent Colors
  static const Color accentTeal = Color(0xFF00897B); // Teal accent
  static const Color successGreen = Color(0xFF4CAF50); // Success green
  static const Color warningOrange = Color(0xFFFF9800); // Warning orange
  static const Color errorRed = Color(0xFFE63946); // Error red

  // Borders & Dividers
  static const Color borderColor = Color(0xFFE0D7CC); // Soft border
  static const Color dividerColor = Color(0xFFEFEBE5); // Light divider

  // Legacy colors (kept for backward compatibility)
  static const Color themeColor = Color(0xFF11161F);
  static const Color accentColor = Color(0xFFE63946);
  static const Color textColor = Colors.white;
  static const Color hintColor = Color(0xFFB0B3B8);
  static const Color inputFillColor = Color(0xFFF5F5F5);
  static const Color kBackgroundColor = Color(0xFF1C140E);
  static Color kCardColor = Color(0xFF423932);
  static Color kAccentColor = Color(0xffec6d13);
  static Color kInactiveColor = Color(0xFF423932);
}
