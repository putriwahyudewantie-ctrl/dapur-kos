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
      return [
        ListRow(title: vm.profile.name, meta: vm.profile.email, icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Ubah profil')),
        gap(6),
        ListRow(title: 'Stok & satuan', meta: 'Normalisasi dan perkiraan', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Tentang normalisasi & perkiraan')),
        ListRow(title: 'Tentang normalisasi & perkiraan', meta: 'Angka yang jujur', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Tentang normalisasi & perkiraan')),
        ListRow(title: 'Resep favorit', meta: 'Menu yang kamu tandai hati', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
        ListRow(title: 'Riwayat masak', meta: 'Catatan pemotongan stok', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Riwayat masak')),
        ListRow(title: 'Akun & keamanan', meta: 'Nama, email, kata sandi', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Ubah profil')),
        ListRow(title: 'Ubah profil', meta: 'Nama dan email', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Ubah profil')),
        ListRow(
          title: 'Pengingat kedaluwarsa',
          meta: '${vm.reminder.active ? 'Aktif' : 'Nonaktif'} · ${vm.reminder.time}',
          icon: Icons.arrow_forward_ios,
          iconColor: cMuted,
          onTap: () => Navigator.of(c).pushNamed('Pengingat kedaluwarsa'),
        ),
        gap(16),
        NeuButton('Keluar', primary: false, dangerText: true, height: 44, onTap: () {
          vm.logout();
          Navigator.of(c).pushNamed('Keluar');
        }),
      ];
    },
  ),
  'Ubah profil': ScreenSpec(
    title: 'Ubah profil',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Ubah', highlight: 'profil.'),
        gap(16),
        FormBox(label: 'Nama', value: _d(c, 'name', vm.profile.name), error: vm.error('name'), onChanged: (v) => vm.setDraft('name', v)),
        gap(14),
        FormBox(label: 'Email', value: _d(c, 'email', vm.profile.email), error: vm.error('email'), onChanged: (v) => vm.setDraft('email', v)),
        gap(22),
        NeuButton('Simpan perubahan', onTap: () {
          vm.updateProfile();
          if (vm.error('name').isEmpty && vm.error('email').isEmpty) Navigator.of(c).pushNamed('Profil');
        }),
      ];
    },
  ),
  'Pengingat kedaluwarsa': ScreenSpec(
    title: 'Pengingat kedaluwarsa',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Pengingat', highlight: 'kedaluwarsa.'),
        gap(16),
        Segmented(
          options: const ['Aktif', 'Nonaktif'],
          active: vm.reminder.active ? 'Aktif' : 'Nonaktif',
          onChanged: (v) => vm.setReminder(active: v == 'Aktif'),
        ),
        gap(18),
        FormBox(label: 'Jam pengingat', value: _d(c, 'reminderTime', vm.reminder.time), onChanged: (v) => vm.setDraft('reminderTime', v)),
        gap(14),
        const SoftBanner('Kami mengingatkan bahan yang mendekati perkiraan kedaluwarsa.'),
        gap(22),
        NeuButton('Simpan', onTap: () {
          vm.setReminder(time: _d(c, 'reminderTime', vm.reminder.time));
          Navigator.of(c).pushNamed('Profil');
        }),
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
      metaText('3 buah tomat = 300 g. Tabel konversi yang sama dipakai stok, resep, dan planner.', color: cBody),
      gap(20),
      sectionTitle('Perkiraan kedaluwarsa'),
      gap(8),
      metaText('Ini perkiraan. Tanggal pasti dari label kemasan bisa meng-overwrite.', color: cBody),
      gap(20),
      sectionTitle('Bahan pribadi'),
      gap(8),
      metaText('Tidak menaikkan skor resep mana pun.', color: cBody),
      gap(24),
      NeuButton('Mengerti', primary: false, onTap: () => Navigator.of(c).pushNamed('Profil')),
    ],
  ),
  'Riwayat masak': ScreenSpec(
    title: 'Riwayat masak',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Riwayat', highlight: 'masak.'),
        gap(16),
        metaText('Stok dipotong sekali untuk setiap pencatatan.'),
        gap(14),
        ...vm.cookedLogs.map(
          (log) => ListRow(
            title: log.undone ? '${log.recipeName} (dibatalkan)' : log.recipeName,
            meta: '${log.date} · ${log.detail}',
            icon: Icons.undo,
            iconColor: cMuted,
            onTap: () => Navigator.of(c).pushNamed('Batalkan catatan'),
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
        onPrimary: () => Navigator.of(c).pushNamedAndRemoveUntil('Splash', (_) => false),
      ),
    ],
  ),
};
