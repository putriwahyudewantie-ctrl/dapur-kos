import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../viewmodels/app_viewmodel.dart';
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
          ? activeItems.where((p) => vm.normalizeName(p.name).toLowerCase().contains(query)).toList()
          : [...activeItems];
      if (sort != 'default') {
        shown.sort((a, b) {
          final diff = vm.stockAmountInBaseUnit(a).compareTo(vm.stockAmountInBaseUnit(b));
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
            onSelected: (v) => vm.setDraft('stockSort', v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'default', child: Text('Urutan tersimpan')),
              PopupMenuItem(value: 'asc', child: Text('Sisa tersedikit dulu')),
              PopupMenuItem(value: 'desc', child: Text('Sisa terbanyak dulu')),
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
        if (filtering && shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ada bahan di stok yang cocok.'),
          )
        else
          ...shown.map(
            (p) => PantryRow(
              name: p.name,
              meta: p.amountLabel,
              onTap: () {
                vm.selectIngredient(p.name);
                Navigator.of(c).pushNamed('Detail bahan');
              },
            ),
          ),
        gap(6),
        NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
        if (!filtering)
          NeuLink('Lihat bahan habis (${vm.outOfStock.length}) ›', onTap: () => Navigator.of(c).pushNamed('Stok — habis')),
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
  'Stok — cari bahan': ScreenSpec(
    title: 'Cari bahan',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final query = _d(c, 'searchBahan', 'tom');
      final results = vm.searchPantry(query);
      return [
        SearchBox(
          value: query,
          hint: 'Cari bahan',
          onChanged: (v) => vm.setDraft('searchBahan', v),
          trailing: NeuLink(
            'Batal',
            color: cBody,
            onTap: () => Navigator.of(c).pop(),
          ),
        ),
        gap(16),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: metaText('Tidak ditemukan. Tambah sebagai bahan baru di bawah.'),
          )
        else
          ...results.map(
            (r) => ListRow(
              title: r.displayName,
              meta: r.meta,
              leadingIcon: r.isAlias ? Icons.link : Icons.kitchen_outlined,
              icon: Icons.arrow_forward_ios,
              iconColor: cMuted,
              onTap: () {
                if (r.item != null) vm.selectIngredient(r.item!.name);
                Navigator.of(c).pushNamed('Detail bahan');
              },
            ),
          ),
        gap(8),
        const SoftBanner('Nama yang berbeda tetap dikenali sebagai satu bahan.'),
        gap(14),
        NeuButton('+ Tambah baru', onTap: () => showAddIngredientDrawer(c)),
      ];
    },
  ),
  'Stok — habis': ScreenSpec(
    title: 'Stok habis',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Bahan', highlight: 'habis.'),
        gap(6),
        metaText(vm.outOfStockLabel),
        gap(14),
        ...vm.outOfStock.map(
          (p) => PantryRow(
            name: p.name,
            meta: p.personal
                ? '0 ${p.unit} · bahan pribadi'
                : '0 ${p.unit} · dipakai ${vm.recipeUsageCount(p.name)} resep',
            onTap: () {
              vm.setDraft('addSelected', p.name);
              vm.setDraft('addUnit', p.unit);
              showAddIngredientDrawer(c);
            },
          ),
        ),
        gap(12),
        NeuButton('Tambah bahan', onTap: () => showAddIngredientDrawer(c)),
      ];
    },
  ),
  'Detail bahan': ScreenSpec(
    title: 'Detail bahan',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      final weight = vm.estimateWeightLabel(item.amount, item.unit);
      final usage = vm.recipeUsageCount(item.name);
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
                  Expanded(child: Text(item.amountLabel, style: AppTheme.stat)),
                  Container(width: 1, height: 48, color: const Color(0x142B2620)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(weight, style: AppTheme.stat)),
                ],
              ),
              gap(4),
              Row(
                children: [
                  Expanded(child: metaText('Yang kamu input')),
                  const SizedBox(width: 12),
                  Expanded(child: metaText('Perkiraan berat')),
                ],
              ),
            ],
          ),
        ),
        gap(14),
        const SoftBanner('Berat hanya perkiraan. Cukup pakai satuan yang kamu lihat di dapur, seperti 1 iket atau 1 buah.'),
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
              vm.selectIngredient(item.name);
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
      final amount = _d(c, 'editAmount', item.amountLabel.split(' ').first);
      final unit = _d(c, 'editUnit', item.unit);
      final defaultUnit = AppViewModel.defaultUnitByName[item.name] ?? item.unit;
      final unitOptions = defaultUnit == 'gram' ? const ['gram', 'g'] : [defaultUnit, 'gram'];
      return [
        SheetScaffold(
          title: 'Ubah ${item.name}',
          height: 420,
          children: [
            FormBox(
              label: 'Jumlah',
              value: amount,
              keyboardType: TextInputType.number,
              error: vm.error('editAmount'),
              onChanged: (v) => vm.setDraft('editAmount', v),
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
            NeuButton('Simpan perubahan', onTap: () {
              final ok = vm.updatePantryItem(
                item.name,
                amountText: amount,
                unitText: unit,
              );
              if (ok) Navigator.of(c).pushNamed('Stok tersimpan');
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
      final usage = vm.recipeUsageCount(item.name);
      return [
        ConfirmDialog(
          title: 'Hapus ${item.name} dari stok?',
          body: 'Bahan ini dipakai $usage resep. Rencana yang sudah dibuat tidak berubah.',
          secondary: 'Batal',
          primary: 'Hapus',
          dangerPrimary: true,
          onPrimary: () {
            vm.deletePantryItem(item.name);
            Navigator.of(c).pushNamedAndRemoveUntil('Beranda', (_) => false);
            Navigator.of(c).pushNamed('Stok');
            Navigator.of(c).pushNamed('Stok tersimpan');
          },
        ),
      ];
    },
  ),
  'Stok tersimpan': ScreenSpec(
    overlay: OverlayKind.toast,
    body: (c) => [ToastPill(message: AppScope.of(c).toast.isEmpty ? 'Stok tersimpan · Tomat 3 buah' : AppScope.of(c).toast)],
  ),
};
