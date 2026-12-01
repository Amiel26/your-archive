import 'package:material_ui/material_ui.dart';

/// Colours match the website (pink / maroon on blush).
class AppColors {
  static const pink = Color(0xFFD4789C);
  static const pinkDark = Color(0xFFC0628A);
  static const maroon = Color(0xFF8E3A5D);
  static const ink = Color(0xFF2B1D24);
  static const muted = Color(0xFF7A6470);
  static const blush = Color(0xFFFDF1F5);
  static const line = Color(0xFFF1D3E0);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.pink,
    primary: AppColors.pink,
    surface: AppColors.blush,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.blush,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.blush,
      foregroundColor: AppColors.ink,
      elevation: 0,
      titleTextStyle: TextStyle(
          fontFamily: 'serif', fontStyle: FontStyle.italic, fontSize: 22, color: AppColors.ink),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          backgroundColor: AppColors.pink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderSide: BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: AppColors.line)),
    ),
  );
}
