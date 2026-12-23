import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../drawers/add_ingredient.dart';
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
      final byFavorites = _d(c, 'recipeSort', 'default') == 'favorit';
      final listed = [...vm.recipes];
      if (byFavorites) {
        listed.sort((a, b) {
          final diff = vm.favoriteCount(b.name).compareTo(vm.favoriteCount(a.name));
          return diff == 0 ? a.name.compareTo(b.name) : diff;
        });
      }
      return [
        const DisplayTitle('Resep untuk', highlight: 'kamu.'),
        gap(16),
        SearchBox(
          hint: 'Cari resep...',
          onTap: () => Navigator.of(c).pushNamed('Resep — cari'),
        ),
        gap(16),
        GestureDetector(
          onTap: () {
            vm.selectRecipe(featured.name);
            Navigator.of(c).pushNamed(featured.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan');
          },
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
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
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
        NeuLink('Lihat resep favorit kamu ›', onTap: () => Navigator.of(c).pushNamed('Resep favorit')),
        gap(20),
        Row(
          children: [
            Text('Semua resep', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => vm.setDraft('recipeSort', byFavorites ? 'default' : 'favorit'),
              child: metaText(byFavorites ? 'Urutan tersimpan ›' : 'Paling disukai ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        ...listed.map(
          (r) => ListRow(
            title: r.name,
            meta: '${r.servings} porsi · ${vm.favoriteCount(r.name)} favorit',
            photo: r.photo,
            icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
            iconFilled: vm.isFavorite(r.name),
            onIconTap: () => vm.toggleFavorite(r.name),
            onTap: () {
              vm.selectRecipe(r.name);
              Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan');
            },
          ),
        ),
      ];
    },
  ),
  'Rekomendasi': ScreenSpec(
    title: 'Rekomendasi',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final top = vm.recipes.first;
      return [
        const DisplayTitle('Masak dari yang', highlight: 'punya.'),
        gap(16),
        InfoCard(
          title: '${top.available} dari ${top.total} bahan ada di stok',
          subtitle: 'Urutan deterministik berdasarkan rasio stok kamu',
          fill: cCanvas,
          progress: top.total == 0 ? 0 : top.available / top.total,
        ),
        gap(14),
        ...vm.recipes.map(
          (r) => ListRow(
            title: r.name,
            meta: r.scoreLabel,
            photo: r.photo,
            trailingText: r.shortScore,
            icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
            iconFilled: vm.isFavorite(r.name),
            onIconTap: () => vm.toggleFavorite(r.name),
            onTap: () {
              vm.selectRecipe(r.name);
              Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan');
            },
          ),
        ),
        gap(10),
        NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
      ];
    },
  ),
  'Rekomendasi kosong': ScreenSpec(
    title: 'Rekomendasi',
    back: true,
    body: (c) => [
      gap(80),
      Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
      gap(50),
      const Center(child: Text('Belum ada resep yang cocok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 26, color: cInk))),
      gap(14),
      const Center(child: Text('Tambah dua bahan lagi untuk membuka enam resep.', textAlign: TextAlign.center, style: AppTheme.sub)),
      gap(14),
      const SoftBanner('Bahan yang sering dipakai: telur, bawang putih, cabe'),
      gap(20),
      NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
      gap(8),
      NeuButton('Lihat semua resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Resep')),
    ],
  ),
  'Resep — cari': ScreenSpec(
    title: 'Cari resep',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final query = _d(c, 'searchResep', 'pisang');
      final results = vm.searchRecipes(query);
      return [
        SearchBox(
          value: query,
          hint: 'Cari resep',
          onChanged: (v) => vm.setDraft('searchResep', v),
          trailing: NeuLink('Batal', color: cBody, onTap: () => Navigator.of(c).pop()),
        ),
        gap(16),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ada resep yang cocok dengan "$query".'),
          )
        else
          ...results.map(
            (r) => ListRow(
              title: r.name,
              meta: '${r.available} dari ${r.total} bahan',
              photo: r.photo,
              trailingText: r.shortScore,
              icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
              iconFilled: vm.isFavorite(r.name),
              onIconTap: () => vm.toggleFavorite(r.name),
              onTap: () {
                vm.selectRecipe(r.name);
                Navigator.of(c).pushNamed(r.missing.isEmpty ? 'Detail resep' : 'Detail resep — kurang satu bahan');
              },
            ),
          ),
      ];
    },
  ),
  'Detail resep': ScreenSpec(
    title: 'Detail resep',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final avail = vm.availableIngredientsFor(recipe);
      final missing = vm.missingIngredientsFor(recipe);
      final availLabel = 'Ada di stok (${avail.length})';
      final missingLabel = 'Perlu beli (${missing.length})';
      final rawTab = vm.draft('recipeTab');
      final activeTab = rawTab == missingLabel ? missingLabel : availLabel;
      final shown = activeTab == missingLabel ? missing : avail;
      return [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusRow),
          child: Image.asset(recipe.photo, height: 154, width: double.infinity, fit: BoxFit.cover),
        ),
        gap(12),
        Text(recipe.name, style: AppTheme.header.copyWith(fontSize: 22)),
        gap(10),
        NeuButton(
          vm.isFavorite(recipe.name) ? 'Difavoritkan' : 'Favorit',
          primary: false,
          height: 44,
          onTap: () => vm.toggleFavorite(recipe.name),
        ),
        gap(12),
        SoftBanner('${recipe.available} dari ${recipe.total} bahan ada di stok', kind: SoftBannerKind.sage),
        gap(12),
        Segmented(
          options: [availLabel, missingLabel],
          active: activeTab,
          onChanged: (v) => vm.setDraft('recipeTab', v),
        ),
        gap(14),
        if (shown.isEmpty)
          metaText('Semua bahan sudah tersedia di stok.')
        else
          DataTableBlock(
            headers: const ['Bahan', 'Takaran'],
            rows: shown.map((i) => [i.name, i.amount]).toList(),
          ),
        gap(16),
        sectionTitle('Langkah'),
        gap(8),
        ...recipe.steps.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: metaText('${e.key + 1}. ${e.value}', color: cBody),
              ),
            ),
        gap(18),
        NeuButton('Tambah ke rencana', onTap: () => Navigator.of(c).pushNamed('Tambah ke rencana')),
        gap(8),
        NeuButton('Ubah resep', primary: false, onTap: () {
          vm.selectRecipe(recipe.name);
          Navigator.of(c).pushNamed('Ubah resep');
        }),
      ];
    },
  ),
  'Detail resep — kurang satu bahan': ScreenSpec(
    title: 'Detail resep',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe.missing.isNotEmpty
          ? vm.selectedRecipe
          : vm.recipes.last;
      final avail = vm.availableIngredientsFor(recipe);
      final missing = vm.missingIngredientsFor(recipe);
      final missingSummary = missing.isEmpty ? recipe.missing : '${missing.first.name} ${missing.first.amount}';
      final availLabel = 'Ada di stok (${avail.length})';
      final missingLabel = 'Perlu beli (${missing.length})';
      final rawTab = vm.draft('missingTab');
      final activeTab = rawTab == availLabel ? availLabel : missingLabel;
      final shown = activeTab == missingLabel ? missing : avail;
      return [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusRow),
          child: Image.asset(recipe.photo, height: 154, width: double.infinity, fit: BoxFit.cover),
        ),
        gap(12),
        Text(recipe.name, style: AppTheme.header.copyWith(fontSize: 22)),
        gap(10),
        NeuButton(
          vm.isFavorite(recipe.name) ? 'Difavoritkan' : 'Favorit',
          primary: false,
          height: 44,
          onTap: () => vm.toggleFavorite(recipe.name),
        ),
        gap(12),
        SoftBanner('Kurang ${missing.length} bahan: $missingSummary', kind: SoftBannerKind.danger),
        gap(12),
        Segmented(
          options: [availLabel, missingLabel],
          active: activeTab,
          onChanged: (v) => vm.setDraft('missingTab', v),
        ),
        gap(14),
        if (activeTab == missingLabel)
          ...missing.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cDangerSoft, borderRadius: BorderRadius.circular(radiusRow)),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_basket_outlined, size: 18, color: cDanger),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${m.name} · ${m.amount}',
                        style: AppTheme.body.copyWith(color: cDanger, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          DataTableBlock(
            headers: const ['Bahan', 'Takaran'],
            rows: shown.map((i) => [i.name, i.amount]).toList(),
          ),
        gap(14),
        sectionTitle('Langkah'),
        gap(8),
        ...recipe.steps.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: metaText('${e.key + 1}. ${e.value}', color: cBody),
              ),
            ),
        gap(18),
        NeuButton('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
        gap(8),
        NeuButton('Tetap tambah ke rencana', primary: false, onTap: () {
          vm.selectRecipe(recipe.name);
          Navigator.of(c).pushNamed('Tambah ke rencana');
        }),
      ];
    },
  ),
  'Ubah resep': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final defaultSteps = recipe.steps.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n');
      final nameVal = _d(c, 'recipeName', recipe.name);
      final stepsVal = _d(c, 'recipeSteps', defaultSteps);
      return [
        SheetScaffold(
          title: 'Ubah resep',
          height: 640,
          children: [
            FormBox(
              label: 'Nama resep',
              value: nameVal,
              error: vm.error('recipeName'),
              onChanged: (v) => vm.setDraft('recipeName', v),
            ),
            gap(14),
            FormBox(
              label: 'Langkah',
              value: stepsVal,
              maxLines: 5,
              error: vm.error('recipeSteps'),
              onChanged: (v) => vm.setDraft('recipeSteps', v),
            ),
            gap(12),
            const SoftBanner('Perubahan tidak menghapus riwayat masak.'),
            gap(16),
            NeuButton('Simpan perubahan', onTap: () {
              vm.setDraft('recipeName', nameVal);
              vm.setDraft('recipeSteps', stepsVal);
              vm.saveRecipe(recipe.name);
              if (vm.error('recipeName').isEmpty && vm.error('recipeSteps').isEmpty) {
                Navigator.of(c).pop();
              }
            }),
          ],
        ),
      ];
    },
  ),
};
