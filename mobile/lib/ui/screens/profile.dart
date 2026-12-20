import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

List<Widget> _historyCards(BuildContext context) => AppScope.of(context)
    .cookedLogs
    .map(
      (log) => cardBlock(
        log.undone ? '${log.recipeName} (dibatalkan)' : log.recipeName,
        '${log.date} · ${log.detail}',
        'Batalkan catatan',
      ),
    )
    .toList();

final Map<String, ScreenSpec> profileScreens = {
  'Profil': ScreenSpec(
    'Profil',
    header: 'Profil',
    tabs: true,
    tab: 'Profil',
    blocks: [
      (c) => Builder(
            builder: (context) {
              final p = AppScope.of(context).profile;
              return cardBlock(p.name, p.email, 'Ubah profil');
            },
          ),
      (c) => cardBlock('Stok & satuan', 'Normalisasi dan perkiraan', 'Tentang normalisasi & perkiraan'),
      (c) => cardBlock('Tentang normalisasi & perkiraan', 'Angka yang jujur', 'Tentang normalisasi & perkiraan'),
      (c) => cardBlock('Riwayat masak', 'Catatan pemotongan stok', 'Riwayat masak'),
      (c) => cardBlock('Akun & keamanan', 'Nama, email, kata sandi', 'Ubah profil'),
      (c) => cardBlock('Ubah profil', 'Nama dan email', 'Ubah profil'),
      (c) => Builder(
            builder: (context) {
              final r = AppScope.of(context).reminder;
              return cardBlock(
                'Pengingat kedaluwarsa',
                '${r.active ? 'Aktif' : 'Nonaktif'} · ${r.time}',
                'Pengingat kedaluwarsa',
              );
            },
          ),
      (c) => buttonBlock('Keluar', 'Keluar', primary: false, action: () {
            AppScope.of(c).logout();
            Navigator.of(c).pushNamed('Keluar');
          }),
    ],
  ),
  'Ubah profil': ScreenSpec(
    'Ubah',
    highlight: 'profil.',
    back: 'Profil',
    blocks: [
      (c) => fieldBlock('Nama', AppScope.of(c).profile.name),
      (c) => fieldBlock('Email', AppScope.of(c).profile.email),
      (c) => buttonBlock('Simpan perubahan', 'Profil', action: () {
            final vm = AppScope.of(c);
            vm.updateProfile(name: vm.profile.name, email: vm.profile.email);
            Navigator.of(c).pushNamed('Profil');
          }),
    ],
  ),
  'Pengingat kedaluwarsa': ScreenSpec(
    'Pengingat',
    highlight: 'kedaluwarsa.',
    back: 'Profil',
    blocks: [
      (c) => Builder(
            builder: (context) {
              final r = AppScope.of(context).reminder;
              return segmentedBlock(
                ['Aktif', 'Nonaktif'],
                r.active ? 'Aktif' : 'Nonaktif',
                'Pengingat kedaluwarsa',
              );
            },
          ),
      (c) => Builder(builder: (context) => fieldBlock('Jam pengingat', AppScope.of(context).reminder.time)),
      (c) => bannerBlock('Kami mengingatkan bahan yang mendekati perkiraan kedaluwarsa.'),
      (c) => buttonBlock('Simpan', 'Profil', action: () {
            AppScope.of(c).setReminder(active: true, time: '08.00');
            Navigator.of(c).pushNamed('Profil');
          }),
    ],
  ),
  'Tentang normalisasi & perkiraan': ScreenSpec(
    'Angka yang',
    highlight: 'jujur.',
    back: 'Profil',
    blocks: [
      (c) => textBlock('Normalisasi', size: 16, serif: true, color: cInk),
      (c) => textBlock('3 buah tomat = 300 g. Tabel konversi yang sama dipakai stok, resep, dan planner.'),
      (c) => textBlock('Perkiraan kedaluwarsa', size: 16, serif: true, color: cInk),
      (c) => textBlock('Ini perkiraan. Tanggal pasti dari label kemasan bisa meng-overwrite.'),
      (c) => buttonBlock('Mengerti', 'Profil', primary: false),
    ],
  ),
  'Riwayat masak': ScreenSpec(
    'Riwayat',
    highlight: 'masak.',
    back: 'Profil',
    blocks: [
      (c) => textBlock('Stok dipotong sekali untuk setiap pencatatan.', size: 12.5),
      (c) => Column(children: _historyCards(c)),
      (c) => bannerBlock('Menandai lagi tidak memotong stok dua kali.'),
      (c) => buttonBlock('Kembali ke profil', 'Profil', primary: false),
    ],
  ),
  'Keluar': ScreenSpec(
    'Keluar dari akun?',
    lead: 'Stok dan rencana tetap tersimpan. Kamu bisa masuk lagi kapan saja.',
    blocks: [
      (c) => buttonBlock('Batal', 'Profil', primary: false),
      (c) => buttonBlock('Keluar', 'Splash', primary: false),
    ],
  ),
};
