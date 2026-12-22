import 'dart:async';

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
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            title,
                            style: const TextStyle(fontFamily: 'Georgia', fontSize: 20, color: cInk),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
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

/// Toast pill gelap di atas tab bar; otomatis menutup setelah 2.5 detik sesuai design.md.
class ToastPill extends StatefulWidget {
  final String message;
  final VoidCallback? onDone;
  final Duration duration;

  const ToastPill({
    super.key,
    required this.message,
    this.onDone,
    this.duration = const Duration(milliseconds: 2500),
  });

  @override
  State<ToastPill> createState() => _ToastPillState();
}

class _ToastPillState extends State<ToastPill> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    if (widget.onDone != null) {
      widget.onDone!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(color: cScrim.withValues(alpha: 0.6)),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 100,
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(color: cInk, borderRadius: BorderRadius.circular(radiusPill)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: cSage),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.message,
                        style: const TextStyle(fontSize: 13, color: cCanvas),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
}
