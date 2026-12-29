import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'actions.dart';
import 'chrome.dart';
import 'spacing.dart';

/// Sheet untuk overlay: latar terang, sheet radius atas 28, handle, header.
class SheetScaffold extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onClose;
  final double height;

  const SheetScaffold({super.key, required this.title, required this.children, this.onClose, this.height = 690});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height * 0.88;
    final sheetHeight = height > maxHeight ? maxHeight : height;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose ?? () => Navigator.of(context).pop(),
              child: Container(color: cInk.withValues(alpha: 0.24)),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Container(
                  height: sheetHeight,
                  padding: EdgeInsets.fromLTRB(24, 12, 24, 20 + media.padding.bottom),
                  decoration: const BoxDecoration(
                    color: cCanvas,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x282B2620),
                        blurRadius: 32,
                        offset: Offset(0, -10),
                      ),
                    ],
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
                                tooltip: 'Tutup',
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
            ),
          ),
        ],
      ),
    );
  }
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
  final bool primaryAccent;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.body,
    required this.secondary,
    required this.primary,
    this.onSecondary,
    this.onPrimary,
    this.dangerPrimary = false,
    this.primaryAccent = false,
  });

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onSecondary ?? () => Navigator.of(context).pop(),
                child: Container(color: cInk.withValues(alpha: 0.24)),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cCanvas,
                    borderRadius: BorderRadius.circular(radiusCard),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x302B2620),
                        blurRadius: 30,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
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
                          Expanded(
                            child: NeuButton(
                              primary,
                              primary: primaryAccent,
                              height: primaryAccent ? 48 : 44,
                              dangerText: dangerPrimary,
                              onTap: onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

/// Toast pill gelap di atas tab bar; otomatis menutup setelah 2.5 detik sesuai design.md.
class ToastPill extends StatefulWidget {
  final String message;
  final VoidCallback? onDone;
  final Duration duration;
  final bool withScrim;

  const ToastPill({
    super.key,
    required this.message,
    this.onDone,
    this.duration = const Duration(milliseconds: 2500),
    this.withScrim = true,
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
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            if (widget.withScrim)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _dismiss,
                  child: Container(color: cInk.withValues(alpha: 0.18)),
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
        ),
      );
}

/// Toast sukses mengambang di atas halaman & pop-up; auto-dismiss 2,5 detik.
class SuccessToast extends StatefulWidget {
  final String? message;
  final VoidCallback onDismiss;
  final Duration duration;

  const SuccessToast({
    super.key,
    required this.message,
    required this.onDismiss,
    this.duration = const Duration(milliseconds: 2500),
  });

  @override
  State<SuccessToast> createState() => _SuccessToastState();
}

class _SuccessToastState extends State<SuccessToast> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant SuccessToast oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _timer = null;
    if (widget.message != null && widget.message!.isNotEmpty) {
      _timer = Timer(widget.duration, () {
        if (mounted) widget.onDismiss();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    if (message == null || message.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44, maxWidth: 480),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: cInk,
                  borderRadius: BorderRadius.circular(radiusPill),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x282B2620),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: cSage),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message,
                        style: const TextStyle(fontSize: 13, color: cCanvas),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DomainErrorToast extends StatefulWidget {
  final String? message;
  final VoidCallback onDismiss;
  final VoidCallback? onRetry;
  final Duration duration;

  const DomainErrorToast({
    super.key,
    required this.message,
    required this.onDismiss,
    this.onRetry,
    this.duration = const Duration(milliseconds: 3500),
  });

  @override
  State<DomainErrorToast> createState() => _DomainErrorToastState();
}

class _DomainErrorToastState extends State<DomainErrorToast> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant DomainErrorToast oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    final message = widget.message;
    if (message != null && message.isNotEmpty) {
      _timer = Timer(widget.duration, () {
        if (mounted) widget.onDismiss();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    if (message == null || message.isEmpty) return const SizedBox.shrink();
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 480),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: cDangerSoft,
                  borderRadius: BorderRadius.circular(radiusChip),
                  border: Border.all(color: cDanger.withValues(alpha: 0.35)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F2B2620),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 18, color: cDanger),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: AppTheme.sub.copyWith(color: cDanger, fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (widget.onRetry != null)
                      TextButton(
                        onPressed: widget.onRetry,
                        style: TextButton.styleFrom(
                          foregroundColor: cDanger,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Coba lagi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    Semantics(
                      button: true,
                      label: 'Tutup peringatan',
                      child: InkWell(
                        onTap: widget.onDismiss,
                        borderRadius: BorderRadius.circular(radiusPill),
                        child: const SizedBox(
                          width: 28,
                          height: 28,
                          child: Icon(Icons.close, size: 16, color: cDanger),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
