import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../common.dart';
import '../drawers/add_ingredient.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> pantryScreens = {
  'Stok': ScreenSpec(
    title: 'Dapur',
    back: true,
    chef: true,
    body: (c) {
      final vm = AppScope.of(c);
      final activeItems = vm.activePantry;
      if (activeItems.isEmpty) {
        return [
          gap(100),
          Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
          gap(70),
          const Center(child: Text('Belum ada stok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
          gap(24),
          NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
          NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
        ];
      }
      final typed = _d(c, 'stockQuery', '');
      final query = typed.trim().toLowerCase();
      final filtering = query.isNotEmpty;
      final sort = _d(c, 'stockSort', 'default');
      final shown = filtering
          ? activeItems.where((p) => vm.matchesPantryQuery(query, p.name)).toList()
          : [...activeItems];
      if (sort != 'default') {
        shown.sort((a, b) {
          final diff = a.quantityBase.compareTo(b.quantityBase);
          if (diff == 0) return a.name.compareTo(b.name);
          return sort == 'asc' ? diff : -diff;
        });
      }
      return [
        const DisplayTitle('Stok', highlight: 'dapur.'),
        gap(6),
        metaText('${activeItems.length} bahan tersimpan'),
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
            (p) => PantryRow(
              name: p.name,
              meta: '${formatAmountUnit(p.quantity, p.unit)} · ${formatAmountUnit(p.quantityBase, p.baseUnit)}',
              onTap: () {
                vm.selectIngredient(p.id);
                Navigator.of(c).pushNamed('Detail bahan');
              },
            ),
          ),
        gap(6),
        NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
      ];
    },
  ),
  'Stok kosong': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Beranda',
    body: (c) => [
      gap(100),
      Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
      gap(70),
      const Center(child: Text('Belum ada stok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
      gap(24),
      NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
      NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
    ],
  ),
  'Detail bahan': ScreenSpec(
    title: 'Detail bahan',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      if (item == null) {
        return [
          gap(60),
          metaText('Bahan tidak ditemukan di stok.'),
          gap(16),
          NeuButton('Kembali ke stok', primary: false, onTap: () => Navigator.of(c).pushNamed('Stok')),
        ];
      }
      final usage = vm.recipeUsageCount(item.ingredientId);
      return [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: neuDecoration(color: cSoft, radius: radiusPill),
            alignment: Alignment.center,
            child: Icon(
              item.personal ? Icons.inventory_2_outlined : Icons.kitchen_outlined,
              size: 40,
              color: cOnAccent.withValues(alpha: 0.78),
            ),
          ),
        ),
        gap(12),
        Center(child: Text(item.name, style: AppTheme.header.copyWith(fontSize: 22))),
        gap(18),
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
        gap(14),
        const SoftBanner('Nilai asli dan satuan dasar ditampilkan berdampingan sesuai normalisasi server.'),
        gap(14),
        if (item.personal)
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
        gap(12),
        Row(
          children: [
            Expanded(child: NeuButton('Ubah', primary: false, height: 44, onTap: () {
              vm.selectIngredient(item.id);
              Navigator.of(c).pushNamed('Ubah bahan');
            })),
            const SizedBox(width: 10),
            Expanded(child: NeuButton('Hapus', primary: false, height: 44, dangerText: true, onTap: () => Navigator.of(c).pushNamed('Hapus bahan'))),
          ],
        ),
      ];
    },
  ),
  'Ubah bahan': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      if (item == null) {
        return [SheetScaffold(title: 'Ubah bahan', height: 260, children: [metaText('Bahan tidak ditemukan.')])];
      }
      final quantity = _d(c, 'editQuantity', formatQuantity(item.quantity));
      final unit = _d(c, 'editUnit', item.unit);
      final unitOptions = <String>[
        item.unit,
        if (item.baseUnit != item.unit) item.baseUnit,
      ];
      return [
        SheetScaffold(
          title: 'Ubah ${item.name}',
          height: 420,
          children: [
            FormBox(
              label: 'Jumlah',
              value: quantity,
              keyboardType: TextInputType.number,
              error: vm.error('editQuantity'),
              onChanged: (v) => vm.setDraft('editQuantity', v),
            ),
            gap(8),
            Segmented(
              options: unitOptions,
              active: unitOptions.contains(unit) ? unit : unitOptions.first,
              onChanged: (v) => vm.setDraft('editUnit', v),
            ),
            gap(12),
            const SoftBanner('Perubahan tidak menghapus riwayat masak. Nilai asli tetap ditampilkan.'),
            gap(16),
            NeuButton('Simpan perubahan', onTap: () async {
              if (await vm.updatePantryItem(
                item.id,
                quantityText: quantity,
                unitText: unitOptions.contains(unit) ? unit : unitOptions.first,
              ) && c.mounted) {
                Navigator.of(c).pushNamed('Stok tersimpan');
              }
            }),
          ],
        ),
      ];
    },
  ),
  'Hapus bahan': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      final usage = item == null ? 0 : vm.recipeUsageCount(item.ingredientId);
      return [
        ConfirmDialog(
          title: 'Hapus ${item?.name ?? 'bahan'} dari stok?',
          body: 'Bahan ini dipakai $usage resep. Rencana yang sudah dibuat tidak berubah.',
          secondary: 'Batal',
          primary: 'Hapus',
          dangerPrimary: true,
          onPrimary: () async {
            if (item != null) await vm.deletePantryItem(item.id);
            if (c.mounted) {
              Navigator.of(c).pop();
              Navigator.of(c).pushNamed('Stok tersimpan');
            }
          },
        ),
      ];
    },
  ),
  'Stok tersimpan': ScreenSpec(
    overlay: OverlayKind.toast,
    body: (c) => [ToastPill(message: AppScope.of(c).toast.isEmpty ? 'Stok tersimpan.' : AppScope.of(c).toast)],
  ),
};
