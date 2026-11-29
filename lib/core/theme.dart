import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// Budget Co. colours, named after things on a Filipino table.
/// Pandan is money that is yours to use, ube is money set aside,
/// mangga is ipon (savings) and the coach, sili is only for real warnings.
abstract final class BC {
  static const ink = Color(0xFF1B1F24);
  static const ink2 = Color(0xFF454C57);
  static const mute = Color(0xFF6B727C);
  static const line = Color(0xFFE3E5DF);
  static const paper = Color(0xFFF4F5F1);
  static const card = Color(0xFFFFFFFF);

  static const pandan = Color(0xFF1E6B50);
  static const pandanDeep = Color(0xFF12483A);
  static const pandanSoft = Color(0xFFE2EFE8);

  static const ube = Color(0xFF5F4FA0);
  static const ubeSoft = Color(0xFFECE9F6);

  static const mangga = Color(0xFFF2B33D);
  static const manggaInk = Color(0xFF7A5200);
  static const manggaSoft = Color(0xFFFCF0D4);

  static const sili = Color(0xFFB8402B);

  static const radius = 18.0;
  static const radiusSmall = 12.0;
}

/// Numbers line up in columns (tabular figures).
const tabular = [FontFeature.tabularFigures()];

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BC.pandan,
    primary: BC.pandan,
    onPrimary: Colors.white,
    secondary: BC.mangga,
    surface: BC.paper,
    onSurface: BC.ink,
    error: BC.sili,
  );
  const font = 'PlusJakartaSans';
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: font);
  final text = base.textTheme.apply(bodyColor: BC.ink, displayColor: BC.ink).copyWith(
        headlineMedium: const TextStyle(fontFamily: font, fontSize: 26, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: -0.4, color: BC.ink),
        titleLarge: const TextStyle(fontFamily: font, fontSize: 20, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: BC.ink),
        titleMedium: const TextStyle(fontFamily: font, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700, color: BC.ink),
        bodyLarge: const TextStyle(fontFamily: font, fontSize: 16, height: 1.5, color: BC.ink),
        bodyMedium: const TextStyle(fontFamily: font, fontSize: 14.5, height: 1.5, color: BC.ink2),
        bodySmall: const TextStyle(fontFamily: font, fontSize: 12.5, height: 1.45, color: BC.mute),
        labelLarge: const TextStyle(fontFamily: font, fontSize: 15, fontWeight: FontWeight.w700),
      );
  return base.copyWith(
    scaffoldBackgroundColor: BC.paper,
    textTheme: text,
    appBarTheme: const AppBarTheme(
      backgroundColor: BC.paper,
      foregroundColor: BC.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: font, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: BC.ink),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: BC.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: BC.pandanSoft,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(color: states.contains(WidgetState.selected) ? BC.pandanDeep : BC.mute),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: font,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? BC.pandanDeep : BC.mute,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BC.pandan,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: font, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BC.ink,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: BC.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontFamily: font, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    dividerColor: BC.line,
  );
}
