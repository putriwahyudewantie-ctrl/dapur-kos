import 'package:flutter/material.dart';

// Token warna — design/design.md (sama dengan prototype FigCraft)
const cCanvas = Color(0xFFFAF1E8);
const cSurface = Color(0xFFFBF6EC);
const cSurfaceMuted = Color(0xFFF4EADE);
const cAccent = Color(0xFFF2C96B);
const cOnAccent = Color(0xFF3B2C0E);
const cInk = Color(0xFF2B2620);
const cBody = Color(0xFF5F574B);
const cMuted = Color(0xFF6F6556);
const cDanger = Color(0xFFA8442F);
const cDangerSoft = Color(0xFFF7E3DC);
const cSage = Color(0xFF7E8B6F);
const cSoft = Color(0xFFFBE7B6);

const double inset = 24.0;
const double radiusCard = 20.0;
const double radiusPill = 9999.0;

class AppTheme {
  static ThemeData get data => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: cAccent, surface: cCanvas),
        scaffoldBackgroundColor: cCanvas,
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      );

  static TextStyle get display => const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 32,
        color: cInk,
        height: 1.1,
      );

  static TextStyle get displayAccent => display.copyWith(color: cAccent);

  static TextStyle get header => const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 18,
        color: cInk,
      );

  static TextStyle get cardTitle => const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 16.5,
        color: cInk,
      );

  static TextStyle get body => const TextStyle(fontSize: 14, color: cBody, height: 1.4);
  static TextStyle get meta => const TextStyle(fontSize: 12.5, color: cMuted);
  static TextStyle get label => const TextStyle(fontSize: 12, color: cInk, fontWeight: FontWeight.w600);
  static TextStyle get button => const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
}
