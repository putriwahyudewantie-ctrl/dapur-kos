import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'actions.dart';
import 'chrome.dart';
import 'scope.dart';

/// Sheet untuk overlay: latar terang, sheet radius atas 28, handle, header.
class SheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onClose;
  final double height;

  const SheetScaffold({super.key, required this.title, required this.children, this.onClose, this.height = 690});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: height,
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              decoration: const BoxDecoration(
                color: cCanvas,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(width: 36, height: 4, decoration: BoxDecoration(color: cSurfaceMuted, borderRadius: BorderRadius.circular(2))),
                  ),
                  gap(16),
                  SizedBox(
                    width: double.infinity,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(title, style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, color: cInk)),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 20, color: cInk),
                            onPressed: onClose ?? () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  gap(16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

/// Dialog konfirmasi dua tombol.
class ConfirmDialog extends StatelessWidget {
  final String title;
  final String body;
  final String secondary;
  final String primary;
  final VoidCallback? onSecondary;
  final VoidCallback? onPrimary;
  final bool dangerPrimary;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.secondary,
    required this.primary,
    this.onSecondary,
    this.onPrimary,
    this.dangerPrimary = false,
  });

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim)),
          Center(
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(20),
              decoration: neuDecoration(radius: radiusCard, strong: true),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, color: cInk)),
                  gap(10),
                  metaText(body),
                  gap(20),
                  Row(
                    children: [
                      Expanded(child: NeuButton(secondary, primary: false, height: 44, onTap: onSecondary ?? () => Navigator.of(context).pop())),
                      const SizedBox(width: 10),
                      Expanded(child: NeuButton(primary, primary: false, height: 44, dangerText: dangerPrimary, onTap: onPrimary)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class ToastPill extends StatelessWidget {
  final String message;
  final VoidCallback? onDone;

  const ToastPill({super.key, required this.message, this.onDone});

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(child: Container(color: cScrim.withValues(alpha: 0.6))),
          Positioned(
            left: 24,
            right: 24,
            bottom: 100,
            child: GestureDetector(
              onTap: onDone ?? () => Navigator.of(context).pop(),
              child: Container(
                height: 44,
                decoration: BoxDecoration(color: cInk, borderRadius: BorderRadius.circular(radiusPill)),
                alignment: Alignment.center,
                child: Text(message, style: const TextStyle(fontSize: 13, color: cCanvas)),
              ),
            ),
          ),
        ],
      );
}
