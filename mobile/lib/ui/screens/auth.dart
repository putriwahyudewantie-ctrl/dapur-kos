import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> authScreens = {
  'Splash': ScreenSpec(
    body: (c) => [
      gap(60),
      const Center(child: SplashIllustration()),
      gap(90),
      const Center(child: Text('Dapur Kos', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, color: cInk))),
      gap(14),
      const Center(child: Text('Masak dari yang kamu punya.', style: AppTheme.sub)),
      gap(153),
      NeuButton(
        'Mulai',
        height: 56,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: cOnAccent),
        onTap: () => Navigator.of(c).pushNamed('Masuk'),
      ),
      gap(12),
      NeuLink('Sudah punya akun? Masuk', onTap: () => Navigator.of(c).pushNamed('Masuk'), color: cFaint),
    ],
  ),
  'Masuk': ScreenSpec(
    title: 'Masuk',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final showPw = _d(c, 'showPassword', 'false') == 'true';
      return [
        const DisplayTitle('Selamat datang', highlight: 'kembali.'),
        gap(36),
        FormBox(
          label: 'Email',
          hint: 'nadia@kos.id',
          keyboardType: TextInputType.emailAddress,
          error: vm.error('email'),
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        FormBox(
          label: 'Kata sandi',
          hint: '••••••••',
          obscure: !showPw,
          error: vm.error('password'),
          onChanged: (v) => vm.setDraft('password', v),
          trailing: Icon(
            showPw ? Icons.visibility : Icons.visibility_outlined,
            size: 20,
            color: cInk,
          ),
          onTrailingTap: () => vm.setDraft('showPassword', showPw ? 'false' : 'true'),
        ),
        gap(4),
        NeuLink('Lupa kata sandi?', align: TextAlign.left, onTap: () => Navigator.of(c).pushNamed('Lupa kata sandi')),
        gap(12),
        NeuButton('Masuk', onTap: () {
          vm.login();
          if (vm.error('email').isEmpty && vm.error('password').isEmpty) {
            Navigator.of(c).pushNamed(vm.isKnownEmail(vm.draft('email')) ? 'Stok' : 'Masuk — email belum terdaftar');
          }
        }),
        gap(18),
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0x182B2620))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: metaText('atau', size: 12),
            ),
            const Expanded(child: Divider(color: Color(0x182B2620))),
          ],
        ),
        gap(18),
        NeuButton('Daftar', primary: false, onTap: () => Navigator.of(c).pushNamed('Daftar')),
        gap(20),
        NeuLink('Belum punya akun? Daftar sekarang', onTap: () => Navigator.of(c).pushNamed('Daftar')),
      ];
    },
  ),
  'Daftar': ScreenSpec(
    title: 'Daftar',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final agreed = _d(c, 'agree', 'false') == 'true';
      return [
        const DisplayTitle('Mulai dari', highlight: 'dapurmu.'),
        gap(36),
        FormBox(
          label: 'Email',
          hint: 'nadia@kos.id',
          keyboardType: TextInputType.emailAddress,
          error: vm.error('email'),
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        FormBox(
          label: 'Kata sandi',
          obscure: true,
          hint: 'Minimal 8 karakter',
          error: vm.error('password'),
          onChanged: (v) => vm.setDraft('password', v),
        ),
        gap(10),
        FormBox(
          label: 'Konfirmasi kata sandi',
          hint: 'Ulangi kata sandi',
          obscure: true,
          error: vm.error('confirm'),
          onChanged: (v) => vm.setDraft('confirm', v),
        ),
        gap(12),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => vm.setDraft('agree', agreed ? 'false' : 'true'),
          child: Row(children: [
            Icon(agreed ? Icons.check_box : Icons.check_box_outlined, size: 18, color: cInk),
            const SizedBox(width: 8),
            Expanded(child: metaText('Setuju untuk menyimpan data stok saya')),
          ]),
        ),
        if (vm.error('agree').isNotEmpty) ...[
          gap(4),
          Text(vm.error('agree'), style: const TextStyle(fontSize: 12, color: cDanger)),
        ],
        gap(18),
        NeuButton('Buat akun', onTap: () {
          if (vm.isKnownEmail(vm.draft('email'))) {
            Navigator.of(c).pushNamed('Daftar — email sudah dipakai');
            return;
          }
          vm.register();
          if (vm.error('email').isEmpty &&
              vm.error('password').isEmpty &&
              vm.error('confirm').isEmpty &&
              vm.error('agree').isEmpty) {
            Navigator.of(c).pushNamed('Dapur masih kosong');
          }
        }),
        NeuLink('Sudah punya akun? Masuk', onTap: () => Navigator.of(c).pushNamed('Masuk')),
      ];
    },
  ),
  'Masuk — email belum terdaftar': ScreenSpec(
    title: 'Masuk',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Selamat datang', highlight: 'kembali.'),
        gap(36),
        FormBox(label: 'Email', hint: 'nadia@kos.id', error: 'Email ini belum terdaftar.', onChanged: (v) => vm.setDraft('email', v)),
        gap(10),
        const FormBox(label: 'Kata sandi', hint: '••••••••', obscure: true),
        gap(14),
        const SoftBanner('Coba daftar dengan email ini, atau periksa lagi ejaannya.', kind: SoftBannerKind.danger),
        gap(14),
        NeuButton('Daftar sekarang', onTap: () => Navigator.of(c).pushNamed('Daftar')),
        gap(10),
        NeuButton('Coba lagi', primary: false, onTap: () => Navigator.of(c).pop()),
      ];
    },
  ),
  'Daftar — email sudah dipakai': ScreenSpec(
    title: 'Daftar',
    back: true,
    body: (c) => [
      const DisplayTitle('Mulai dari', highlight: 'dapurmu.'),
      gap(36),
      const FormBox(label: 'Email', hint: 'nadia@kos.id', error: 'Email ini sudah terdaftar.'),
      gap(10),
      const FormBox(label: 'Kata sandi', hint: '••••••••', obscure: true),
      gap(10),
      const FormBox(label: 'Konfirmasi kata sandi', hint: '••••••••', obscure: true),
      gap(14),
      const SoftBanner('Masuk untuk melihat stok dan rencana kamu.', kind: SoftBannerKind.danger),
      gap(14),
      NeuButton('Masuk saja', onTap: () => Navigator.of(c).pushNamed('Masuk')),
      gap(10),
      NeuButton('Ganti email', primary: false, onTap: () => Navigator.of(c).pop()),
    ],
  ),
  'Lupa kata sandi': ScreenSpec(
    title: 'Lupa kata sandi',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        gap(12),
        const DisplayTitle('Reset', highlight: 'kata sandi.'),
        gap(36),
        FormBox(
          label: 'Email',
          hint: 'nadia@kos.id',
          keyboardType: TextInputType.emailAddress,
          error: vm.error('email'),
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        metaText('Kami kirim tautan ke email ini.'),
        gap(20),
        NeuButton('Kirim tautan', onTap: () {
          vm.requestPasswordReset();
          if (vm.error('email').isEmpty) Navigator.of(c).pushNamed('Tautan terkirim');
        }),
        NeuLink('Kembali ke masuk', onTap: () => Navigator.of(c).pushNamed('Masuk')),
      ];
    },
  ),
  'Tautan terkirim': ScreenSpec(
    overlay: OverlayKind.toast,
    body: (c) => [ToastPill(message: AppScope.of(c).toast.isEmpty ? 'Tautan reset dikirim ke emailmu.' : AppScope.of(c).toast)],
  ),
  'Dapur masih kosong': ScreenSpec(
    body: (c) => [
      gap(80),
      Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
      gap(70),
      const Center(child: Text('Dapur masih kosong.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
      gap(16),
      const Center(
        child: Text(
          'Tambahkan beberapa bahan. Setelah itu kami carikan resep yang bisa langsung dimasak.',
          textAlign: TextAlign.center,
          style: AppTheme.sub,
        ),
      ),
      gap(110),
      NeuButton('Tambah bahan pertama', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      NeuLink('Nanti saja', onTap: () => Navigator.of(c).pushNamed('Stok kosong')),
    ],
  ),
};
