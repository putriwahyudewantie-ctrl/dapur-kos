import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../overlays/add_ingredient.dart';
import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

void _openRecipe(BuildContext c, Recipe recipe) {
  final vm = AppScope.of(c);
  vm.selectRecipe(recipe.id);
  Navigator.of(c).pushNamed('Detail resep');
}

Widget _cookTodayList(BuildContext c, List<Recipe> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Masak hari ini', style: AppTheme.section),
            const Spacer(),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(c).pushNamed('Rekomendasi'),
              child: metaText('Lihat semua ›', color: cBody),
            ),
          ],
        ),
        gap(10),
        ...items.map(
          (r) => ListRow(
            title: r.title,
            meta: formatRecipeMatchMeta(r),
            photoUrl: r.primaryImageUrl,
            trailingText: '${r.availableIngredients}/${r.totalIngredients}',
            onTap: () => _openRecipe(c, r),
          ),
        ),
      ],
    );

Widget _cookTodayEmpty(BuildContext c) => Container(
      padding: const EdgeInsets.all(16),
      decoration: neuDecoration(color: cSoft, radius: radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          metaText('Masak hari ini', color: cBody, size: 11.5),
          gap(8),
          const Text('Belum ada rekomendasi resep.', style: AppTheme.body),
          gap(12),
          NeuButton('Tambah bahan', primary: false, onTap: () => showAddIngredientDrawer(c)),
        ],
      ),
    );

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final activeItems = vm.activePantry;
      if (activeItems.isEmpty) {
    return ScreenShell(
      wordmark: true,
      chef: true,
      tabs: true,
      activeTab: 'Beranda',
      children: [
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
        ],
      );
      }
      final top = vm.recommendations.take(3).toList();
      return ScreenShell(
        wordmark: true,
        chef: true,
        tabs: true,
        activeTab: 'Beranda',
        children: [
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
        if (top.isNotEmpty) _cookTodayList(c, top) else _cookTodayEmpty(c),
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
        ),],
    );
  }
}


class EmptyStockScreen extends StatelessWidget {
  const EmptyStockScreen({super.key});

  @override
  Widget build(BuildContext c) => ScreenShell(
      wordmark: true,
      chef: true,
      tabs: true,
      activeTab: 'Beranda',
      children: [
      gap(100),
      Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
      gap(70),
      const Center(child: Text('Belum ada stok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
      gap(24),
      NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
      NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
    ],
  );
}
