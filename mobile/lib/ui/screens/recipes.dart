import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> recipeScreens = {
  'Resep': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Resep',
    body: (c) {
      final vm = AppScope.of(c);
      final featured = vm.featuredRecipe;
      return [
        const DisplayTitle('Resep untuk', highlight: 'kamu.'),
        gap(16),
        SearchBox(
          hint: 'Cari resep',
          onChanged: (v) => vm.setDraft('recipeQuery', v),
        ),
        gap(16),
        GestureDetector(
          onTap: () => Navigator.of(c).pushNamed(featured.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan'),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: neuDecoration(radius: radiusCard),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(radiusRow),
                  child: Image.asset(featured.photo, height: 154, width: double.infinity, fit: BoxFit.cover),
                ),
                gap(8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(featured.name, style: AppTheme.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      gap(4),
                      metaText('Paling banyak disukai · ${vm.favoriteCount(featured.name)} favorit'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        gap(10),
        NeuLink('Lihat resep favorit ›', onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
        gap(16),
        Row(
          children: [
            Flexible(
              child: Text('Resep unggulan', style: AppTheme.section, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.of(c).pushNamed('Rekomendasi'),
              child: Flexible(child: metaText('Lihat semua ›', color: cBody)),
            ),
          ],
        ),
        gap(10),
        ...vm.recipes.take(2).map(
          (r) => ListRow(
            title: r.name,
            meta: r.scoreLabel,
            icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
            iconFilled: vm.isFavorite(r.name),
            onIconTap: () => vm.toggleFavorite(r.name),
            onTap: () => Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan'),
          ),
        ),
        gap(8),
        NeuLink('Lihat resep favorit', onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
      ];
    },
  ),
  'Rekomendasi': ScreenSpec(
    title: 'Rekomendasi',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Masak dari yang', highlight: 'punya.'),
        gap(16),
        const SoftBanner('5 dari 5 bahan ada di stok', kind: SoftBannerKind.sage),
        gap(8),
        const SoftBanner('Kangkung segera dipakai — resep ini naik peringkat.', kind: SoftBannerKind.sage),
        gap(14),
        ...vm.recipes.map(
          (r) => ListRow(
            title: r.name,
            meta: r.scoreLabel,
            icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
            iconFilled: vm.isFavorite(r.name),
            onIconTap: () => vm.toggleFavorite(r.name),
            onTap: () => Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan'),
          ),
        ),
        gap(10),
        NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
      ];
    },
  ),
  'Rekomendasi kosong': ScreenSpec(
    title: 'Rekomendasi kosong',
    back: true,
    body: (c) => [
      gap(90),
      Center(child: emptyIllustration(Icons.soup_kitchen)),
      gap(60),
      const Center(child: Text('Belum ada resep yang cocok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, color: cInk))),
      gap(14),
      const Center(child: Text('Tambah dua bahan lagi untuk membuka enam resep.', textAlign: TextAlign.center, style: AppTheme.sub)),
      gap(12),
      const SoftBanner('Bahan yang sering dipakai: telur, kangkung, bawang putih'),
      gap(20),
      NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      gap(8),
      NeuButton('Lihat semua resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Resep')),
    ],
  ),
  'Resep — cari': ScreenSpec(
    title: 'Cari resep',
    back: true,
    body: (c) => [
      SearchBox(
        value: 'pisang',
        hint: 'Cari',
        onChanged: (v) => AppScope.of(c).setDraft('searchResep', v),
      ),
      gap(16),
      ListRow(title: 'Pancake Pisang Madu', meta: '4 dari 6 bahan', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Detail resep — kurang satu bahan')),
      ListRow(title: 'Pisang Goreng', meta: '3 dari 4 bahan', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Detail resep')),
      gap(10),
      NeuLink('Batal', onTap: () => Navigator.of(c).pop()),
    ],
  ),
  'Detail resep': ScreenSpec(
    title: 'Telur Dadar Sayur',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.recipes.first;
      final tab = _d(c, 'recipeTab', 'Ada di stok (5)');
      return [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusRow),
          child: Image.asset(recipe.photo, height: 154, width: double.infinity, fit: BoxFit.cover),
        ),
        gap(12),
        NeuButton(
          vm.isFavorite(recipe.name) ? 'Difavoritkan' : 'Favorit',
          primary: false,
          height: 44,
          onTap: () => vm.toggleFavorite(recipe.name),
        ),
        gap(12),
        const SoftBanner('5 dari 5 bahan ada di stok', kind: SoftBannerKind.sage),
        gap(12),
        Segmented(
          options: const ['Ada di stok (5)', 'Perlu beli (0)'],
          active: tab,
          onChanged: (v) => vm.setDraft('recipeTab', v),
        ),
        gap(16),
        DataTableBlock(
          headers: const ['Bahan', 'Takaran'],
          rows: recipe.ingredients.map((i) => [i.name, i.amount]).toList(),
        ),
        gap(16),
        sectionTitle('Langkah'),
        gap(8),
        ...recipe.steps.asMap().entries.map((e) => metaText('${e.key + 1}. ${e.value}', color: cBody)),
        gap(18),
        NeuButton('Tambah ke rencana', onTap: () => Navigator.of(c).pushNamed('Tambah ke rencana')),
        gap(8),
        NeuButton('Ubah resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Ubah resep')),
      ];
    },
  ),
  'Detail resep — kurang satu bahan': ScreenSpec(
    title: 'Pancake Pisang Madu',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.recipes.last;
      final tab = _d(c, 'missingTab', 'Perlu beli (1)');
      return [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusRow),
          child: Image.asset(recipe.photo, height: 154, width: double.infinity, fit: BoxFit.cover),
        ),
        gap(12),
        NeuButton(
          vm.isFavorite(recipe.name) ? 'Difavoritkan' : 'Favorit',
          primary: false,
          height: 44,
          onTap: () => vm.toggleFavorite(recipe.name),
        ),
        gap(12),
        const SoftBanner('Kurang 1 bahan: madu 2 sdm', kind: SoftBannerKind.danger),
        gap(12),
        Segmented(
          options: const ['Ada di stok (5)', 'Perlu beli (1)'],
          active: tab,
          onChanged: (v) => vm.setDraft('missingTab', v),
        ),
        gap(16),
        DataTableBlock(
          headers: const ['Bahan', 'Takaran'],
          rows: recipe.ingredients.map((i) => [i.name, i.amount]).toList(),
        ),
        gap(18),
        NeuButton('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
        gap(8),
        NeuButton('Tetap tambah', primary: false, onTap: () => Navigator.of(c).pushNamed('Tambah ke rencana')),
        gap(8),
        NeuButton('Ubah resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Ubah resep')),
      ];
    },
  ),
  'Ubah resep': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        SheetScaffold(
          title: 'Ubah resep',
          height: 640,
          children: [
            FormBox(label: 'Nama resep', value: _d(c, 'recipeName', 'Telur Dadar Sayur'), error: vm.error('recipeName'), onChanged: (v) => vm.setDraft('recipeName', v)),
            gap(14),
            FormBox(
              label: 'Langkah',
              value: _d(c, 'recipeSteps', '1. Kocok telur.\n2. Tambah kangkung, wortel, bawang putih, dan cabe.\n3. Tumis sampai matang.'),
              error: vm.error('recipeSteps'),
              onChanged: (v) => vm.setDraft('recipeSteps', v),
            ),
            gap(12),
            const SoftBanner('Perubahan tidak menghapus riwayat masak.'),
            gap(16),
            NeuButton('Simpan perubahan', onTap: () {
              vm.saveRecipe('Telur Dadar Sayur');
              if (vm.error('recipeName').isEmpty && vm.error('recipeSteps').isEmpty) Navigator.of(c).pushNamed('Detail resep');
            }),
          ],
        ),
      ];
    },
  ),
};
