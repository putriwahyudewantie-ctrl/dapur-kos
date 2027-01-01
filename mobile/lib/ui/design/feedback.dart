import 'package:flutter/material.dart';

import '../../core/theme.dart';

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
      SoftBannerKind.sage => cSageSoft,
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
