import 'package:flutter/material.dart';

/// Menampilkan pop-up (sheet/dialog) di atas halaman yang sama, bukan route halaman baru.
Future<T?> showAppPopup<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (dialogContext, animation, secondaryAnimation) => Material(
        type: MaterialType.transparency,
        child: builder(dialogContext),
      ),
      transitionBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
