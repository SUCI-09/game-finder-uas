import 'package:flutter/material.dart';

class GameFinderTheme {
  static const Color background = Color(0xFF0B0E15);
  static const Color surface = Color(0xFF171C2B);
  static const Color surfaceRaised = Color(0xFF20263A);
  static const Color border = Color(0xFF303A57);
  static const Color violet = Color(0xFF7564FF);
  static const Color cyan = Color(0xFF11C7F4);
  static const Color muted = Color(0xFFA6B5D1);
  static const Color pink = Color(0xFFFF4D8D);

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: violet,
      secondary: cyan,
      surface: surface,
      onSurface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: background,
      outline: border,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceRaised,
      hintStyle: const TextStyle(color: muted),
      prefixIconColor: cyan,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: cyan, width: 1.4),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceRaised,
      selectedColor: violet,
      side: const BorderSide(color: border),
      labelStyle: const TextStyle(color: muted),
      shape: const StadiumBorder(),
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: border),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontWeight: FontWeight.w700),
      bodyMedium: TextStyle(color: muted),
    ),
  );
}
