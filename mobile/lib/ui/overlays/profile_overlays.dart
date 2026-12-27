import 'package:flutter/material.dart';

import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext c) => OverlayShell(
      kind: OverlayKind.dialog,

      children: [
      ConfirmDialog(
        title: 'Keluar dari akun?',
        body: 'Stok dan rencana tetap tersimpan. Kamu bisa masuk lagi kapan saja.',
        secondary: 'Batal',
        primary: 'Keluar',
        dangerPrimary: true,
        onSecondary: () => Navigator.of(c).pop(),
        onPrimary: () async {
          await AppScope.of(c).logout();
          if (c.mounted) Navigator.of(c).pushNamedAndRemoveUntil('Splash', (_) => false);
        },
      ),
    ],
  );
}
