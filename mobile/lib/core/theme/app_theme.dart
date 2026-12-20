import 'package:flutter/material.dart';

class AppTheme {
  // Brand Color Palette - Light
  static const Color primaryPurple = Color(0xFF6C4DF6);
  static const Color darkPurple = Color(0xFF4F35C9);
  static const Color lightPurple = Color(0xFFEDE7FF);
  static const Color veryLightLavender = Color(0xFFF7F4FF);
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textMainLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF667085);
  static const Color dividerLight = Color(0xFFE5E7EB);

  // Brand Color Palette - Dark (Pure OLED Black)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF000000);
  static const Color darkCard = Color(0xFF0D0D0D);
  static const Color darkElevated = Color(0xFF161616);
  static const Color primaryPurpleDark = Color(0xFF7C5CFF);
  static const Color secondaryPurpleDark = Color(0xFF9B82FF);
  static const Color textMainDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFA7B0C0);
  static const Color dividerDark = Color(0xFF1F1F1F);
  // Input & Wave specifics
  static const Color inputBackgroundLight = Color(0xFFF7F4FF);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color borderInputLight = Color(0xFFEBE4FF);
  static const Color hintLight = Color(0xFF9CA3AF);

  static const Color inputBackgroundDark = Color(0xFF0D0D0D);
  static const Color borderDark = Color(0xFF262626);
  static const Color hintDark = Color(0xFF7F8AA3);
  static const Color cursorDark = Color(0xFF9B82FF);
  static const Color errorDark = Color(0xFFFF6B6B);

  // Modern Light Theme (Default)
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryPurple,
    scaffoldBackgroundColor: backgroundLight,
    colorScheme: const ColorScheme.light(
      primary: primaryPurple,
      secondary: secondaryPurpleDark,
      surface: surfaceLight,
      surfaceContainerHighest: veryLightLavender,
      error: Color(0xFFEF4444),
      onPrimary: Colors.white,
      onSurface: textMainLight,
      outline: dividerLight,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primaryPurple,
      selectionColor: primaryPurple.withValues(alpha: 0.25),
      selectionHandleColor: primaryPurple,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryPurple;
        }
        return Colors.white;
      }),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surfaceLight,
      elevation: 0,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textMainLight,
        letterSpacing: -0.5,
      ),
      iconTheme: IconThemeData(color: textMainLight),
    ),
    cardTheme: CardThemeData(
      color: surfaceLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: dividerLight),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: dividerLight,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dividerLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dividerLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryPurple, width: 1.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: surfaceLight,
      selectedItemColor: primaryPurple,
      unselectedItemColor: textSecondaryLight,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );

  // Modern Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryPurpleDark,
    scaffoldBackgroundColor: darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: primaryPurpleDark,
      secondary: secondaryPurpleDark,
      surface: darkSurface,
      surfaceContainerHighest: darkCard,
      error: errorDark,
      onPrimary: Colors.white,
      onSurface: textMainDark,
      outline: dividerDark,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: cursorDark,
      selectionColor: Color(0x557C5CFF),
      selectionHandleColor: cursorDark,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryPurpleDark;
        }
        return darkCard;
      }),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: const BorderSide(color: borderDark, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkSurface,
      elevation: 0,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textMainDark,
        letterSpacing: -0.5,
      ),
      iconTheme: IconThemeData(color: textMainDark),
    ),
    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: dividerDark),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: dividerDark,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputBackgroundDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: hintDark, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dividerDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: dividerDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryPurpleDark, width: 1.5),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: darkSurface,
      selectedItemColor: primaryPurpleDark,
      unselectedItemColor: textSecondaryDark,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}
