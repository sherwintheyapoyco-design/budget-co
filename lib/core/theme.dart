import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

/// Budget Co. "Pitaka" colours. Each one has a single job:
/// navy is the wallet and trust, green is money in and money that is okay to use,
/// gold is ipon and money set aside, red is only for real warnings (always with words).
abstract final class BC {
  static const navy = Color(0xFF0B2D6B);
  static const navySoft = Color(0xFFEEF2F8);
  static const onNavy = Color(0xFFBFD2EC);
  static const onNavyDim = Color(0xFF6F8DBF);

  static const green = Color(0xFF12865A);
  static const greenSoft = Color(0xFFE3F2EA);
  static const mint = Color(0xFF8EE3B9);

  static const gold = Color(0xFFE0B04B);
  static const goldInk = Color(0xFF8A6514);
  static const goldDeep = Color(0xFFC99A2E);
  static const sobre = Color(0xFFF6ECD3);
  static const sobreFlap = Color(0xFFEBDAAE);

  static const red = Color(0xFFD94B40);
  static const redInk = Color(0xFFB83A30);

  static const ink = Color(0xFF0E1B33);
  static const ink2 = Color(0xFF3E4B66);
  static const mute = Color(0xFF5E6A82);
  static const line = Color(0xFFD5DED8);
  static const line2 = Color(0xFFEBF0EC);
  static const paper = Color(0xFFF3F6F2);
  static const track = Color(0xFFE3EAE5);
  static const card = Color(0xFFFFFFFF);
  static const stitch = Color(0x4DFFFFFF);

  static const radius = 14.0;
  static const radiusPocket = 22.0;
}

/// Numbers line up in columns (tabular figures).
const tabular = [FontFeature.tabularFigures()];

const appFont = 'Inter';

/// The name's typeface (Outfit Bold), for the wordmark and initials only.
const wordmarkFont = 'Outfit';

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: BC.navy,
    primary: BC.navy,
    onPrimary: Colors.white,
    secondary: BC.green,
    onSecondary: Colors.white,
    surface: BC.paper,
    onSurface: BC.ink,
    error: BC.redInk,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: appFont);
  final text = base.textTheme.apply(bodyColor: BC.ink, displayColor: BC.ink).copyWith(
        headlineMedium: const TextStyle(fontFamily: appFont, fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: BC.navy),
        titleLarge: const TextStyle(fontFamily: appFont, fontSize: 22, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: BC.navy),
        titleMedium: const TextStyle(fontFamily: appFont, fontSize: 17, height: 1.3, fontWeight: FontWeight.w700, color: BC.ink),
        bodyLarge: const TextStyle(fontFamily: appFont, fontSize: 15.5, height: 1.5, color: BC.ink),
        bodyMedium: const TextStyle(fontFamily: appFont, fontSize: 14.5, height: 1.5, color: BC.ink2),
        bodySmall: const TextStyle(fontFamily: appFont, fontSize: 12.5, height: 1.45, color: BC.mute),
        labelLarge: const TextStyle(fontFamily: appFont, fontSize: 15, fontWeight: FontWeight.w700),
      );
  return base.copyWith(
    scaffoldBackgroundColor: BC.paper,
    textTheme: text,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BC.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: appFont, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: BC.navy,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: BC.navy, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: appFont, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    dividerColor: BC.line2,
  );
}
