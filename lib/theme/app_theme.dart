import 'package:flutter/material.dart';

class AppColors {
  // Primary Islamic Emerald Palette
  static const Color emerald = Color(0xFF0F5132);
  static const Color emeraldDark = Color(0xFF08321F);
  static const Color emeraldDeep = Color(0xFF062316);
  static const Color emeraldLight = Color(0xFF1A734B);
  static const Color emeraldSoft = Color(0xFFE6F0EB);

  // Antique Gold Accents
  static const Color gold = Color(0xFFC8A24A);
  static const Color goldLight = Color(0xFFE2C678);
  static const Color goldDark = Color(0xFF9C7B2E);
  static const Color goldSoft = Color(0xFFFBF5E6);

  // Light Mode Warm Parchment / Ivory
  static const Color lightBg = Color(0xFFF7F4EC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardAlt = Color(0xFFF0EBE0);
  static const Color lightText = Color(0xFF14211B);
  static const Color lightMuted = Color(0xFF5D6F66);
  static const Color lightBorder = Color(0xFFE2DCCD);

  // Dark Mode Obsidian / Night Emerald
  static const Color darkBg = Color(0xFF0A1410);
  static const Color darkSurface = Color(0xFF11201A);
  static const Color darkCardAlt = Color(0xFF172B23);
  static const Color darkText = Color(0xFFF2EFE8);
  static const Color darkMuted = Color(0xFF96ADA1);
  static const Color darkBorder = Color(0xFF213A30);

  // Mushaf Reading Parchment
  static const Color mushafLightBg = Color(0xFFFAF6EB);
  static const Color mushafDarkBg = Color(0xFF0E1B16);

  static const Color success = Color(0xFF1E8759);
  static const Color warning = Color(0xFFD48806);
  static const Color danger = Color(0xFFB33939);
}

class AppTheme {
  static ThemeData lightTheme() {
    const scheme = ColorScheme.light(
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      primaryContainer: AppColors.emeraldSoft,
      onPrimaryContainer: AppColors.emeraldDark,
      secondary: AppColors.gold,
      onSecondary: AppColors.emeraldDeep,
      secondaryContainer: AppColors.goldSoft,
      onSecondaryContainer: AppColors.goldDark,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightText,
      outline: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Tajawal',
      scaffoldBackgroundColor: AppColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.lightText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerColor: AppColors.lightBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.emeraldSoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.emerald : AppColors.lightMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.emerald : AppColors.lightMuted,
            size: 24,
          );
        }),
      ),
    );
  }

  static ThemeData darkTheme() {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.emeraldDeep,
      primaryContainer: AppColors.darkCardAlt,
      onPrimaryContainer: AppColors.goldLight,
      secondary: AppColors.emeraldLight,
      onSecondary: Colors.white,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkText,
      outline: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Tajawal',
      scaffoldBackgroundColor: AppColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerColor: AppColors.darkBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.darkCardAlt,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.goldLight : AppColors.darkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.goldLight : AppColors.darkMuted,
            size: 24,
          );
        }),
      ),
    );
  }
}

extension ThemeContextX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get cardBg => isDark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get cardAltBg => isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt;
  Color get textMain => isDark ? AppColors.darkText : AppColors.lightText;
  Color get textMuted => isDark ? AppColors.darkMuted : AppColors.lightMuted;
  Color get borderColor => isDark ? AppColors.darkBorder : AppColors.lightBorder;
  Color get accentColor => isDark ? AppColors.goldLight : AppColors.emerald;
}
