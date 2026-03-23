import 'package:flutter/material.dart';

/// App color palette tuned for the premium warm aesthetic
class AppColors {
  AppColors._();

  // Primary palette inspired by the reference gradient
  static const Color primary = Color(0xFF1C1F2D);
  static const Color accentSun = Color(0xFFF6B76D);
  static const Color accentPeach = Color(0xFFFBD3B8);
  static const Color accentGlow = Color(0xFF6F7DFF);

  // Backgrounds & surfaces
  static const Color backgroundLight = Color(0xFFFDF7F0);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF6F4F8);
  static const Color backgroundDark = Color(0xFF0B0F18);
  static const Color surfaceDark = Color(0xFF111627);
  static const Color surfaceVariantDark = Color(0xFF1B1F2B);

  // Text
  static const Color textPrimary = Color(0xFF1C1F2D);
  static const Color textSecondary = Color(0xFF546077);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF0B0F18);

  // Inputs & elements
  static const Color inputBackground = Color(0xFFF5F5F8);
  static const Color divider = Color(0xFFE7E9F1);
  static const Color shadow = Color(0x26000000);

  // Status indicators
  static const Color online = Color(0xFF4CD964);
  static const Color offline = Color(0xFF8F95A6);
  static const Color missedCall = Color(0xFFF15F5F);
  static const Color neutralBorder = Color(0xFFB6BACF);
  static const Color statusOnline = Color(0xFF4CD964);
  static const Color primaryLight = Color(0xFF6F7DFF);
  static const Color aiPrimary = Color(0xFF6F7DFF);
  static const Color receivedCall = Color(0xFF4CD964);
}

/// Main theme definitions for the application
class AppTheme {
  AppTheme._();

  static final _defaultText = const TextStyle(
    fontFamily: 'Inter',
    color: AppColors.textPrimary,
  );

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentSun,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.accentGlow,
      surface: AppColors.surfaceLight,
      background: AppColors.backgroundLight,
      onPrimary: AppColors.textLight,
      onSecondary: AppColors.textLight,
      onBackground: AppColors.textPrimary,
      onSurface: AppColors.textPrimary,
    ).copyWith(
      surfaceVariant: AppColors.surfaceVariantLight,
    );

    final baseText = _defaultText.copyWith(color: colorScheme.onBackground);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.background,
      canvasColor: colorScheme.background,
      cardColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: baseText.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(
          color: colorScheme.primary,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurface.withOpacity(0.65),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        showUnselectedLabels: true,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentGlow,
        foregroundColor: colorScheme.onPrimary,
        elevation: 6,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        shadowColor: AppColors.shadow,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline,
        thickness: 0.5,
        space: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      textTheme: TextTheme(
        bodyLarge: baseText.copyWith(fontSize: 16),
        bodyMedium: baseText.copyWith(fontSize: 14),
        labelLarge: baseText.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.accentGlow,
      brightness: Brightness.dark,
      primary: AppColors.textLight,
      secondary: AppColors.accentGlow,
      surface: AppColors.surfaceDark,
      background: AppColors.backgroundDark,
      onSurface: AppColors.textLight,
      onPrimary: AppColors.textLight,
      onBackground: AppColors.textLight,
    ).copyWith(
      surfaceVariant: AppColors.surfaceVariantDark,
    );

    final baseText = _defaultText.copyWith(color: colorScheme.onBackground);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.background,
      canvasColor: colorScheme.background,
      cardColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: baseText.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.onSurface,
        unselectedItemColor: colorScheme.onSurface.withOpacity(0.65),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentGlow,
        foregroundColor: colorScheme.onPrimary,
        elevation: 6,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        shadowColor: AppColors.shadow,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline,
        thickness: 0.5,
        space: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.accentGlow.withOpacity(0.9), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      textTheme: TextTheme(
        bodyLarge: baseText.copyWith(fontSize: 16),
        bodyMedium: baseText.copyWith(fontSize: 14),
        labelLarge: baseText.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
