import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../common.dart';
import '../drawers/add_ingredient.dart';
import '../screen_spec.dart';

void _openRecipe(BuildContext c, Recipe recipe) {
  final vm = AppScope.of(c);
  vm.selectRecipe(recipe.id);
  Navigator.of(c).pushNamed('Detail resep');
}

Widget _cookTodayList(BuildContext c, List<Recipe> ready) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Masak hari ini', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(c).pushNamed('Rekomendasi'),
              child: metaText('Lihat semua ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        ...ready.map(
          (r) => ListRow(
            title: r.title,
            meta: '${r.availableIngredients} dari ${r.totalIngredients} bahan ada di stok',
            photoUrl: r.primaryImageUrl,
            trailingText: '${r.availableIngredients}/${r.totalIngredients}',
            onTap: () => _openRecipe(c, r),
          ),
        ),
      ],
    );

Widget _cookTodayEmpty(BuildContext c, Recipe? top) {
  final missing = top == null ? 0 : top.totalIngredients - top.availableIngredients;
  final hint = missing > 0
      ? 'Tambah $missing bahan lagi untuk membuka resep pertama.'
      : 'Belum ada resep yang bisa langsung dimasak.';
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: neuDecoration(color: cSoft, radius: radiusCard),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        metaText('Masak hari ini', color: cBody, size: 11.5),
        gap(8),
        Text(hint, style: AppTheme.body),
        gap(12),
        NeuButton('Tambah bahan', primary: false, onTap: () => showAddIngredientDrawer(c)),
      ],
    ),
  );
}

final Map<String, ScreenSpec> homeScreens = {
  'Beranda': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Beranda',
    body: (c) {
      final vm = AppScope.of(c);
      final activeItems = vm.activePantry;
      if (activeItems.isEmpty) {
        return [
          gap(100),
          Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
          gap(70),
          const Center(child: Text('Dapur masih kosong.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
          gap(16),
          const Center(
            child: Text(
              'Tambahkan beberapa bahan. Setelah itu kami carikan resep yang bisa langsung dimasak.',
              textAlign: TextAlign.center,
              style: AppTheme.sub,
            ),
          ),
          gap(110),
          NeuButton('Tambah bahan pertama', onTap: () => showAddIngredientDrawer(c)),
          NeuLink('Nanti saja', onTap: () => Navigator.of(c).pushNamed('Stok kosong')),
        ];
      }
      final ready = vm.recommendations.where((r) => r.missingIngredients.isEmpty).take(3).toList();
      return [
        RichText(
          text: TextSpan(
            style: AppTheme.display,
            children: [
              const TextSpan(text: 'Halo, '),
              TextSpan(text: '${vm.displayName}.', style: AppTheme.displayAccent),
            ],
          ),
        ),
        gap(6),
        metaText('${activeItems.length} bahan tersimpan'),
        gap(16),
        if (ready.isNotEmpty) _cookTodayList(c, ready) else _cookTodayEmpty(c, vm.recommendations.firstOrNull),
        gap(20),
        Row(
          children: [
            sectionTitle('Sisa stokmu'),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(c).pushNamed('Stok'),
              child: metaText('Lihat semua stok ›', color: cBody),
            ),
          ],
        ),
        gap(12),
        ...activeItems.take(6).map(
          (p) => PantryRow(
            name: p.name,
            meta: '${formatAmountUnit(p.quantity, p.unit)} · ${formatAmountUnit(p.quantityBase, p.baseUnit)}',
            onTap: () {
              vm.selectIngredient(p.id);
              Navigator.of(c).pushNamed('Detail bahan');
            },
          ),
        ),
      ];
    },
  ),
};
