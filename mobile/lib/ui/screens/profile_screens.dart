import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../overlays/planner_overlays.dart';
import '../overlays/popups.dart';
import '../overlays/profile_overlays.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

Future<void> showEditProfilePopup(BuildContext c) => showBottomDrawer(
      c,
      title: 'Ubah profil',
      children: [
        ListenableBuilder(
          listenable: AppScope.of(c),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _editProfileFields(c),
          ),
        ),
      ],
    );

List<Widget> _editProfileFields(BuildContext c) {
  final vm = AppScope.of(c);
  final nameVal = _d(c, 'profileName', vm.displayName);
  final emailVal = _d(c, 'profileEmail', vm.displayEmail);
  return [
    FormBox(
      label: 'Nama',
      value: nameVal,
      error: vm.error('name'),
      onChanged: (v) => vm.setDraft('profileName', v),
    ),
    gap(14),
    FormBox(
      label: 'Email',
      value: emailVal,
      keyboardType: TextInputType.emailAddress,
      error: vm.error('email'),
      onChanged: (v) => vm.setDraft('profileEmail', v),
    ),
    gap(22),
    if (vm.error('auth').isNotEmpty) ...[gap(10), SoftBanner(vm.error('auth'), kind: SoftBannerKind.danger)],
    NeuButton(
      'Simpan perubahan',
      onTap: vm.authBusy
          ? null
          : () async {
              final emailChanged = emailVal.trim().toLowerCase() != vm.displayEmail.toLowerCase();
              if (await vm.updateProfile(nameOverride: nameVal, emailOverride: emailVal) && c.mounted) {
                Navigator.of(c).pop();
                if (emailChanged && vm.currentUser?.emailVerified != true) {
                  showAppPopup(
                    c,
                    builder: (_) => ConfirmDialog(
                      title: 'Verifikasi email baru?',
                      body: 'Kode verifikasi sudah dikirim ke ${vm.displayEmail}. Buka layar verifikasi sekarang atau nanti dari Akun & keamanan.',
                      secondary: 'Nanti',
                      primary: 'Verifikasi',
                      onPrimary: () {
                        Navigator.of(c).pop();
                        Navigator.of(c).pushNamed('Verifikasi email');
                      },
                    ),
                  );
                }
              }
            },
    ),
  ];
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final displayName = vm.displayName;
    final displayEmail = vm.displayEmail;
    final initial = displayName.isEmpty ? '?' : displayName[0].toUpperCase();
    return ScreenShell(
      title: 'Profil',
      wordmark: false,
      tabs: true,
      activeTab: 'Profil',
      chef: false,
      children: [
        GestureDetector(
          onTap: () => showEditProfilePopup(c),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: neuDecoration(radius: radiusCard, strong: true),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: cAccent, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(fontFamily: 'Georgia', fontSize: 24, color: cOnAccent),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: AppTheme.header.copyWith(fontSize: 20)),
                      gap(2),
                      metaText(displayEmail),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 18, color: cMuted),
              ],
            ),
          ),
        ),
        gap(14),
        ProfileMenuRow(
          title: 'Riwayat masak',
          onTap: () => Navigator.of(c).pushNamed('Riwayat masak'),
        ),
        ProfileMenuRow(
          title: 'Akun & keamanan',
          onTap: () => Navigator.of(c).pushNamed('Akun & keamanan'),
        ),
        ProfileMenuRow(
          title: 'Tentang normalisasi',
          onTap: () => Navigator.of(c).pushNamed('Tentang normalisasi'),
        ),
        gap(8),
        NeuButton(
          'Keluar',
          primary: false,
          dangerText: true,
          height: 48,
          onTap: () => showLogoutPopup(c),
        ),
      ],
    );
  }
}

class AboutNormalizationScreen extends StatelessWidget {
  const AboutNormalizationScreen({super.key});

  @override
  Widget build(BuildContext c) => ScreenShell(
      title: 'Tentang normalisasi',
      back: true,
      children: [
      const DisplayTitle('Angka yang', highlight: 'jujur.'),
      gap(16),
      sectionTitle('Normalisasi'),
      gap(8),
      metaText(
        '1 iket kangkung = 100 gram, 1 sdm madu = 15 mililiter. Tabel konversi yang sama dipakai stok, resep, dan planner. Nilai asli tetap ditampilkan.',
        color: cBody,
      ),
      gap(20),
      sectionTitle('Bahan pribadi'),
      gap(8),
      metaText(
        'Bahan yang kamu input sendiri hanya terlihat oleh akunmu dan tidak menaikkan skor resep mana pun. Nama yang sama dengan katalog, seperti "madu" atau "Madu", dikenali sebagai satu bahan.',
        color: cBody,
      ),
      gap(24),
      NeuButton('Mengerti', primary: false, onTap: () => Navigator.of(c).pop()),
    ],
  );
}

class CookHistoryScreen extends StatelessWidget {
  const CookHistoryScreen({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    return ScreenShell(
      title: 'Riwayat masak',
      back: true,
      children: [
        const DisplayTitle('Riwayat', highlight: 'masak.'),
        gap(10),
        metaText('Stok dipotong sekali untuk setiap pencatatan.'),
        gap(14),
        if (vm.cookedLogs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: metaText('Belum ada riwayat masak.', color: cMuted)),
          )
        else
          ...vm.cookedLogs.map(
            (log) {
              final detail = log.items.take(2)
                  .map((i) => '${i.name} ${formatAmountUnit(i.amount, i.unit)}')
                  .join(', ');
              return HistoryRow(
                recipeName: vm.titleForRecipe(log.recipeId ?? ''),
                date: formatCookedAt(log.cookedAt),
                detail: detail.isEmpty ? '${log.servings} porsi' : '$detail · ${log.servings} porsi',
                undone: log.undone,
                onUndo: () {
                  vm.selectCookLog(log.id);
                  showUndoCookPopup(c);
                },
              );
            },
          ),
        gap(12),
        const SoftBanner('Menandai lagi tidak memotong stok dua kali.', kind: SoftBannerKind.sage),
        gap(18),
        NeuButton('Kembali ke profil', primary: false, height: 44, onTap: () => Navigator.of(c).pop()),
      ],
    );
  }
}
