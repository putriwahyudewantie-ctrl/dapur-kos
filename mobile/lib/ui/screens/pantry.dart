import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

List<Widget> _pantryCards(BuildContext context) => AppScope.of(context)
    .pantry
    .map((p) => cardBlock(p.name, '${p.amountLabel} · ${p.status}', 'Detail bahan'))
    .toList();

List<Widget> _outOfStockCards(BuildContext context) => AppScope.of(context)
    .outOfStock
    .map((p) => cardBlock(p.name, '${p.amountLabel} · tidak ada resep lain', 'Tambah bahan'))
    .toList();

final Map<String, ScreenSpec> pantryScreens = {
  'Stok': ScreenSpec(
    'Stok dapur.',
    header: 'Dapur Kos',
    tabs: true,
    tab: 'Dapur',
    blocks: [
      (c) => textBlock('7 bahan tersimpan · 3 segera dipakai', size: 12.5),
      (c) => fieldBlock('Cari bahan di stok', ''),
      (c) => chipsBlock([
        (label: 'Semua', route: 'Stok'),
        (label: 'Segera', route: 'Stok — segera dipakai'),
        (label: 'Habis', route: 'Stok — habis'),
        (label: 'Pribadi', route: 'Stok — cari bahan'),
      ]),
      (c) => bannerBlock('3 bahan perlu dipakai dulu · Mendekati perkiraan kedaluwarsa'),
      (c) => Column(children: _pantryCards(c)),
      (c) => buttonBlock('Tambah bahan', 'Tambah bahan'),
    ],
  ),
  'Stok kosong': ScreenSpec(
    'Belum ada',
    highlight: 'stok.',
    header: 'Dapur Kos',
    tabs: true,
    tab: 'Dapur',
    blocks: [
      (c) => buttonBlock('Tambah bahan', 'Tambah bahan'),
      (c) => linkBlock('Lihat semua resep', 'Resep'),
    ],
  ),
  'Stok — segera dipakai': ScreenSpec(
    'Segera',
    highlight: 'dipakai.',
    back: 'Stok',
    blocks: [
      (c) => chipsBlock([
        (label: 'Semua', route: 'Stok'),
        (label: 'Segera', route: 'Stok — segera dipakai'),
        (label: 'Habis', route: 'Stok — habis'),
        (label: 'Pribadi', route: 'Stok — cari bahan'),
      ]),
      (c) => bannerBlock('Perkiraan, bukan tanggal pasti. Cek label kemasan bila ada.'),
      (c) => cardBlock('Ayam', '2 potong · 1 hari', 'Detail bahan'),
      (c) => cardBlock('Tomat', '3 buah · 2 hari', 'Detail bahan'),
      (c) => cardBlock('Tahu', '3 potong · 2 hari', 'Detail bahan'),
      (c) => cardBlock('Bayam', '1 iket · 3 hari', 'Detail bahan'),
    ],
  ),
  'Stok — cari bahan': ScreenSpec(
    'Cari bahan',
    back: 'Stok',
    blocks: [
      (c) => fieldBlock('Pencarian', 'tom'),
      (c) => chipsBlock([
        (label: 'Di stok', route: 'Stok'),
        (label: 'Resep', route: 'Rekomendasi'),
      ]),
      (c) => cardBlock('Tomat', '3 buah · Segera 2 hari', 'Detail bahan'),
      (c) => cardBlock('Tomat merah', 'Alias → Tomat', 'Detail bahan'),
      (c) => bannerBlock('Nama yang berbeda tetap dikenali sebagai satu bahan.'),
      (c) => buttonBlock('Tambah baru', 'Tambah bahan'),
    ],
  ),
  'Stok — habis': ScreenSpec(
    'Bahan',
    highlight: 'habis.',
    back: 'Stok',
    blocks: [
      (c) => textBlock('2 bahan sudah habis', size: 12.5),
      (c) => Column(children: _outOfStockCards(c)),
      (c) => buttonBlock('Tambah bahan', 'Tambah bahan'),
    ],
  ),
  'Detail bahan': ScreenSpec(
    'Tomat',
    back: 'Stok',
    blocks: [
      (c) => tableBlock(['Yang kamu input', 'Perkiraan berat'], [['3 buah', '≈ 300 g']]),
      (c) => bannerBlock('Berat hanya perkiraan. Cukup pakai satuan yang kamu lihat di dapur, seperti 1 iket atau 1 buah.'),
      (c) => cardBlock('Tanggal', 'Beli 21 Des 2026 (kemarin) · Perkiraan habis 26 Des 2026', 'Ubah bahan'),
      (c) => textBlock('Perkiraan · 2 hari lagi', size: 11.5, color: cMuted),
      (c) => cardBlock('Dipakai 3 resep', 'Lihat rekomendasi', 'Rekomendasi'),
      (c) => buttonBlock('Ubah', 'Ubah bahan', primary: false),
      (c) => buttonBlock('Hapus', 'Hapus bahan', primary: false),
    ],
  ),
  'Tambah bahan': ScreenSpec(
    'Tambah bahan',
    blocks: [
      (c) => fieldBlock('Cari resep', ''),
      (c) => textBlock('✓ Tomat   ✓ Telur   ✓ Bayam'),
      (c) => fieldBlock('Jumlah', '3'),
      (c) => segmentedBlock(['buah', 'gram?'], 'buah', 'Tambah bahan'),
      (c) => textBlock('Opsional: 3 buah ≈ 300 g (perkiraan)', size: 11.5),
      (c) => textBlock('Tanggal beli', size: 12, bold: true, color: cInk),
      (c) => segmentedBlock(['Hari ini', 'Kemarin', 'Pilih tanggal'], 'Kemarin', 'Tambah bahan'),
      (c) => bannerBlock('Pakai satuan yang kamu lihat di dapur. Berat hanya perkiraan untuk menghitung.'),
      (c) => textBlock('Perkiraan habis 26 Des 2026 · perkiraan', size: 12),
      (c) => buttonBlock('Simpan ke stok', 'Stok tersimpan', action: () {
            final vm = AppScope.of(c);
            vm.addPantryItem('Bahan baru', 1, 'buah');
            Navigator.of(c).pushNamed('Stok tersimpan');
          }),
      (c) => linkBlock('Bahan tidak ditemukan?', 'Tambah bahan pribadi'),
    ],
  ),
  'Tambah bahan pribadi': ScreenSpec(
    'Tambah bahan pribadi',
    blocks: [
      (c) => fieldBlock('Nama bahan', 'Saus sambal botolan'),
      (c) => fieldBlock('Jumlah', '1 botol'),
      (c) => bannerBlock('Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.', danger: true),
      (c) => buttonBlock('Simpan', 'Stok tersimpan'),
      (c) => linkBlock('Kembali ke daftar bahan', 'Tambah bahan'),
    ],
  ),
  'Ubah bahan': ScreenSpec(
    'Ubah Tomat',
    blocks: [
      (c) => fieldBlock('Jumlah', '3'),
      (c) => segmentedBlock(['buah', 'gram?'], 'buah', 'Ubah bahan'),
      (c) => fieldBlock('Tanggal beli', '21 Des 2026'),
      (c) => fieldBlock('Tanggal pasti (opsional)', '—'),
      (c) => bannerBlock('Perubahan tidak menghapus riwayat masak. Nilai asli tetap ditampilkan.'),
      (c) => buttonBlock('Simpan perubahan', 'Stok tersimpan'),
    ],
  ),
  'Hapus bahan': ScreenSpec(
    'Hapus Tomat dari stok?',
    lead: 'Bahan ini dipakai 3 resep. Rencana yang sudah dibuat tidak berubah.',
    blocks: [
      (c) => buttonBlock('Batal', 'Detail bahan', primary: false),
      (c) => buttonBlock('Hapus', 'Stok', primary: false, action: () {
            AppScope.of(c).deletePantryItem('Tomat');
            Navigator.of(c).pushNamed('Stok');
          }),
    ],
  ),
  'Stok tersimpan': ScreenSpec(
    'Stok tersimpan',
    blocks: [(c) => bannerBlock('Stok tersimpan · Tomat 3 buah')],
  ),
};
