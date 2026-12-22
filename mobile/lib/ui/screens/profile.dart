import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> profileScreens = {
  'Profil': ScreenSpec(
    title: 'Profil',
    wordmark: false,
    tabs: true,
    activeTab: 'Profil',
    chef: false,
    body: (c) {
      final vm = AppScope.of(c);
      final displayName = vm.displayName;
      final displayEmail = vm.displayEmail;
      final initial = displayName.isEmpty ? 'N' : displayName[0].toUpperCase();
      return [
        GestureDetector(
          onTap: () => Navigator.of(c).pushNamed('Ubah profil'),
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
              ],
            ),
          ),
        ),
        gap(14),
        ProfileMenuRow(
          title: 'Stok & satuan',
          onTap: () => Navigator.of(c).pushNamed('Tentang normalisasi & perkiraan'),
        ),
        ProfileMenuRow(
          title: 'Tentang normalisasi & perkiraan',
          onTap: () => Navigator.of(c).pushNamed('Tentang normalisasi & perkiraan'),
        ),
        ProfileMenuRow(title: 'Resep favorit', onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
        ProfileMenuRow(title: 'Riwayat masak', onTap: () => Navigator.of(c).pushNamed('Riwayat masak')),
        ProfileMenuRow(title: 'Akun & keamanan', onTap: () => Navigator.of(c).pushNamed('Akun & keamanan')),
        ProfileMenuRow(title: 'Ubah profil', onTap: () => Navigator.of(c).pushNamed('Ubah profil')),
        ProfileMenuRow(
          title: 'Pengingat kedaluwarsa',
          subtitle: '${vm.reminder.active ? 'Aktif' : 'Nonaktif'} · ${vm.reminder.time}',
          onTap: () => Navigator.of(c).pushNamed('Pengingat kedaluwarsa'),
        ),
        gap(8),
        NeuButton(
          'Keluar',
          primary: false,
          dangerText: true,
          height: 48,
          onTap: () => Navigator.of(c).pushNamed('Keluar'),
        ),
      ];
    },
  ),
  'Ubah profil': ScreenSpec(
    title: 'Ubah profil',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final nameVal = _d(c, 'profileName', vm.displayName);
      final emailVal = _d(c, 'profileEmail', vm.displayEmail);
      return [
        const DisplayTitle('Ubah', highlight: 'profil.'),
        gap(16),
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
                  if (await vm.updateProfile(nameOverride: nameVal, emailOverride: emailVal) && c.mounted) {
                    final route = vm.currentUser?.emailVerified == true ? 'Profil' : 'Verifikasi email';
                    Navigator.of(c).pushNamedAndRemoveUntil(route, (_) => false);
                  }
                },
        ),
      ];
    },
  ),
  'Pengingat kedaluwarsa': ScreenSpec(
    title: 'Pengingat kedaluwarsa',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final timeVal = _d(c, 'reminderTime', vm.reminder.time);
      return [
        const DisplayTitle('Pengingat', highlight: 'kedaluwarsa.'),
        gap(16),
        Segmented(
          options: const ['Aktif', 'Nonaktif'],
          active: vm.reminder.active ? 'Aktif' : 'Nonaktif',
          onChanged: (v) => vm.setReminder(active: v == 'Aktif'),
        ),
        gap(18),
        FormBox(label: 'Jam pengingat', value: timeVal, onChanged: (v) => vm.setDraft('reminderTime', v)),
        gap(14),
        const SoftBanner('Kami mengingatkan bahan yang mendekati perkiraan kedaluwarsa.'),
        gap(22),
        NeuButton(
          'Simpan',
          onTap: () {
            vm.setReminder(time: timeVal);
            Navigator.of(c).pushNamed('Profil');
          },
        ),
      ];
    },
  ),
  'Tentang normalisasi & perkiraan': ScreenSpec(
    title: 'Tentang normalisasi & perkiraan',
    back: true,
    body: (c) => [
      const DisplayTitle('Angka yang', highlight: 'jujur.'),
      gap(16),
      sectionTitle('Normalisasi'),
      gap(8),
      metaText(
        '3 buah tomat = 300 g. Tabel konversi yang sama dipakai stok, resep, dan planner. Nilai asli tetap ditampilkan.',
        color: cBody,
      ),
      gap(20),
      sectionTitle('Perkiraan kedaluwarsa'),
      gap(8),
      metaText(
        'Tanggal beli + shelf_life_days. Ini perkiraan. Tanggal pasti dari label kemasan bisa meng-overwrite.',
        color: cBody,
      ),
      gap(20),
      sectionTitle('Bahan pribadi'),
      gap(8),
      metaText(
        'Bahan yang kamu input sendiri hanya terlihat oleh akunmu dan tidak menaikkan skor resep mana pun.',
        color: cBody,
      ),
      gap(24),
      NeuButton('Mengerti', primary: false, onTap: () => Navigator.of(c).pop()),
    ],
  ),
  'Riwayat masak': ScreenSpec(
    title: 'Riwayat masak',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Riwayat', highlight: 'masak.'),
        gap(10),
        metaText('Stok dipotong sekali untuk setiap pencatatan.'),
        gap(14),
        ...vm.cookedLogs.map(
          (log) => HistoryRow(
            recipeName: log.recipeName,
            date: log.date,
            detail: log.detail,
            undone: log.undone,
            onUndo: () {
              vm.selectCookLog(log.id);
              Navigator.of(c).pushNamed('Batalkan catatan');
            },
          ),
        ),
        gap(12),
        const SoftBanner('Menandai lagi tidak memotong stok dua kali.', kind: SoftBannerKind.sage),
        gap(18),
        NeuButton('Kembali ke profil', primary: false, height: 44, onTap: () => Navigator.of(c).pushNamed('Profil')),
      ];
    },
  ),
  'Keluar': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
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
  ),
};
