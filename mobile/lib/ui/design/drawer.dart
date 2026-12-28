import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'spacing.dart';

class BottomDrawer extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onClose;

  const BottomDrawer({
    super.key,
    required this.title,
    required this.children,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: cCanvas,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: cSurfaceMuted, borderRadius: BorderRadius.circular(2)),
              ),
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
      );
}

Future<T?> showBottomDrawer<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
  double? height,
}) =>
    showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: cInk.withValues(alpha: 0.24),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final media = MediaQuery.of(sheetContext);
        final maxH = media.size.height * 0.86;
        final desired = height ?? maxH;
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SizedBox(
            height: desired > maxH ? maxH : desired,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: BottomDrawer(
                  title: title,
                  children: children,
                  onClose: () => Navigator.of(sheetContext).pop(),
                ),
              ),
            ),
          ),
        );
      },
    );
