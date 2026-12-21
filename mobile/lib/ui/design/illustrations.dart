import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Ilustrasi bulat generik untuk empty state.
Widget emptyIllustration(IconData icon) => Container(
      width: 120,
      height: 120,
      decoration: neuDecoration(color: cSoft, radius: radiusPill, strong: true),
      alignment: Alignment.center,
      child: Icon(icon, size: 48, color: cAccentStrong),
    );

/// Ilustrasi Splash: lingkaran kuning, panci, tutup, dua daun.
class SplashIllustration extends StatelessWidget {
  const SplashIllustration({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          children: [
            Positioned.fill(child: Container(decoration: neuDecoration(color: cSoft, radius: radiusPill))),
            Positioned(
              left: 35,
              top: 38,
              child: Container(
                width: 90,
                height: 66,
                decoration: neuDecoration(color: cAccent, radius: radiusPill),
              ),
            ),
            Positioned(
              left: 30,
              top: 28,
              child: Container(width: 100, height: 12, decoration: BoxDecoration(color: cOnAccent, borderRadius: BorderRadius.circular(radiusPill))),
            ),
            const Positioned(left: 0, top: 26, child: Icon(Icons.eco, size: 36, color: cSage)),
            const Positioned(right: 0, bottom: 12, child: Icon(Icons.eco, size: 36, color: cSage)),
          ],
        ),
      );
}
