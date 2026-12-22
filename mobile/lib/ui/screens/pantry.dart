import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../viewmodels/app_viewmodel.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> pantryScreens = {
  'Stok': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Dapur',
    body: (c) {
      final vm = AppScope.of(c);
      final activeItems = vm.activePantry;
      final soonCount = vm.expiringSoon.length;
      return [
        const DisplayTitle('Stok', highlight: 'dapur.'),
        gap(6),
        metaText('${activeItems.length} bahan tersimpan'),
        gap(16),
        SearchBox(
          hint: 'Cari bahan di stok',
          onTap: () => Navigator.of(c).pushNamed('Stok — cari bahan'),
        ),
        gap(16),
        InfoCard(
          title: '$soonCount bahan perlu dipakai dulu',
          subtitle: 'Mendekati perkiraan kedaluwarsa',
          action: 'Lihat ›',
          onTap: () => Navigator.of(c).pushNamed('Stok — segera dipakai'),
        ),
        gap(12),
        ...activeItems.map(
          (p) => PantryRow(
            name: p.name,
            meta: p.amountLabel,
            onTap: () {
              vm.selectIngredient(p.name);
              Navigator.of(c).pushNamed('Detail bahan');
            },
          ),
        ),
        gap(4),
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
        NeuLink('Lihat bahan habis (${vm.outOfStock.length}) ›', onTap: () => Navigator.of(c).pushNamed('Stok — habis')),
      ];
    },
  ),
  'Stok kosong': ScreenSpec(
    wordmark: true,
    chef: true,
    chefRoute: 'Tambah bahan',
    tabs: true,
    activeTab: 'Dapur',
    body: (c) => [
      gap(100),
      Center(child: emptyIllustration(Icons.soup_kitchen_outlined)),
      gap(70),
      const Center(child: Text('Belum ada stok.', style: TextStyle(fontFamily: 'Georgia', fontSize: 32, color: cInk))),
      gap(24),
      NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      NeuLink('Lihat semua resep', onTap: () => Navigator.of(c).pushNamed('Resep')),
    ],
  ),
  'Stok — segera dipakai': ScreenSpec(
    title: 'Segera dipakai',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final items = vm.expiringSoon;
      return [
        const DisplayTitle('Segera', highlight: 'dipakai.'),
        gap(12),
        const SoftBanner('Perkiraan, bukan tanggal pasti. Cek label kemasan bila ada.'),
        gap(14),
        ...items.map(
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
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      ];
    },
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
        NeuButton('+ Tambah baru', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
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
              Navigator.of(c).pushNamed('Tambah bahan');
            },
          ),
        ),
        gap(12),
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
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
      final hasExact = item.exactExpiry.isNotEmpty && item.exactExpiry != '—';
      final expText = hasExact
          ? 'Kedaluwarsa pasti ${item.exactExpiry}'
          : vm.estimateExpiryText(item.name, item.purchasedAt == '21 Des 2026' ? 'Kemarin' : 'Hari ini');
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: neuDecoration(radius: radiusCard, strong: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('Tanggal'),
              gap(10),
              metaText('Tanggal beli  ${item.purchasedAt}'),
              gap(6),
              metaText(expText),
              gap(6),
              metaText('Tanggal pasti dari label  ${hasExact ? item.exactExpiry : '—'}', color: cMuted),
            ],
          ),
        ),
        gap(14),
        Align(
          alignment: Alignment.centerLeft,
          child: IntrinsicWidth(child: SoftBadge(vm.expiryBadgeFor(item))),
        ),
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
  'Tambah bahan': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final typed = vm.draft('catalogQuery');
      final selected = _d(c, 'addSelected', 'Tomat');
      final unit = _d(c, 'addUnit', AppViewModel.defaultUnitByName[selected] ?? 'buah');
      final date = _d(c, 'purchaseDate', 'Kemarin');
      final amountText = _d(c, 'addAmount', '3');
      final parsedAmount = double.tryParse(amountText.replaceAll(',', '.')) ?? 3;
      final normalizedTyped = typed.trim().isEmpty ? selected : vm.normalizeName(typed);
      final filteredCatalog = AppViewModel.catalogIngredients
          .where((n) => typed.trim().isEmpty || n.toLowerCase().contains(typed.trim().toLowerCase()) || vm.normalizeName(typed).toLowerCase() == n.toLowerCase())
          .toList();
      final weightHint = vm.estimateWeightLabel(parsedAmount, unit);
      final expiryHint = vm.estimateExpiryText(normalizedTyped, date);
      return [
        SheetScaffold(
          title: 'Tambah bahan',
          height: 760,
          children: [
            SearchBox(
              value: typed,
              hint: 'Cari bahan',
              onChanged: (v) {
                vm.setDraft('catalogQuery', v);
                final norm = vm.normalizeName(v);
                if (AppViewModel.catalogIngredients.contains(norm)) {
                  vm.setDraft('addSelected', norm);
                  vm.setDraft('addUnit', AppViewModel.defaultUnitByName[norm] ?? 'buah');
                }
              },
            ),
            if (typed.trim().isNotEmpty && normalizedTyped.toLowerCase() != typed.trim().toLowerCase()) ...[
              gap(8),
              SoftBanner('"$typed" dikenali sebagai $normalizedTyped.'),
            ],
            gap(12),
            ...filteredCatalog.take(4).map((name) {
              final isSelected = name == selected;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    vm.setDraft('addSelected', name);
                    vm.setDraft('addUnit', AppViewModel.defaultUnitByName[name] ?? 'buah');
                  },
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: neuDecoration(color: isSelected ? cSoft : cCanvas, radius: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isSelected ? cAccent : cSurfaceMuted,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: isSelected ? const Icon(Icons.check, size: 15, color: cOnAccent) : null,
                        ),
                        const SizedBox(width: 10),
                        Text(name, style: AppTheme.body.copyWith(color: cInk, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                      ],
                    ),
                  ),
                ),
              );
            }),
            gap(12),
            FormBox(
              label: 'Jumlah',
              value: amountText,
              keyboardType: TextInputType.number,
              error: vm.error('amount'),
              onChanged: (v) => vm.setDraft('addAmount', v),
            ),
            gap(8),
            Segmented(
              options: [AppViewModel.defaultUnitByName[selected] ?? 'buah', 'gram'],
              active: unit == 'gram' ? 'gram' : (AppViewModel.defaultUnitByName[selected] ?? 'buah'),
              onChanged: (v) => vm.setDraft('addUnit', v),
            ),
            gap(4),
            metaText('Opsional: $amountText $unit $weightHint (perkiraan)', size: 11.5),
            gap(12),
            metaText('Tanggal beli', color: cInk),
            gap(6),
            Segmented(
              options: const ['Hari ini', 'Kemarin', 'Pilih tanggal'],
              active: date,
              onChanged: (v) => vm.setDraft('purchaseDate', v),
            ),
            gap(12),
            const SoftBanner('Pakai satuan yang kamu lihat di dapur. Berat hanya perkiraan untuk menghitung.'),
            gap(8),
            metaText(expiryHint, size: 12),
            gap(14),
            NeuButton('Simpan ke stok', onTap: () {
              vm.setDraft('name', normalizedTyped);
              vm.setDraft('amount', amountText);
              vm.setDraft('unit', unit);
              vm.setDraft('personal', 'false');
              vm.addPantryItem();
              if (vm.error('name').isEmpty && vm.error('amount').isEmpty && vm.error('unit').isEmpty) {
                Navigator.of(c).pushNamed('Stok tersimpan');
              }
            }),
            NeuLink('Bahan tidak ditemukan?', onTap: () => Navigator.of(c).pushNamed('Tambah bahan pribadi')),
          ],
        ),
      ];
    },
  ),
  'Tambah bahan pribadi': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final nameVal = _d(c, 'personalName', 'Saus sambal botolan');
      final amountVal = _d(c, 'personalAmount', '1 botol');
      final normalized = vm.normalizeName(nameVal);
      return [
        SheetScaffold(
          title: 'Tambah bahan pribadi',
          height: 620,
          children: [
            FormBox(
              label: 'Nama bahan',
              value: nameVal,
              error: vm.error('personalName'),
              onChanged: (v) => vm.setDraft('personalName', v),
            ),
            if (nameVal.trim().isNotEmpty && normalized.toLowerCase() != nameVal.trim().toLowerCase()) ...[
              gap(8),
              SoftBanner('"$nameVal" dikenali sebagai $normalized.'),
            ],
            gap(12),
            FormBox(
              label: 'Jumlah & satuan',
              value: amountVal,
              hint: 'mis. 1 botol',
              error: vm.error('personalAmount'),
              onChanged: (v) => vm.setDraft('personalAmount', v),
            ),
            gap(12),
            const SoftBanner('Bahan ini hanya terlihat oleh akun kamu.'),
            gap(10),
            const SoftBanner('Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.', kind: SoftBannerKind.danger),
            gap(16),
            NeuButton('Simpan', onTap: () {
              if (vm.addPersonalPantryItem(name: nameVal, rawAmount: amountVal)) {
                Navigator.of(c).pushNamed('Stok tersimpan');
              }
            }),
            NeuLink('Kembali ke daftar bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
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
      final purchase = _d(c, 'editPurchaseDate', item.purchasedAt);
      final exact = _d(c, 'editExactExpiry', item.exactExpiry.isEmpty ? '—' : item.exactExpiry);
      final defaultUnit = AppViewModel.defaultUnitByName[item.name] ?? item.unit;
      final unitOptions = defaultUnit == 'gram' ? const ['gram', 'g'] : [defaultUnit, 'gram'];
      return [
        SheetScaffold(
          title: 'Ubah ${item.name}',
          height: 620,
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
            FormBox(
              label: 'Tanggal beli',
              value: purchase,
              onChanged: (v) => vm.setDraft('editPurchaseDate', v),
            ),
            gap(12),
            FormBox(
              label: 'Tanggal pasti (opsional)',
              value: exact,
              hint: 'mis. 24 Des 2026',
              onChanged: (v) => vm.setDraft('editExactExpiry', v),
            ),
            gap(12),
            const SoftBanner('Perubahan tidak menghapus riwayat masak. Nilai asli tetap ditampilkan.'),
            gap(16),
            NeuButton('Simpan perubahan', onTap: () {
              final ok = vm.updatePantryItem(
                item.name,
                amountText: amount,
                unitText: unit,
                purchaseDate: purchase,
                exactExpiry: exact,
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
            Navigator.of(c).pushNamedAndRemoveUntil('Stok', (_) => false);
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
