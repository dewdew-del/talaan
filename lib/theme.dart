import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Talaan colors, from the spec §10.
class TalaanColors {
  static const ground = Color(0xFFF8F9FC);
  static const card = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E7EB);
  static const rule = Color(0xFFF2F2F2);
  static const field = Color(0xFFF2F4F7); // filled inputs and photo slots
  static const text = Color(0xFF111827);
  static const muted = Color(0xFF5F6672);
  static const faint = Color(0xFF98A2B3); // icons only, never body text
  static const blue = Color(0xFF2952CC);
  static const tint = Color(0xFFEEF2FD);
  static const tintInk = Color(0xFF1F3A93);
  static const primary = Color(0xFF111827);
  static const late = Color(0xFFC4242A);
  static const inBg = Color(0xFFDCFCE7);
  static const inInk = Color(0xFF14532D);
}

/// Shared filled input look: grey fill, no outline, blue ring only when focused.
InputDecoration talaanField(String hint, {IconData? icon}) => InputDecoration(
  hintText: hint,
  prefixIcon: icon == null ? null : Icon(icon, color: TalaanColors.muted, size: 20),
);

ThemeData talaanTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: TalaanColors.blue,
      primary: TalaanColors.primary,
      surface: TalaanColors.card,
    ),
    scaffoldBackgroundColor: TalaanColors.ground,
    splashFactory: InkSparkle.splashFactory,
  );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  final text = GoogleFonts.dmSansTextTheme(base.textTheme);
  return base.copyWith(
    textTheme: text
        .copyWith(
          headlineMedium: text.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
          headlineSmall: text.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        )
        .apply(bodyColor: TalaanColors.text, displayColor: TalaanColors.text),
    appBarTheme: const AppBarTheme(
      backgroundColor: TalaanColors.ground,
      foregroundColor: TalaanColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    // Minimal: white surfaces on the grey ground, no outlines, no shadows.
    cardTheme: CardThemeData(
      color: TalaanColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(color: TalaanColors.rule, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TalaanColors.field,
      isDense: true,
      hintStyle: const TextStyle(color: TalaanColors.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: TalaanColors.blue, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TalaanColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFE4E7EC),
        minimumSize: const Size.fromHeight(48),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TalaanColors.text,
        side: const BorderSide(color: TalaanColors.border),
        shape: buttonShape,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    // Active tab = blue icon and label, no pill.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: TalaanColors.card,
      indicatorColor: Colors.transparent,
      elevation: 0,
      height: 64,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected) ? TalaanColors.blue : TalaanColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          color: s.contains(WidgetState.selected) ? TalaanColors.blue : TalaanColors.muted,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TalaanColors.text,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: TalaanColors.card,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
