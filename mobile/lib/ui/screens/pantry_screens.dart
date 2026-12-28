import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../overlays/add_ingredient.dart';
import '../overlays/pantry_overlays.dart';
import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/app_viewmodel.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final groups = vm.pantryGroups;
      if (groups.isEmpty) {
    return ScreenShell(
      title: 'Dapur',
      back: true,
      chef: true,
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
      final typed = _d(c, 'stockQuery', '');
      final query = typed.trim().toLowerCase();
      final filtering = query.isNotEmpty;
      final sort = _d(c, 'stockSort', 'default');
      final shown = filtering
          ? groups.where((g) => vm.matchesPantryQuery(query, g.name)).toList()
          : [...groups];
      if (sort != 'default') {
        shown.sort((a, b) {
          final diff = a.totalBase.compareTo(b.totalBase);
          if (diff == 0) return a.name.compareTo(b.name);
          return sort == 'asc' ? diff : -diff;
        });
      }
      return ScreenShell(
        title: 'Dapur',
        back: true,
        chef: true,
        children: [
        const DisplayTitle('Stok', highlight: 'dapur.'),
        gap(6),
        metaText('${groups.length} bahan tersimpan'),
        gap(16),
        SearchBox(
          value: typed,
          hint: 'Cari bahan di stok',
          onChanged: (v) => vm.setDraft('stockQuery', v),
          innerTrailing: PopupMenuButton<String>(
            initialValue: sort,
            tooltip: 'Urutkan stok',
            color: cSurface,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusChip)),
            onSelected: (v) => vm.setDraft('stockSort', v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'default', child: Text('Urutan tersimpan', style: AppTheme.body)),
              PopupMenuItem(value: 'asc', child: Text('Sisa tersedikit dulu', style: AppTheme.body)),
              PopupMenuItem(value: 'desc', child: Text('Sisa terbanyak dulu', style: AppTheme.body)),
            ],
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    switch (sort) { 'asc' => 'Sisa ↑', 'desc' => 'Sisa ↓', _ => 'Urutan' },
                    style: AppTheme.chip.copyWith(color: cBody, fontWeight: FontWeight.w600),
                  ),
                  const Icon(Icons.swap_vert, size: 18, color: cBody),
                ],
              ),
            ),
          ),
        ),
        gap(16),
        if (filtering && shown.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ada bahan di stok yang cocok.'),
          ),
          NeuLink('Hapus pencarian', onTap: () => vm.setDraft('stockQuery', '')),
        ] else
          ...shown.map(
            (g) => PantryGroupRow(
              name: g.name,
              lines: [
                for (final p in g.items)
                  '${formatAmountUnit(p.quantity, p.unit)} · ${formatAmountUnit(p.quantityBase, p.baseUnit)}',
              ],
              onTap: () {
                vm.selectIngredient(g.items.first.id);
                Navigator.of(c).pushNamed('Detail bahan');
              },
            ),
          ),
        gap(6),
        NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),],
    );
  }
}


Widget _groupItemCard(BuildContext c, AppViewModel vm, PantryItem item) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.personal) ...[
            metaText('Bahan pribadi · satuan asli', color: cMuted, size: 11.5),
            gap(4),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: neuDecoration(radius: radiusCard, strong: true),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle('Jumlah kamu'),
                gap(10),
                Row(
                  children: [
                    Expanded(child: Text(formatAmountUnit(item.quantity, item.unit), style: AppTheme.stat)),
                    Container(width: 1, height: 48, color: const Color(0x142B2620)),
                    const SizedBox(width: 12),
                    Expanded(child: Text(formatAmountUnit(item.quantityBase, item.baseUnit), style: AppTheme.stat)),
                  ],
                ),
                gap(4),
                Row(
                  children: [
                    Expanded(child: metaText('Yang kamu input')),
                    const SizedBox(width: 12),
                    Expanded(child: metaText('Satuan dasar')),
                  ],
                ),
              ],
            ),
          ),
          gap(8),
          Row(
            children: [
              Expanded(child: NeuButton('Ubah', primary: false, height: 44, onTap: () {
                vm.selectIngredient(item.id);
                showEditIngredientPopup(c);
              })),
              const SizedBox(width: 10),
              Expanded(child: NeuButton('Hapus', primary: false, height: 44, dangerText: true, onTap: () {
                vm.selectIngredient(item.id);
                showDeleteIngredientPopup(c);
              })),
            ],
          ),
        ],
      ),
    );

class IngredientDetailScreen extends StatelessWidget {
  const IngredientDetailScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      if (item == null) {
    return ScreenShell(
      title: 'Detail bahan',
      back: true,
      children: [
          gap(60),
          metaText('Bahan tidak ditemukan di stok.'),
          gap(16),
          NeuButton('Kembali ke stok', primary: false, onTap: () => Navigator.of(c).pushNamed('Stok')),
        ],
      );
      }
      final groupKey = vm.canonicalNameKey(item.name);
      final groupItems = vm.itemsForGroup(groupKey);
      final catalogItem = groupItems.firstWhere((p) => !p.personal, orElse: () => item);
      final usage = vm.recipeUsageCount(catalogItem.ingredientId);
      final hasCatalog = groupItems.any((p) => !p.personal);
      return ScreenShell(
        title: 'Detail bahan',
        back: true,
        children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: neuDecoration(color: cSoft, radius: radiusPill),
            alignment: Alignment.center,
            child: Icon(
              !hasCatalog ? Icons.inventory_2_outlined : Icons.kitchen_outlined,
              size: 40,
              color: cOnAccent.withValues(alpha: 0.78),
            ),
          ),
        ),
        gap(12),
        Center(child: Text(catalogItem.name, style: AppTheme.header.copyWith(fontSize: 22))),
        gap(18),
        ...groupItems.map((entry) => _groupItemCard(c, vm, entry)),
        gap(14),
        const SoftBanner('Nilai asli dan satuan dasar ditampilkan berdampingan sesuai normalisasi server.'),
        gap(14),
        if (!hasCatalog)
          const SoftBanner('Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.', kind: SoftBannerKind.danger)
        else
          ListRow(
            title: 'Dipakai $usage resep',
            meta: 'Lihat rekomendasi',
            leadingIcon: Icons.menu_book_outlined,
            icon: Icons.arrow_forward_ios,
            iconColor: cMuted,
            onTap: () => Navigator.of(c).pushNamed('Rekomendasi'),
          ),
      ],
    );
  }
}
