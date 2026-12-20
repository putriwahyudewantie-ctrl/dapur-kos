import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

final Map<String, ScreenSpec> recipeScreens = {
  'Resep': ScreenSpec(
    'Resep untuk',
    highlight: 'kamu.',
    header: 'Dapur Kos',
    tabs: true,
    tab: 'Resep',
    blocks: [
      (c) => fieldBlock('Cari resep', ''),
      (c) => cardBlock('Pancake Pisang Madu', '3 porsi', 'Detail resep — kurang satu bahan'),
      (c) => chipsBlock([
        (label: 'Sarapan', route: 'Resep — cari'),
        (label: 'Makan siang', route: 'Resep — cari'),
        (label: 'Makan malam', route: 'Resep — cari'),
        (label: 'Dessert', route: 'Resep — cari'),
      ]),
      (c) => textBlock('Resep populer', size: 16, serif: true, color: cInk),
      (c) => Column(
            children: AppScope.of(c)
                .recipes
                .take(2)
                .map((r) => cardBlock(r.name, r.scoreLabel, 'Detail resep'))
                .toList(),
          ),
      (c) => linkBlock('Lihat semua ›', 'Resep — cari'),
    ],
  ),
  'Rekomendasi': ScreenSpec(
    'Masak dari yang',
    highlight: 'punya.',
    back: 'Stok',
    blocks: [
      (c) => bannerBlock('5 dari 5 bahan ada di stok'),
      (c) => bannerBlock('Bayam segera dipakai — resep ini naik peringkat.'),
      (c) => Column(
            children: AppScope.of(c)
                .recipes
                .map(
                  (r) => cardBlock(
                    r.name,
                    r.scoreLabel,
                    r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan',
                  ),
                )
                .toList(),
          ),
      (c) => linkBlock('Lihat semua resep', 'Resep'),
    ],
  ),
  'Rekomendasi kosong': ScreenSpec(
    'Belum ada resep',
    highlight: 'cocok.',
    back: 'Stok',
    blocks: [
      (c) => textBlock('Tambah dua bahan lagi untuk membuka enam resep.'),
      (c) => bannerBlock('Bahan yang sering dipakai: telur, bawang, garam'),
      (c) => buttonBlock('Tambah bahan', 'Tambah bahan'),
      (c) => buttonBlock('Lihat semua resep', 'Resep', primary: false),
    ],
  ),
  'Resep — cari': ScreenSpec(
    'Cari resep',
    back: 'Resep',
    blocks: [
      (c) => fieldBlock('Pencarian', 'pisang'),
      (c) => chipsBlock([
        (label: 'Semua', route: 'Resep'),
        (label: 'Sarapan', route: 'Resep'),
      ]),
      (c) => cardBlock('Pancake Pisang Madu', '4 dari 6 bahan', 'Detail resep — kurang satu bahan'),
      (c) => cardBlock('Pisang Goreng', '3 dari 4 bahan', 'Detail resep'),
      (c) => linkBlock('Batal', 'Resep'),
    ],
  ),
  'Detail resep': ScreenSpec(
    'Telur Dadar Sayur',
    back: 'Rekomendasi',
    blocks: [
      (c) => bannerBlock('5 dari 5 bahan ada di stok'),
      (c) => segmentedBlock(['Ada di stok (5)', 'Perlu beli (0)'], 'Ada di stok (5)', 'Detail resep'),
      (c) => Builder(
            builder: (context) {
              final recipe = AppScope.of(context).recipes.first;
              return tableBlock(
                ['Bahan', 'Takaran'],
                recipe.ingredients.map((i) => [i.name, i.amount]).toList(),
              );
            },
          ),
      (c) => textBlock('Langkah', size: 16, serif: true, color: cInk),
      (c) => textBlock('1. Kocok telur dan garam. 2. Tambah bayam dan wortel. 3. Tumis dengan minyak.'),
      (c) => buttonBlock('Tambah ke rencana', 'Tambah ke rencana'),
      (c) => buttonBlock('Ubah resep', 'Ubah resep', primary: false),
    ],
  ),
  'Detail resep — kurang satu bahan': ScreenSpec(
    'Pancake Pisang Madu',
    back: 'Rekomendasi',
    blocks: [
      (c) => bannerBlock('Kurang 1 bahan: madu 2 sdm', danger: true),
      (c) => segmentedBlock(['Ada di stok (4)', 'Perlu beli (1)'], 'Perlu beli (1)', 'Detail resep — kurang satu bahan'),
      (c) => tableBlock(['Bahan', 'Takaran'], [
        ['Terigu', '100 g'],
        ['Pisang', '2 buah'],
        ['Telur', '1 butir'],
        ['Madu', '2 sdm'],
      ]),
      (c) => buttonBlock('Lihat daftar belanja', 'Daftar belanja'),
      (c) => buttonBlock('Tetap tambah', 'Tambah ke rencana', primary: false),
      (c) => buttonBlock('Ubah resep', 'Ubah resep', primary: false),
    ],
  ),
  'Ubah resep': ScreenSpec(
    'Ubah resep',
    blocks: [
      (c) => fieldBlock('Nama resep', AppScope.of(c).recipes.first.name),
      (c) => fieldBlock('Langkah', '1. Kocok telur dan garam.\n2. Tambah bayam dan wortel.'),
      (c) => bannerBlock('Perubahan tidak menghapus riwayat masak.'),
      (c) => buttonBlock('Simpan perubahan', 'Detail resep'),
    ],
  ),
};
