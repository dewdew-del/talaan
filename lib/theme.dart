import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Talaan colors, from the spec §10.
class TalaanColors {
  static const ground = Color(0xFFF8F9FC);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E7EB);
  static const rule = Color(0xFFF2F2F2);
  static const text = Color(0xFF111827);
  static const muted = Color(0xFF5F6672);
  static const blue = Color(0xFF2952CC);
  static const tint = Color(0xFFEEF2FD);
  static const tintInk = Color(0xFF1F3A93);
  static const primary = Color(0xFF111827);
  static const late = Color(0xFFC4242A);
  static const inBg = Color(0xFFDCFCE7);
  static const inInk = Color(0xFF14532D);
}

ThemeData talaanTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: TalaanColors.blue,
      primary: TalaanColors.primary,
      surface: TalaanColors.card,
    ),
    scaffoldBackgroundColor: TalaanColors.ground,
  );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(6));
  return base.copyWith(
    textTheme: GoogleFonts.dmSansTextTheme(
      base.textTheme,
    ).apply(bodyColor: TalaanColors.text, displayColor: TalaanColors.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: TalaanColors.ground,
      foregroundColor: TalaanColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: TalaanColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: TalaanColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: TalaanColors.rule, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TalaanColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TalaanColors.text,
        side: const BorderSide(color: Color(0xFFD1D5DB)),
        shape: buttonShape,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: TalaanColors.card,
      indicatorColor: TalaanColors.tint,
      elevation: 0,
    ),
  );
}
