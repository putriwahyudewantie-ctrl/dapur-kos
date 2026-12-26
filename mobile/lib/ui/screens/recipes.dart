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
      final byFavorites = _d(c, 'recipeSort', 'default') == 'favorit';
      final typed = _d(c, 'recipeQuery', '');
      final query = typed.trim().toLowerCase();
      final filtering = query.isNotEmpty;
      final listed = [...vm.recipes];
      if (byFavorites) {
        listed.sort((a, b) {
          final diff = vm.favoriteCount(b.name).compareTo(vm.favoriteCount(a.name));
          return diff == 0 ? a.name.compareTo(b.name) : diff;
        });
      }
      final shown = filtering ? listed.where((r) => r.name.toLowerCase().contains(query)).toList() : listed;
      return [
        const DisplayTitle('Resep untuk', highlight: 'kamu.'),
        gap(16),
        SearchBox(
          value: typed,
          hint: 'Cari resep...',
          onChanged: (v) => vm.setDraft('recipeQuery', v),
        ),
        gap(16),
        if (!filtering) ...[
          GestureDetector(
            onTap: () {
              vm.selectRecipe(featured.name);
              Navigator.of(c).pushNamed('Detail resep');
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
        ],
        Row(
          children: [
            Text(filtering ? 'Hasil pencarian' : 'Semua resep', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => vm.setDraft('recipeSort', byFavorites ? 'default' : 'favorit'),
              child: metaText(byFavorites ? 'Urutan tersimpan ›' : 'Paling disukai ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        if (filtering && shown.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ada resep yang cocok dengan "${typed.trim()}".'),
          ),
          NeuLink('Hapus pencarian', onTap: () => vm.setDraft('recipeQuery', '')),
        ] else
          ...shown.map(
            (r) => ListRow(
              title: r.name,
              meta: '${r.servings} porsi · ${vm.favoriteCount(r.name)} favorit',
              photo: r.photo,
              icon: vm.isFavorite(r.name) ? Icons.favorite : Icons.favorite_border,
              iconFilled: vm.isFavorite(r.name),
              onIconTap: () => vm.toggleFavorite(r.name),
              onTap: () {
                vm.selectRecipe(r.name);
                Navigator.of(c).pushNamed('Detail resep');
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
              Navigator.of(c).pushNamed('Detail resep');
            },
          ),
        ),
        gap(10),
        NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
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
      final needsRestock = recipe.missing.isNotEmpty;
      final availLabel = 'Ada di stok (${avail.length})';
      final missingLabel = 'Perlu beli (${missing.length})';
      final rawTab = vm.draft('detailTab');
      final activeTab = needsRestock
          ? (rawTab == availLabel ? availLabel : missingLabel)
          : (rawTab == missingLabel ? missingLabel : availLabel);
      final shown = activeTab == missingLabel ? missing : avail;
      final missingSummary = missing.isEmpty ? recipe.missing : '${missing.first.name} ${missing.first.amount}';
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
        if (needsRestock)
          SoftBanner('Kurang ${missing.length} bahan: $missingSummary', kind: SoftBannerKind.danger)
        else
          SoftBanner('${recipe.available} dari ${recipe.total} bahan ada di stok', kind: SoftBannerKind.sage),
        gap(12),
        Segmented(
          options: [availLabel, missingLabel],
          active: activeTab,
          onChanged: (v) => vm.setDraft('detailTab', v),
        ),
        gap(14),
        if (activeTab == missingLabel && missing.isNotEmpty)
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
        else if (shown.isEmpty)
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
        if (needsRestock) ...[
          NeuButton('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
          gap(8),
          NeuButton('Tetap tambah ke rencana', primary: false, onTap: () {
            vm.selectRecipe(recipe.name);
            Navigator.of(c).pushNamed('Tambah ke rencana');
          }),
        ] else ...[
          NeuButton('Tambah ke rencana', onTap: () => Navigator.of(c).pushNamed('Tambah ke rencana')),
          gap(8),
          NeuButton('Ubah resep', primary: false, onTap: () {
            vm.selectRecipe(recipe.name);
            Navigator.of(c).pushNamed('Ubah resep');
          }),
        ],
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
