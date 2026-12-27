import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final viewHeight = MediaQuery.sizeOf(c).height - 76;
      if (AppScope.of(c).authInitializing) {
        return ScreenShell(
          wallpaper: 'assets/images/splash_wallpaper.jpg',
          children: [SizedBox(height: viewHeight, child: const Center(child: CircularProgressIndicator()))],
        );
      }
      final topGap = (viewHeight * 0.56).clamp(60.0, 478.0);
      final midGap = (viewHeight * 0.08).clamp(20.0, 65.0);
      return ScreenShell(
        wallpaper: 'assets/images/splash_wallpaper.jpg',
        children: [
          gap(topGap),
          const Center(
            child: Text(
              'Dapur Kos',
              style: TextStyle(fontFamily: 'Georgia', fontSize: 26, color: cInk),
            ),
          ),
          gap(8),
          const Center(child: Text('Masak dari yang kamu punya.', style: AppTheme.sub)),
          gap(midGap),
          NeuButton(
            'Mulai',
            height: 56,
            textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: cOnAccent),
            onTap: () => Navigator.of(c).pushNamed('Masuk'),
          ),
          gap(12),
          NeuLink('Sudah punya akun? Masuk', onTap: () => Navigator.of(c).pushNamed('Masuk'), color: cFaint),
          gap(24),
        ],
      );
  }
}


class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final showPw = _d(c, 'showPassword', 'false') == 'true';
    return ScreenShell(
      title: 'Masuk',
      back: true,
      children: [
        const DisplayTitle('Selamat datang', highlight: 'kembali.'),
        gap(24),
        FormBox(
          label: 'Email',
          hint: 'name@example.com',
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
          trailing: Icon(showPw ? Icons.visibility : Icons.visibility_outlined, size: 20, color: cInk),
          onTrailingTap: () => vm.setDraft('showPassword', showPw ? 'false' : 'true'),
        ),
        gap(4),
        NeuLink('Lupa kata sandi?', align: TextAlign.left, onTap: () => Navigator.of(c).pushNamed('Lupa kata sandi')),
        gap(12),
        if (vm.error('auth').isNotEmpty) ...[gap(10), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],
        NeuButton(
          vm.authBusy ? 'Memproses...' : 'Masuk',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.login() && c.mounted) {
                    Navigator.of(c).pushNamedAndRemoveUntil(vm.authDestination, (_) => false);
                  }
                },
        ),
        gap(14),
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0x182B2620))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: metaText('atau', size: 12)),
            const Expanded(child: Divider(color: Color(0x182B2620))),
          ],
        ),
        gap(14),
        NeuButton(
          'Masuk dengan Google',
          primary: false,
          onTap: vm.authBusy
              ? null
              : () async {
                  await vm.startGoogleSignIn();
                },
        ),
        gap(20),
        NeuLink('Belum punya akun? Daftar sekarang', onTap: () => Navigator.of(c).pushNamed('Daftar')),],
    );
  }
}


class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final agreed = _d(c, 'agree', 'false') == 'true';
    return ScreenShell(
      title: 'Daftar',
      back: true,
      children: [
        const DisplayTitle('Mulai dari', highlight: 'dapurmu.'),
        gap(24),
        FormBox(label: 'Nama', hint: 'Masukkan namamu...', onChanged: (v) => vm.setDraft('name', v)),
        gap(10),
        FormBox(
          label: 'Email',
          hint: 'name@example.com',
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
        gap(18),
        if (vm.error('auth').isNotEmpty) ...[gap(10), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],
        NeuButton(
          vm.authBusy ? 'Memproses...' : 'Buat akun',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.register() && c.mounted) {
                    Navigator.of(c).pushNamedAndRemoveUntil(vm.authDestination, (_) => false);
                  }
                },
        ),
        gap(10),
        NeuButton(
          'Daftar dengan Google',
          primary: false,
          onTap: vm.authBusy
              ? null
              : () async {
                  await vm.startGoogleSignIn();
                },
        ),
        NeuLink('Sudah punya akun? Masuk', onTap: () => Navigator.of(c).pushNamed('Masuk')),],
    );
  }
}


class LoginEmailNotFoundScreen extends StatelessWidget {
  const LoginEmailNotFoundScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Masuk',
      back: true,
      children: [
        const DisplayTitle('Selamat datang', highlight: 'kembali.'),
        gap(24),
        FormBox(
          label: 'Email',
          hint: 'name@example.com',
          error: 'Email ini belum terdaftar.',
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        const FormBox(label: 'Kata sandi', hint: '••••••••', obscure: true),
        gap(14),
        const SoftBanner('Coba daftar dengan email ini, atau periksa lagi ejaannya.', kind: SoftBannerKind.danger),
        gap(14),
        NeuButton('Daftar sekarang', onTap: () => Navigator.of(c).pushNamed('Daftar')),
        gap(10),
        NeuButton('Coba lagi', primary: false, onTap: () => Navigator.of(c).pop()),],
    );
  }
}


class RegisterEmailTakenScreen extends StatelessWidget {
  const RegisterEmailTakenScreen({super.key});

  @override
  Widget build(BuildContext c) => ScreenShell(
      title: 'Daftar',
      back: true,
      children: [
      const DisplayTitle('Mulai dari', highlight: 'dapurmu.'),
      gap(36),
      const FormBox(label: 'Email', hint: 'name@example.com', error: 'Email ini sudah terdaftar.'),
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
  );
}


class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Lupa kata sandi',
      back: true,
      children: [
        gap(12),
        const DisplayTitle('Reset', highlight: 'kata sandi.'),
        gap(36),
        FormBox(
          label: 'Email',
          hint: 'name@example.com',
          keyboardType: TextInputType.emailAddress,
          error: vm.error('email'),
          onChanged: (v) => vm.setDraft('email', v),
        ),
        gap(10),
        metaText('Kami kirim tautan ke email ini.'),
        gap(20),
        if (vm.error('auth').isNotEmpty) ...[gap(10), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],
        NeuButton(
          vm.authBusy ? 'Mengirim...' : 'Kirim tautan',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.requestPasswordReset() && c.mounted) Navigator.of(c).pushNamed('Tautan terkirim');
                },
        ),
        NeuLink('Kembali ke masuk', onTap: () => Navigator.of(c).pushNamed('Masuk')),],
    );
  }
}


class ResetLinkSentScreen extends StatelessWidget {
  const ResetLinkSentScreen({super.key});

  @override
  Widget build(BuildContext c) => ScreenShell(
      title: 'Periksa email',
      back: true,
      children: [
      const DisplayTitle('Cek', highlight: 'emailmu.'),
      gap(18),
      metaText(
        AppScope.of(c).toast.isEmpty ? 'Jika email terdaftar, tautan reset akan dikirim.' : AppScope.of(c).toast,
      ),
      gap(20),
      NeuButton('Kembali ke masuk', onTap: () => Navigator.of(c).pushNamedAndRemoveUntil('Masuk', (_) => false)),
    ],
  );
}


class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Verifikasi email',
      back: true,
      children: [
        const DisplayTitle('Cek email', highlight: 'kamu.'),
        gap(24),
        metaText('Masukkan kode 6 digit yang kami kirim ke ${vm.draft('email')}.'),
        gap(14),
        FormBox(
          label: 'Kode verifikasi',
          keyboardType: TextInputType.number,
          onChanged: (v) => vm.setDraft('otp', v),
          error: vm.error('otp'),
        ),
        gap(14),
        if (vm.error('auth').isNotEmpty) SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger),
        NeuButton(
          vm.authBusy ? 'Memeriksa...' : 'Verifikasi',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.verifyEmailOtp() && c.mounted) {
                    Navigator.of(c).pushNamedAndRemoveUntil(vm.authDestination, (_) => false);
                  }
                },
        ),
        NeuLink(
          'Kirim ulang kode',
          onTap: vm.authBusy
              ? null
              : () async {
                  await vm.requestEmailVerificationOtp();
                },
        ),],
    );
  }
}


class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Atur ulang kata sandi',
      back: true,
      children: [
        const DisplayTitle('Kata sandi', highlight: 'baru.'),
        gap(24),
        FormBox(
          label: 'Kata sandi baru',
          obscure: true,
          error: vm.error('password'),
          onChanged: (v) => vm.setDraft('password', v),
        ),
        gap(12),
        FormBox(
          label: 'Ulangi kata sandi',
          obscure: true,
          error: vm.error('confirm'),
          onChanged: (v) => vm.setDraft('confirm', v),
        ),
        gap(14),
        if (vm.error('auth').isNotEmpty) SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger),
        NeuButton(
          vm.authBusy ? 'Menyimpan...' : 'Simpan kata sandi',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.resetPassword() && c.mounted) {
                    Navigator.of(c).pushNamedAndRemoveUntil('Masuk', (_) => false);
                  }
                },
        ),],
    );
  }
}


class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Ubah kata sandi',
      back: true,
      children: [
        const DisplayTitle('Keamanan', highlight: 'akun.'),
        gap(24),
        FormBox(
          label: 'Kata sandi saat ini',
          obscure: true,
          error: vm.error('currentPassword'),
          onChanged: (v) => vm.setDraft('currentPassword', v),
        ),
        gap(12),
        FormBox(
          label: 'Kata sandi baru',
          obscure: true,
          error: vm.error('newPassword'),
          onChanged: (v) => vm.setDraft('newPassword', v),
        ),
        gap(12),
        FormBox(
          label: 'Ulangi kata sandi baru',
          obscure: true,
          error: vm.error('confirm'),
          onChanged: (v) => vm.setDraft('confirm', v),
        ),
        gap(14),
        if (vm.error('auth').isNotEmpty) SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger),
        NeuButton(
          vm.authBusy ? 'Menyimpan...' : 'Ubah kata sandi',
          onTap: vm.authBusy
              ? null
              : () async {
                  if (await vm.changePassword() && c.mounted) Navigator.of(c).pushNamed('Akun & keamanan');
                },
        ),],
    );
  }
}


class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final user = vm.currentUser;
    return ScreenShell(
      title: 'Akun & keamanan',
      back: true,
      children: [
        const DisplayTitle('Akun', highlight: '& keamanan.'),
        gap(16),
        metaText(user?.email ?? ''),
        gap(8),
        SoftBanner(user?.emailVerified == true ? 'Email terverifikasi.' : 'Email belum terverifikasi.'),
        gap(12),
        if (user?.emailVerified != true)
          NeuLink(
            'Kirim kode verifikasi',
            onTap: vm.authBusy
                ? null
                : () async {
                    vm.setDraft('email', user?.email ?? '');
                    if (await vm.requestEmailVerificationOtp() && c.mounted) {
                      Navigator.of(c).pushNamed('Verifikasi email');
                    }
                  },
          ),
        NeuButton('Ubah kata sandi', primary: false, onTap: () => Navigator.of(c).pushNamed('Ubah kata sandi')),
        NeuButton(
          'Perangkat & sesi',
          primary: false,
          onTap: () {
            vm.loadSessions();
            Navigator.of(c).pushNamed('Perangkat & sesi');
          },
        ),
        if (vm.error('auth').isNotEmpty) ...[gap(10), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],],
    );
  }
}


class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Perangkat & sesi',
      back: true,
      children: [
        const DisplayTitle('Sesi', highlight: 'aktif.'),
        gap(16),
        if (vm.error('auth').isNotEmpty) SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger),
        if (vm.sessionsList.isEmpty && vm.authBusy) const Center(child: CircularProgressIndicator()),
        ...vm.sessionsList.map(
          (session) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SoftBanner(
                  '${session.userAgent ?? 'Perangkat'}${session.id == vm.currentSessionId ? ' · Perangkat ini' : ''}\nAktif sampai ${session.expiresAt.toLocal()}',
                ),
                NeuLink(
                  'Cabut sesi ini',
                  align: TextAlign.left,
                  onTap: vm.authBusy
                      ? null
                      : () async {
                          await vm.revokeSession(session.id);
                          if (!vm.loggedIn && c.mounted) Navigator.of(c).pushNamedAndRemoveUntil('Masuk', (_) => false);
                        },
                ),
              ],
            ),
          ),
        ),
        if (vm.sessionsList.isEmpty && !vm.authBusy) metaText('Tidak ada sesi aktif.'),
        NeuButton(
          'Keluar dari semua perangkat',
          dangerText: true,
          primary: false,
          onTap: vm.authBusy
              ? null
              : () async {
                  await vm.logout(allSessions: true);
                  if (c.mounted) Navigator.of(c).pushNamedAndRemoveUntil('Masuk', (_) => false);
                },
        ),],
    );
  }
}
