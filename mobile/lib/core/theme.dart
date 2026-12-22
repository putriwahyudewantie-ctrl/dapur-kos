import 'package:flutter/material.dart';

const cCanvas = Color(0xFFFAF1E8);
const cSurface = Color(0xFFFAF1E8);
const cSurfaceMuted = Color(0xFFF4EADE);
const cScrim = Color(0xFFF4EADE);
const cAccent = Color(0xFFF2C96B);
const cAccentStrong = Color(0xFFE9B84E);
const cOnAccent = Color(0xFF3B2C0E);
const cInk = Color(0xFF2B2620);
const cBody = Color(0xFF5F574B);
const cMuted = Color(0xFF6F6556);
const cFaint = Color(0xFF8B8577);
const cDanger = Color(0xFFA8442F);
const cDangerSoft = Color(0xFFF7E3DC);
const cSage = Color(0xFF7E8B6F);
const cSoft = Color(0xFFFBE7B6);

const double frameWidth = 390;
const double frameHeight = 844;
const double inset = 24;
const double radiusCard = 24;
const double radiusRow = 20;
const double radiusChip = 16;
const double radiusPill = 9999;

/// Bayangan hangat ganda. [strong] dipakai kartu besar & tab bar.
List<BoxShadow> neuShadow({bool strong = false, bool insetShadow = false}) {
  final dark = Color.lerp(const Color(0xFF785F3E), Colors.transparent, 0.82)!;
  final light = Colors.white.withValues(alpha: 0.9);
  final offset = strong ? 8.0 : 5.0;
  final blur = strong ? 18.0 : 12.0;
  if (insetShadow) {
    return [
      BoxShadow(color: dark, offset: const Offset(4, 4), blurRadius: 10, spreadRadius: -2),
      BoxShadow(color: light, offset: const Offset(-4, -4), blurRadius: 10, spreadRadius: -2),
    ];
  }
  return [
    BoxShadow(color: dark, offset: Offset(offset, offset), blurRadius: blur),
    BoxShadow(color: light, offset: Offset(-offset, -offset), blurRadius: blur),
  ];
}

BoxDecoration neuDecoration({
  Color color = cCanvas,
  double radius = radiusCard,
  bool strong = false,
  bool insetShadow = false,
  Color? border,
  double borderWidth = 1,
}) {
  if (insetShadow) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEEE2D3), Color(0xFFFBF6EE)],
      ),
      border: Border.all(
        color: border ?? const Color(0x18785F3E),
        width: borderWidth,
      ),
    );
  }
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: neuShadow(strong: strong),
    border: border == null ? null : Border.all(color: border, width: borderWidth),
  );
}

class AppTheme {
  static ThemeData get data => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: cAccent, surface: cCanvas),
        scaffoldBackgroundColor: cCanvas,
        fontFamily: 'Segoe UI',
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
      );

  static const TextStyle serif = TextStyle(fontFamily: 'Georgia', color: cInk, fontWeight: FontWeight.w400);
  static const TextStyle display = TextStyle(fontFamily: 'Georgia', fontSize: 32, height: 38 / 32, color: cInk);
  static const TextStyle displayAccent = TextStyle(fontFamily: 'Georgia', fontSize: 32, height: 38 / 32, color: cAccent);
  static const TextStyle header = TextStyle(fontFamily: 'Georgia', fontSize: 18, color: cInk);
  static const TextStyle section = TextStyle(fontFamily: 'Georgia', fontSize: 16, color: cInk);
  static const TextStyle stat = TextStyle(fontFamily: 'Georgia', fontSize: 24, color: cInk);
  static const TextStyle cardTitle = TextStyle(fontFamily: 'Georgia', fontSize: 16.5, color: cInk);
  static const TextStyle rowTitle = TextStyle(fontFamily: 'Georgia', fontSize: 16.5, color: cInk);
  static const TextStyle body = TextStyle(fontSize: 14, color: cBody, height: 1.4);
  static const TextStyle sub = TextStyle(fontSize: 12.5, color: cBody, height: 1.4);
  static const TextStyle meta = TextStyle(fontSize: 12.5, color: cMuted);
  static const TextStyle hint = TextStyle(fontSize: 12, color: cMuted);
  static const TextStyle label = TextStyle(fontSize: 12, color: cInk, fontWeight: FontWeight.w600);
  static const TextStyle field = TextStyle(fontSize: 14, color: cBody);
  static const TextStyle chip = TextStyle(fontSize: 12, color: cBody, fontWeight: FontWeight.w500);
  static const TextStyle chipActive = TextStyle(fontSize: 12, color: cOnAccent, fontWeight: FontWeight.w600);
  static const TextStyle badge = TextStyle(fontSize: 11, color: cOnAccent, fontWeight: FontWeight.w600);
  static const TextStyle button = TextStyle(fontSize: 14, color: cOnAccent, fontWeight: FontWeight.w600);
  static const TextStyle buttonSecondary = TextStyle(fontSize: 14, color: cInk, fontWeight: FontWeight.w600);
  static const TextStyle link = TextStyle(fontSize: 12.5, color: cMuted);
}
