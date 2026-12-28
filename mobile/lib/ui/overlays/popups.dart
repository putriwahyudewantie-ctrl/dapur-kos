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
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, animation, secondaryAnimation) => builder(dialogContext),
    );
