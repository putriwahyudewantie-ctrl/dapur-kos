import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

final Map<String, ScreenSpec> plannerScreens = {
  'Tambah ke rencana': ScreenSpec(
    'Tambah ke rencana',
    blocks: [
      (c) => cardBlock('Telur Dadar Sayur', '2 porsi', 'Tambah ke rencana'),
      (c) => segmentedBlock(['Sen 22', 'Sel 23', 'Rab 24'], 'Sen 22', 'Tambah ke rencana'),
      (c) => textBlock('Porsi  −  2  +', align: TextAlign.center),
      (c) => bannerBlock('Stok setelah masak: Telur 4 butir · Bayam ½ iket'),
      (c) => buttonBlock('Tambahkan', 'Detail rencana', action: () {
            AppScope.of(c).savePlan();
            Navigator.of(c).pushNamed('Detail rencana');
          }),
    ],
  ),
  'Rencana': ScreenSpec(
    'Rencana',
    header: 'Rencana',
    tabs: true,
    tab: 'Rencana',
    blocks: [
      (c) => segmentedBlock(['Aktif (1)', 'Selesai (0)'], 'Aktif (1)', 'Rencana'),
      (c) => Builder(
            builder: (context) {
              final plan = AppScope.of(context).plan;
              if (plan == null) return cardBlock('Belum ada rencana.', 'Pilih 3, 5, atau 7 hari', 'Buat rencana');
              return cardBlock(
                plan.name,
                '${plan.dateRange} · ${plan.daysBuilt} dari ${plan.totalDays} hari tersusun',
                'Detail rencana',
              );
            },
          ),
      (c) => buttonBlock('Buat rencana baru', 'Buat rencana'),
      (c) => linkBlock('Lihat daftar belanja', 'Daftar belanja'),
      (c) => linkBlock('Hapus rencana', 'Hapus rencana', color: cDanger),
    ],
  ),
  'Rencana kosong': ScreenSpec(
    'Belum ada',
    highlight: 'rencana.',
    tabs: true,
    tab: 'Rencana',
    blocks: [
      (c) => buttonBlock('Buat rencana', 'Buat rencana'),
      (c) => buttonBlock('Lihat resep dulu', 'Rekomendasi', primary: false),
    ],
  ),
  'Buat rencana': ScreenSpec(
    'Berapa hari mau',
    highlight: 'direncanakan?',
    back: 'Rencana',
    blocks: [
      (c) => segmentedBlock(['3 hari', '5 hari', '7 hari'], '5 hari', 'Buat rencana'),
      (c) => bannerBlock('Planner hanya menyimulasi. Stok belum berubah.'),
      (c) => bannerBlock('Dengan stok kamu saat ini, 5 hari paling realistis.'),
      (c) => buttonBlock('Lanjut susun', 'Planner'),
      (c) => buttonBlock('Lihat daftar belanja dulu', 'Daftar belanja', primary: false),
    ],
  ),
  'Planner': ScreenSpec(
    'Rencana 5 hari',
    back: 'Buat rencana',
    blocks: [
      (c) => textBlock('22–26 Des 2026', size: 12.5),
      (c) => segmentedBlock(['Sen 22', 'Sel 23', 'Rab 24', 'Kam 25', 'Jum 26'], 'Sen 22', 'Planner'),
      (c) => Builder(
            builder: (context) => Column(
              children: AppScope.of(context).plan?.days.map(
                    (d) => cardBlock(d.day, d.menu, d.needsRestock ? 'Pratinjau — butuh restock' : 'Pilih resep'),
                  ).toList() ??
                  [],
            ),
          ),
      (c) => buttonBlock('Tambah menu', 'Pilih resep', primary: false),
      (c) => textBlock('Sisa stok: Telur 2 butir, Bayam 0 g', size: 12.5),
      (c) => buttonBlock('Pratinjau rencana', 'Pratinjau rencana'),
      (c) => buttonBlock('Simpan draf', 'Rencana', primary: false, action: () {
            AppScope.of(c).savePlan();
            Navigator.of(c).pushNamed('Rencana');
          }),
    ],
  ),
  'Pilih resep': ScreenSpec(
    'Pilih resep',
    blocks: [
      (c) => fieldBlock('Cari resep', ''),
      (c) => Column(
            children: AppScope.of(c)
                .recipes
                .map((r) => cardBlock(r.name, r.scoreLabel, 'Planner'))
                .toList(),
          ),
    ],
  ),
  'Pratinjau rencana': ScreenSpec(
    'Simulasi 5 hari.',
    back: 'Planner',
    blocks: [
      (c) => textBlock('H1 Telur 4 butir · H2 Telur 2 butir', size: 12.5),
      (c) => textBlock('H3 Kurang telur 1 butir · butuh restock', size: 12.5, color: cDanger),
      (c) => bannerBlock('1 hari tidak bisa dipenuhi stok.', danger: true),
      (c) => buttonBlock('Lihat hari yang bermasalah', 'Pratinjau — butuh restock'),
      (c) => buttonBlock('Sesuaikan rencana', 'Planner', primary: false),
      (c) => linkBlock('Simpan rencana', 'Detail rencana'),
    ],
  ),
  'Pratinjau — butuh restock': ScreenSpec(
    'Hari 3 butuh',
    highlight: 'restock.',
    back: 'Pratinjau rencana',
    blocks: [
      (c) => bannerBlock('Perkiraan konsumsi hari 3 melebihi sisa stok.', danger: true),
      (c) => tableBlock(['Bahan', 'Kebutuhan', 'Sisa', 'Kurang'], [
        ['Telur', '2 butir', '1 butir', '1 butir'],
        ['Bayam', '50 g', '0 g', '50 g'],
      ]),
      (c) => cardBlock('Menu terdampak', 'Telur Dadar Sayur · 2 porsi', 'Detail resep'),
      (c) => buttonBlock('Buat daftar belanja', 'Daftar belanja'),
      (c) => buttonBlock('Kembali ke planner', 'Planner', primary: false),
    ],
  ),
  'Rencana ditolak': ScreenSpec(
    'Rencana 30 hari',
    highlight: 'terlalu jauh.',
    blocks: [
      (c) => bannerBlock('Stok kamu hanya cukup untuk sekitar 3 hari menu ini.', danger: true),
      (c) => cardBlock('Persingkat jadi 3 hari', 'Lebih realistis', 'Planner'),
      (c) => cardBlock('Lihat daftar belanja', 'Tutup kekurangan', 'Daftar belanja'),
      (c) => buttonBlock('Ubah horizon', 'Buat rencana', primary: false),
    ],
  ),
  'Daftar belanja': ScreenSpec(
    'Daftar',
    highlight: 'belanja.',
    back: 'Rencana',
    blocks: [
      (c) => textBlock('3 bahan untuk menutup rencana 5 hari.', size: 12.5),
      (c) => cardBlock('Telur', '1 butir', 'Daftar belanja'),
      (c) => cardBlock('Bayam', '½ iket', 'Daftar belanja'),
      (c) => cardBlock('Madu', '2 sdm', 'Daftar belanja'),
      (c) => textBlock('0 dari 3 dibeli', size: 12.5),
      (c) => buttonBlock('Sudah belanja, tambah stok', 'Tambah bahan'),
      (c) => buttonBlock('Kembali ke rencana', 'Rencana', primary: false),
    ],
  ),
  'Detail rencana': ScreenSpec(
    'Rencana 5 hari',
    header: 'Rencana 5 hari',
    back: 'Rencana',
    blocks: [
      (c) => textBlock(AppScope.of(c).plan?.dateRange ?? '22–26 Des 2026', size: 12.5),
      (c) => bannerBlock('3 dari 5 hari tersusun · 1 hari butuh restock', danger: true),
      (c) => cardBlock('Senin 22', 'Telur Dadar Sayur + Tumis Tahu', 'Detail resep'),
      (c) => cardBlock('Rabu 24', 'Butuh restock', 'Pratinjau — butuh restock'),
      (c) => cardBlock('Telur Dadar Sayur', '2 porsi', 'Sudah dimasak'),
      (c) => buttonBlock('Tandai sudah dimasak', 'Sudah dimasak'),
      (c) => buttonBlock('Sudah ditandai', 'Sudah ditandai', primary: false),
      (c) => buttonBlock('Selesai masak & keluar', 'Sudah dimasak', primary: false),
      (c) => linkBlock('Ubah rencana', 'Ubah rencana'),
    ],
  ),
  'Ubah rencana': ScreenSpec(
    'Ubah rencana',
    blocks: [
      (c) => fieldBlock('Nama rencana', AppScope.of(c).plan?.name ?? 'Rencana 5 hari'),
      (c) => fieldBlock('Hari yang disusun', 'Sen 22 – Jum 26 Des 2026'),
      (c) => fieldBlock('Menu per hari', '3 dari 5 hari tersusun'),
      (c) => bannerBlock('Perubahan rencana dihitung ulang dari sisa stok harian.'),
      (c) => buttonBlock('Buka planner', 'Planner', primary: false),
      (c) => buttonBlock('Simpan perubahan', 'Detail rencana'),
    ],
  ),
  'Hapus rencana': ScreenSpec(
    'Hapus rencana ini?',
    lead: 'Rencana dihapus. Stok dan riwayat masak tetap tersimpan.',
    blocks: [
      (c) => buttonBlock('Batal', 'Rencana', primary: false),
      (c) => buttonBlock('Hapus', 'Rencana kosong', primary: false, action: () {
            AppScope.of(c).deletePlan();
            Navigator.of(c).pushNamed('Rencana kosong');
          }),
    ],
  ),
  'Sudah dimasak': ScreenSpec(
    'Tandai sudah dimasak?',
    lead: 'Telur Dadar Sayur · 2 porsi',
    blocks: [
      (c) => bannerBlock('Telur 2 butir · Bayam ½ iket · Wortel 1 buah'),
      (c) => textBlock('Stok dipotong sekali untuk pencatatan ini.', size: 12),
      (c) => buttonBlock('Batal', 'Detail rencana', primary: false),
      (c) => buttonBlock('Tandai & potong', 'Stok setelah masak', action: () {
            AppScope.of(c).markCooked();
            Navigator.of(c).pushNamed('Stok setelah masak');
          }),
    ],
  ),
  'Stok setelah masak': ScreenSpec(
    'Stok setelah',
    highlight: 'masak.',
    back: 'Detail rencana',
    blocks: [
      (c) => tableBlock(['Bahan', 'Sebelum', 'Sesudah'], [
        ['Telur', '6 butir', '4 butir'],
        ['Bayam', '1 iket', '½ iket'],
        ['Tahu', '3 potong', '2 potong'],
      ]),
      (c) => bannerBlock('Dipotong sekali. Menandai lagi tidak memotong dua kali.'),
      (c) => buttonBlock('Lihat stok', 'Stok'),
      (c) => buttonBlock('Lihat rencana', 'Detail rencana', primary: false),
    ],
  ),
  'Sudah ditandai': ScreenSpec(
    'Menu ini sudah ditandai.',
    lead: 'Stok tidak dipotong dua kali. Pencatatan tersimpan di riwayat masak.',
    blocks: [
      (c) => buttonBlock('Mengerti', 'Detail rencana', primary: false),
      (c) => buttonBlock('Lihat riwayat', 'Riwayat masak'),
    ],
  ),
  'Batalkan catatan': ScreenSpec(
    'Batalkan catatan?',
    lead: 'Stok yang sudah dipotong akan dikembalikan sekali ini.',
    blocks: [
      (c) => buttonBlock('Batal', 'Riwayat masak', primary: false),
      (c) => buttonBlock('Batalkan', 'Riwayat masak', primary: false, action: () {
            AppScope.of(c).undoCook('1');
            Navigator.of(c).pushNamed('Riwayat masak');
          }),
    ],
  ),
};
