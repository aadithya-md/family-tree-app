import 'package:flutter/material.dart';

/// Colours from the design canvas.
abstract final class Palette {
  static const ground = Color(0xFFF5F4EF);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF17211C);
  static const inkSoft = Color(0xFF56635C);
  static const inkFaint = Color(0xFF9AA69F);
  static const inkMid = Color(0xFF3B4740);
  static const border = Color(0xFFDCE0DA);
  static const divider = Color(0xFFE4E6E1);
  static const green = Color(0xFF1F6B52);
  static const greenDark = Color(0xFF174F3D);
  static const greenTint = Color(0xFFE3EFE9);
  static const greenRing = Color(0xFFCFE4DA);
  static const line = Color(0xFFB9C3BC);
  static const dots = Color(0xFFD9DDD6);
  static const danger = Color(0xFFB3261E);
  static const dangerTint = Color(0xFFF9E8E6);

  static const fatherFill = Color(0xFFDCE6F5);
  static const fatherDot = Color(0xFF9DB8E0);
  static const motherFill = Color(0xFFF6E3CC);
  static const motherDot = Color(0xFFE2B57E);
  static const ownFill = Color(0xFFD3E8DE);
  static const ownDot = Color(0xFF7FB89D);
  static const deceasedFill = Color(0xFFECEDEA);
  static const deceasedBorder = Color(0xFFD5D9D3);
  static const deceasedDot = Color(0xFFCDD1CB);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.green,
    primary: Palette.green,
    onPrimary: Colors.white,
    surface: Palette.ground,
    onSurface: Palette.ink,
    error: Palette.danger,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true, scaffoldBackgroundColor: Palette.ground, fontFamily: 'Inter');
  const display = 'Bricolage Grotesque';
  final text = base.textTheme.apply(bodyColor: Palette.ink, displayColor: Palette.ink);
  return base.copyWith(
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(fontFamily: display, fontWeight: FontWeight.w700, letterSpacing: -0.5, fontSize: 28),
      headlineSmall: text.headlineSmall?.copyWith(fontFamily: display, fontWeight: FontWeight.w700, letterSpacing: -0.3, fontSize: 24),
      titleLarge: text.titleLarge?.copyWith(fontFamily: display, fontWeight: FontWeight.w700, fontSize: 20),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 14),
      bodySmall: text.bodySmall?.copyWith(color: Palette.inkSoft, fontSize: 13),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.ground,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Palette.ink),
    ),
    cardTheme: const CardThemeData(
      color: Palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Palette.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ink,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: Palette.border),
        backgroundColor: Palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: Palette.green)),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Palette.green, width: 2),
      ),
      labelStyle: const TextStyle(color: Palette.inkSoft),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Palette.surface,
      selectedColor: Palette.ink,
      side: const BorderSide(color: Palette.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Palette.ink),
      secondaryLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
      showCheckmark: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.surface,
      indicatorColor: Palette.greenTint,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 11,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? Palette.green : Palette.inkSoft,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? Palette.green : Palette.inkSoft),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Palette.divider, space: 1, thickness: 1),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Palette.surface,
        selectedBackgroundColor: Palette.greenTint,
        selectedForegroundColor: Palette.greenDark,
        side: const BorderSide(color: Palette.border),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
