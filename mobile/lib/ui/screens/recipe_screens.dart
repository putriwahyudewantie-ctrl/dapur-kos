import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final featured = vm.featuredRecipe;
      final byFavorites = _d(c, 'recipeSort', 'default') == 'favorit';
      final typed = _d(c, 'recipeQuery', '');
      final query = typed.trim().toLowerCase();
      final filtering = query.isNotEmpty;
      final listed = [...vm.recipes];
      if (byFavorites) {
        listed.sort((a, b) {
          final diff = b.favoriteCount.compareTo(a.favoriteCount);
          return diff == 0 ? a.title.compareTo(b.title) : diff;
        });
      }
      final shown = filtering
          ? listed.where((r) => r.title.toLowerCase().contains(query)).toList()
          : listed;
    return ScreenShell(
      wordmark: true,
      chef: true,
      tabs: true,
      activeTab: 'Resep',
      children: [
        const DisplayTitle('Resep untuk', highlight: 'kamu.'),
        gap(16),
        SearchBox(
          value: typed,
          hint: 'Cari resep...',
          onChanged: (v) => vm.setDraft('recipeQuery', v),
        ),
        gap(16),
        if (!filtering && featured != null) ...[
          GestureDetector(
            onTap: () {
              vm.selectRecipe(featured.id);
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
                    child: recipeImage(
                      vm.recipeById(featured.id)?.primaryImageUrl,
                      height: 154,
                      width: double.infinity,
                    ),
                  ),
                  gap(8),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(featured.title, style: AppTheme.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                        gap(4),
                        metaText('Paling banyak disukai · ${featured.favoriteCount} favorit'),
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
              title: r.title,
              meta: '${r.servings} porsi · ${r.favoriteCount} favorit',
              photoUrl: r.primaryImageUrl,
              icon: r.isFavorite ? Icons.favorite : Icons.favorite_border,
              iconFilled: r.isFavorite,
              onIconTap: () => vm.toggleFavorite(r.id),
              onTap: () {
                vm.selectRecipe(r.id);
                Navigator.of(c).pushNamed('Detail resep');
              },
            ),
          ),],
    );
  }
}


class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final items = vm.recommendations;
      final top = items.firstOrNull;
    return ScreenShell(
      title: 'Rekomendasi',
      back: true,
      children: [
        const DisplayTitle('Masak dari yang', highlight: 'punya.'),
        gap(16),
        if (top != null)
          InfoCard(
            title: '${top.availableIngredients} dari ${top.totalIngredients} bahan ada di stok',
            subtitle: 'Urutan deterministik berdasarkan rasio stok kamu',
            fill: cCanvas,
            progress: top.totalIngredients == 0 ? 0 : top.score,
          ),
        gap(14),
        ...items.map(
          (r) => ListRow(
            title: r.title,
            meta: formatRecipeMatchMeta(r),
            photoUrl: r.primaryImageUrl,
            trailingText: '${r.availableIngredients}/${r.totalIngredients}',
            icon: r.isFavorite ? Icons.favorite : Icons.favorite_border,
            iconFilled: r.isFavorite,
            onIconTap: () => vm.toggleFavorite(r.id),
            onTap: () {
              vm.selectRecipe(r.id);
              Navigator.of(c).pushNamed('Detail resep');
            },
          ),
        ),
        gap(10),
        NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),],
    );
  }
}


class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      if (recipe == null) {
    return ScreenShell(
      title: 'Detail resep',
      back: true,
      children: [
          gap(60),
          metaText('Resep tidak ditemukan.'),
          gap(16),
          NeuButton('Kembali ke resep', primary: false, onTap: () => Navigator.of(c).pushNamed('Resep')),
        ],
      );
      }
      final avail = vm.availableIngredientsFor(recipe);
      final missing = vm.missingIngredientsFor(recipe);
      final needsRestock = recipe.missingIngredients.isNotEmpty;
      final availLabel = 'Ada di stok (${avail.length})';
      final missingLabel = 'Perlu beli (${missing.length})';
      final rawTab = vm.draft('detailTab');
      final activeTab = needsRestock
          ? (rawTab == availLabel ? availLabel : missingLabel)
          : (rawTab == missingLabel ? missingLabel : availLabel);
      final shown = activeTab == missingLabel ? missing : avail;
      return ScreenShell(
        title: 'Detail resep',
        back: true,
        children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(radiusRow),
          child: recipeImage(
            recipe.primaryImageUrl,
            height: 154,
            width: double.infinity,
          ),
        ),
        gap(12),
        Text(recipe.title, style: AppTheme.header.copyWith(fontSize: 22)),
        gap(10),
        NeuButton(
          recipe.isFavorite ? 'Difavoritkan' : 'Favorit',
          primary: false,
          height: 44,
          onTap: () => vm.toggleFavorite(recipe.id),
        ),
        gap(12),
        if (needsRestock)
          SoftBanner('Kurang ${missing.length} bahan: ${recipe.missingIngredients.join(', ')}', kind: SoftBannerKind.danger)
        else
          SoftBanner('${recipe.availableIngredients} dari ${recipe.totalIngredients} bahan ada di stok', kind: SoftBannerKind.sage),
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
                        '${m.name} · ${formatAmountUnit(m.availableQuantity, m.availableUnit)} tersedia',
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
            rows: shown.map((i) => [i.name, formatAmountUnit(i.quantity, i.unit)]).toList(),
          ),
        gap(16),
        sectionTitle('Langkah'),
        gap(8),
        ...recipe.steps.asMap().entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: metaText('${e.value.position}. ${e.value.instruction}', color: cBody),
              ),
            ),
        gap(18),
        if (needsRestock) ...[
          NeuButton('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
          gap(8),
          NeuButton('Tetap tambah ke rencana', primary: false, onTap: () {
            vm.selectRecipe(recipe.id);
            Navigator.of(c).pushNamed('Tambah ke rencana');
          }),
        ] else
          NeuButton('Tambah ke rencana', onTap: () => Navigator.of(c).pushNamed('Tambah ke rencana')),],
    );
  }
}


class FavoriteRecipesScreen extends StatelessWidget {
  const FavoriteRecipesScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final recipes = vm.favoriteRecipes;
    return ScreenShell(
      title: 'Resep favorit',
      back: true,
      children: [
        const DisplayTitle('Menu yang kamu', highlight: 'sukai.'),
        gap(16),
        if (recipes.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: metaText('Belum ada resep favorit.', color: cMuted)),
          ),
          NeuButton('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
        ] else ...[
          ...recipes.map(
            (r) => ListRow(
              title: r.title,
              meta: 'Difavoritkan · ${r.servings} porsi',
              photoUrl: vm.recipeById(r.id)?.primaryImageUrl,
              icon: Icons.favorite,
              iconFilled: true,
              iconColor: cAccentStrong,
              onIconTap: () => vm.toggleFavorite(r.id),
              onTap: () {
                vm.selectRecipe(r.id);
                Navigator.of(c).pushNamed('Detail resep');
              },
            ),
          ),
          gap(12),
          NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
        ],],
    );
  }
}
