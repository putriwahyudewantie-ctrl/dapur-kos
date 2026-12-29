import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import 'popups.dart';

Future<void> showAuthGatePopup(BuildContext context) => showAppPopup(
      context,
      builder: (dialogContext) => AuthGateSheet(rootContext: context),
    );

class AuthGateSheet extends StatefulWidget {
  final BuildContext rootContext;

  const AuthGateSheet({super.key, required this.rootContext});

  @override
  State<AuthGateSheet> createState() => _AuthGateSheetState();
}

class _AuthGateSheetState extends State<AuthGateSheet> {
  bool _register = false;

  @override
  Widget build(BuildContext context) {
    final vm = AppScope.of(context);
    final agreed = vm.draft('agree') == 'true';
    return SheetScaffold(
      title: 'Masuk / Daftar',
      height: _register ? 640 : 520,
      onClose: () {
        vm.dismissAuthGate();
        Navigator.of(context).pop();
      },
      children: [
        metaText('Masuk untuk menyimpan stok, rencana, dan favoritmu.'),
        gap(16),
        if (_register) ...[
          FormBox(
            label: 'Nama',
            hint: 'Masukkan namamu...',
            value: vm.draft('name'),
            onChanged: (v) => vm.setDraft('name', v),
          ),
          gap(10),
        ],
        FormBox(
          label: 'Email',
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          value: vm.draft('email'),
          error: vm.errorOrNull('email'),
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        FormBox(
          label: 'Kata sandi',
          hint: _register ? 'Minimal 8 karakter' : '••••••••',
          obscure: true,
          value: vm.draft('password'),
          error: vm.errorOrNull('password'),
          onChanged: (v) => vm.setDraft('password', v),
        ),
        if (_register) ...[
          gap(10),
          FormBox(
            label: 'Konfirmasi kata sandi',
            hint: 'Ulangi kata sandi',
            obscure: true,
            value: vm.draft('confirm'),
            error: vm.errorOrNull('confirm'),
            onChanged: (v) => vm.setDraft('confirm', v),
          ),
          gap(10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => vm.setDraft('agree', agreed ? 'false' : 'true'),
            child: Row(
              children: [
                Icon(agreed ? Icons.check_box : Icons.check_box_outlined, size: 18, color: cInk),
                const SizedBox(width: 8),
                Expanded(child: metaText('Setuju untuk menyimpan data stok saya')),
              ],
            ),
          ),
          if (vm.error('agree').isNotEmpty) ...[
            gap(4),
            Text(vm.error('agree'), style: const TextStyle(fontSize: 12, color: cDanger)),
          ],
        ],
        if (vm.error('auth').isNotEmpty) ...[gap(12), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],
        gap(16),
        NeuButton(
          vm.authBusy ? 'Memproses...' : (_register ? 'Buat akun' : 'Masuk'),
          busy: vm.authBusy,
          onTap: vm.authBusy
              ? null
              : () async {
                  final ok = _register ? await vm.register() : await vm.login();
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
        ),
        gap(4),
        NeuLink(
          _register ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar sekarang',
          onTap: () {
            vm.setDraft('agree', 'false');
            setState(() => _register = !_register);
          },
        ),
        if (!_register)
          NeuLink(
            'Lupa kata sandi?',
            color: cMuted,
            onTap: () {
              vm.dismissAuthGate();
              Navigator.of(context).pop();
              Navigator.of(widget.rootContext).pushNamed('Lupa kata sandi');
            },
          ),
      ],
    );
  }
}
