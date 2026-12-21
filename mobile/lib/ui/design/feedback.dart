import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Banner lembut: kuning (#FBE7B6), peringatan (#F7E3DC), atau sage.
class SoftBanner extends StatelessWidget {
  final String text;
  final SoftBannerKind kind;
  final VoidCallback? onTap;
  final double radius;

  const SoftBanner(this.text, {super.key, this.kind = SoftBannerKind.soft, this.onTap, this.radius = radiusChip});

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      SoftBannerKind.danger => cDangerSoft,
      SoftBannerKind.sage => cSoft,
      SoftBannerKind.soft => cSoft,
    };
    final textColor = switch (kind) {
      SoftBannerKind.danger => cDanger,
      SoftBannerKind.sage => cSage,
      SoftBannerKind.soft => cBody,
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
        child: Text(text, style: AppTheme.sub.copyWith(color: textColor)),
      ),
    );
  }
}

enum SoftBannerKind { soft, danger, sage }

/// Chip status kecil di baris stok.
class StatusChip extends StatelessWidget {
  final String label;
  final StatusKind kind;

  const StatusChip(this.label, {super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final color = switch (kind) {
      StatusKind.soon => cAccentStrong,
      StatusKind.danger => cDanger,
      StatusKind.safe => cSage,
    };
    final fill = kind == StatusKind.danger ? cDangerSoft : cSoft;
    return Container(
      width: 102,
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: neuDecoration(color: fill, radius: radiusPill),
      alignment: Alignment.center,
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

enum StatusKind { soon, danger, safe }

/// Badge kecil (mis. "Perkiraan · 2 hari lagi").
class SoftBadge extends StatelessWidget {
  final String label;
  const SoftBadge(this.label, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: neuDecoration(color: cSoft, radius: radiusPill),
        alignment: Alignment.center,
        child: Text(label, style: AppTheme.badge.copyWith(color: cAccentStrong)),
      );
}
