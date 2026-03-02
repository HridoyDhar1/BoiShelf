import 'package:flutter/material.dart';
import 'app_color.dart';

class AppTheme {
  // Light Theme Data
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primaryYellow,
      scaffoldBackgroundColor: AppColors.backgroundColor,

      // Color Scheme
      colorScheme: ColorScheme.light(
        primary: AppColors.primaryYellow,
        secondary: AppColors.accentTeal,
        error: AppColors.errorRed,
        background: AppColors.backgroundColor,
        surface: AppColors.cardBackground,
        onPrimary: AppColors.textPrimary,
        onSecondary: AppColors.textWhite,
        onError: AppColors.textWhite,
        onBackground: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
      ),

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cardBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: _titleLarge(),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryYellow,
          foregroundColor: AppColors.textPrimary,
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          textStyle: _bodyLargeMedium(),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryYellow,
          side: BorderSide(color: AppColors.primaryYellow, width: 2),
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: _bodyLargeMedium(),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryYellow,
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          textStyle: _bodyMedium(),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.backgroundColor,
        contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryYellow, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.errorRed, width: 2),
        ),
        hintStyle: _bodyMedium(),
        labelStyle: _bodyMedium(),
        errorStyle: _bodySmall().copyWith(color: AppColors.errorRed),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: AppColors.dividerColor,
        thickness: 1,
        space: 16,
      ),

      // Typography
      textTheme: TextTheme(
        displayLarge: _displayLarge(),
        displayMedium: _displayMedium(),
        displaySmall: _displaySmall(),
        headlineLarge: _headlineLarge(),
        headlineMedium: _headlineMedium(),
        headlineSmall: _headlineSmall(),
        titleLarge: _titleLarge(),
        titleMedium: _titleMedium(),
        titleSmall: _titleSmall(),
        bodyLarge: _bodyLarge(),
        bodyMedium: _bodyMedium(),
        bodySmall: _bodySmall(),
        labelLarge: _labelLarge(),
        labelMedium: _labelMedium(),
        labelSmall: _labelSmall(),
      ),
    );
  }

  // ===== Typography Functions =====

  static TextStyle _displayLarge() => TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.12,
    letterSpacing: -0.25,
  );

  static TextStyle _displayMedium() => TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.16,
  );

  static TextStyle _displaySmall() => TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.22,
  );

  static TextStyle _headlineLarge() => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.25,
  );

  static TextStyle _headlineMedium() => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.29,
  );

  static TextStyle _headlineSmall() => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.33,
  );

  static TextStyle _titleLarge() => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.27,
    letterSpacing: 0.1,
  );

  static TextStyle _titleMedium() => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.15,
  );

  static TextStyle _titleSmall() => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.43,
    letterSpacing: 0.1,
  );

  static TextStyle _bodyLarge() => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.5,
  );

  static TextStyle _bodyLargeMedium() => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.5,
  );

  static TextStyle _bodyMedium() => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.43,
    letterSpacing: 0.25,
  );

  static TextStyle _bodySmall() => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textLight,
    height: 1.33,
    letterSpacing: 0.4,
  );

  static TextStyle _labelLarge() => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.43,
    letterSpacing: 0.1,
  );

  static TextStyle _labelMedium() => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.33,
    letterSpacing: 0.5,
  );

  static TextStyle _labelSmall() => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textLight,
    height: 1.45,
    letterSpacing: 0.5,
  );
}
