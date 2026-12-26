import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Tombol pil: kuning (48/56) atau sekunder (44), dengan bayangan ganda.
class NeuButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final double height;
  final bool dangerText;
  final Color fill;
  final TextStyle? textStyle;

  const NeuButton(
    this.label, {
    super.key,
    this.onTap,
    this.primary = true,
    this.height = 48,
    this.dangerText = false,
    this.fill = cAccent,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color: primary ? fill : cCanvas,
          borderRadius: BorderRadius.circular(radiusPill),
          child: InkWell(
            borderRadius: BorderRadius.circular(radiusPill),
            onTap: onTap,
            child: Container(
              decoration: neuDecoration(color: primary ? fill : cCanvas, radius: radiusPill),
              alignment: Alignment.center,
              child: Text(
                label,
                style: textStyle ??
                    (primary
                        ? AppTheme.button
                        : AppTheme.buttonSecondary.copyWith(color: dangerText ? cDanger : cInk)),
              ),
            ),
          ),
        ),
      );
}

class NeuLink extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final TextAlign align;

  const NeuLink(this.label, {super.key, this.onTap, this.color = cBody, this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Text(label, textAlign: align, style: AppTheme.link.copyWith(color: color)),
          ),
        ),
      );
}
