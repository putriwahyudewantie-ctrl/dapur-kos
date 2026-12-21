import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

StatusKind _kind(String status) {
  if (status.contains('1 hari') || status == 'Habis') return StatusKind.danger;
  if (status.contains('Segera')) return StatusKind.soon;
  return StatusKind.safe;
}

List<Widget> _pantryRows(BuildContext c) => AppScope.of(c)
    .pantry
    .where((p) => !p.isOutOfStock)
    .map(
      (p) => PantryRow(
        name: p.name,
        meta: p.amountLabel,
        status: p.status == 'Aman' ? 'Aman' : p.status,
        kind: _kind(p.status),
        onTap: () => Navigator.of(c).pushNamed('Detail bahan'),
      ),
    )
    .toList();

final Map<String, ScreenSpec> pantryScreens = {
  'Stok': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Dapur',
    body: (c) {
      final vm = AppScope.of(c);
      final chip = _d(c, 'chip', 'Semua');
      return [
        const DisplayTitle('Stok dapur.'),
        gap(6),
        metaText('7 bahan tersimpan · 3 segera dipakai'),
        gap(16),
        SearchBox(
          hint: 'Cari bahan di stok',
          onChanged: (v) => vm.setDraft('pantryQuery', v),
          onFilterTap: () => Navigator.of(c).pushNamed('Stok — segera dipakai'),
        ),
        gap(12),
        FilterChips(
          labels: const ['Semua', 'Segera', 'Habis', 'Pribadi'],
          active: chip,
          onTap: (label) => vm.setDraft('chip', label),
        ),
        gap(16),
        InfoCard(
          title: '3 bahan perlu dipakai dulu',
          subtitle: 'Mendekati perkiraan kedaluwarsa',
          action: 'Lihat ›',
          onTap: () => Navigator.of(c).pushNamed('Stok — segera dipakai'),
        ),
        gap(12),
        ..._pantryRows(c),
        gap(4),
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      ];
    },
  ),
  'Stok kosong': ScreenSpec(
    wordmark: true,
    chef: true,
    tabs: true,
    activeTab: 'Dapur',
    body: (c) => [
      gap(100),
      Center(child: emptyIllustration(Icons.soup_kitchen)),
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
      return [
        FilterChips(
          labels: const ['Semua', 'Segera', 'Habis', 'Pribadi'],
          active: 'Segera',
          onTap: (label) => Navigator.of(c).pushNamed(label == 'Semua' ? 'Stok' : label == 'Habis' ? 'Stok — habis' : 'Stok — cari bahan'),
        ),
        gap(12),
        const SoftBanner('Perkiraan, bukan tanggal pasti. Cek label kemasan bila ada.'),
        gap(12),
        PantryRow(name: 'Ayam', meta: '2 potong', status: 'Segera · 1 hari', kind: StatusKind.danger, onTap: () => Navigator.of(c).pushNamed('Detail bahan')),
        PantryRow(name: 'Tomat', meta: '3 buah', status: 'Segera · 2 hari', kind: StatusKind.soon, onTap: () => Navigator.of(c).pushNamed('Detail bahan')),
        PantryRow(name: 'Kangkung', meta: '1 iket', status: 'Segera · 3 hari', kind: StatusKind.soon, onTap: () => Navigator.of(c).pushNamed('Detail bahan')),
        gap(4),
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      ];
    },
  ),
  'Stok — cari bahan': ScreenSpec(
    title: 'Cari bahan',
    back: true,
    body: (c) => [
      SearchBox(
        value: 'tom',
        hint: 'Cari',
        onChanged: (v) => AppScope.of(c).setDraft('searchBahan', v),
        onFilterTap: () => Navigator.of(c).pushNamed('Stok'),
      ),
      gap(12),
      FilterChips(labels: const ['Di stok', 'Resep'], active: 'Di stok', onTap: (l) => Navigator.of(c).pushNamed(l == 'Resep' ? 'Rekomendasi' : 'Stok')),
      gap(16),
      ListRow(title: 'Tomat', meta: '3 buah · Segera 2 hari', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Detail bahan')),
      ListRow(title: 'Tomat merah', meta: 'Alias → Tomat', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Detail bahan')),
      gap(8),
      const SoftBanner('Nama yang berbeda tetap dikenali sebagai satu bahan.'),
      gap(14),
      NeuButton('Tambah baru', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
    ],
  ),
  'Stok — habis': ScreenSpec(
    title: 'Bahan habis.',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        metaText(vm.outOfStockLabel),
        gap(14),
        ...vm.outOfStock.map(
          (p) => PantryRow(
            name: p.name,
            meta: '0 ${p.unit}',
            status: p.personal ? 'bahan pribadi' : 'tidak ada resep lain',
            kind: StatusKind.danger,
            onTap: () => Navigator.of(c).pushNamed('Tambah bahan'),
          ),
        ),
        gap(12),
        NeuButton('Tambah bahan', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
      ];
    },
  ),
  'Detail bahan': ScreenSpec(
    title: 'Tomat',
    back: true,
    body: (c) {
      return [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: neuDecoration(color: cSoft, radius: radiusPill),
          ),
        ),
        gap(24),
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
                  const Expanded(child: Text('3 buah', style: AppTheme.stat)),
                  Container(width: 1, height: 56, color: const Color(0x142B2620)),
                  const Expanded(child: Text('≈ 300 g', style: AppTheme.stat)),
                ],
              ),
              gap(4),
              Row(
                children: [
                  Expanded(child: metaText('Yang kamu input')),
                  Expanded(child: metaText('Perkiraan berat')),
                ],
              ),
            ],
          ),
        ),
        gap(16),
        const SoftBanner('Berat hanya perkiraan. Cukup pakai satuan yang kamu lihat di dapur, seperti 1 iket atau 1 buah.'),
        gap(16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: neuDecoration(radius: radiusCard, strong: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('Tanggal'),
              gap(12),
              metaText('Tanggal beli  21 Des 2026 (kemarin)'),
              gap(8),
              metaText('Perkiraan habis 26 Des 2026 · perkiraan'),
              gap(8),
              metaText('Tanggal pasti dari label  —', color: cMuted),
            ],
          ),
        ),
        gap(16),
        const SoftBadge('Perkiraan · 2 hari lagi'),
        gap(16),
        ListRow(title: 'Dipakai 3 resep', meta: 'Lihat rekomendasi', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Rekomendasi')),
        gap(12),
        Row(
          children: [
            Expanded(child: NeuButton('Ubah', primary: false, height: 44, onTap: () => Navigator.of(c).pushNamed('Ubah bahan'))),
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
      final unit = _d(c, 'unit', 'buah');
      final date = _d(c, 'purchaseDate', 'Kemarin');
      final typed = _d(c, 'catalogQuery', '');
      final normalized = vm.normalizeName(typed);
      return [
        SheetScaffold(
          title: 'Tambah bahan',
          height: 740,
          children: [
            SearchBox(
              hint: 'Cari resep',
              onChanged: (v) => vm.setDraft('catalogQuery', v),
              onFilterTap: () => vm.setDraft('catalogQuery', ''),
            ),
            if (typed.isNotEmpty) ...[
              gap(8),
              SoftBanner('"$typed" dikenali sebagai $normalized.'),
            ],
            gap(12),
            Text(
              '✓ Tomat     ✓ Telur     ✓ Kangkung     ✓ Bawang putih',
              style: const TextStyle(fontSize: 12.5, color: cMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            gap(16),
            FormBox(label: 'Jumlah', value: _d(c, 'amount', '3'), error: vm.error('amount'), onChanged: (v) => vm.setDraft('amount', v)),
            gap(8),
            Segmented(options: const ['buah', 'gram?'], active: unit, onChanged: (v) => vm.setDraft('unit', v)),
            gap(4),
            metaText('Opsional: 3 buah ≈ 300 g (perkiraan)', size: 11.5),
            gap(14),
            metaText('Tanggal beli', color: cInk),
            gap(6),
            Segmented(options: const ['Hari ini', 'Kemarin', 'Pilih tanggal'], active: date, onChanged: (v) => vm.setDraft('purchaseDate', v)),
            gap(12),
            const SoftBanner('Pakai satuan yang kamu lihat di dapur. Berat hanya perkiraan untuk menghitung.'),
            gap(10),
            metaText('Perkiraan habis 26 Des 2026 · perkiraan', size: 12),
            gap(16),
            NeuButton('Simpan ke stok', onTap: () {
              vm.setDraft('name', typed.isEmpty ? 'Tomat' : normalized);
              vm.setDraft('amount', _d(c, 'amount', '3'));
              vm.setDraft('unit', unit);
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
      final typed = _d(c, 'name', '');
      final normalized = vm.normalizeName(typed);
      return [
        SheetScaffold(
          title: 'Tambah bahan pribadi',
          height: 620,
          children: [
            FormBox(label: 'Nama bahan', value: _d(c, 'name', 'Saus sambal botolan'), error: vm.error('name'), onChanged: (v) => vm.setDraft('name', v)),
            if (typed.isNotEmpty && normalized.toLowerCase() != typed.toLowerCase()) ...[
              gap(8),
              SoftBanner('"$typed" dikenali sebagai $normalized.'),
            ],
            gap(12),
            FormBox(label: 'Jumlah', value: _d(c, 'amount', '1 botol'), error: vm.error('amount'), onChanged: (v) => vm.setDraft('amount', v)),
            gap(12),
            const SoftBanner('Bahan ini hanya terlihat oleh akun kamu.'),
            gap(10),
            const SoftBanner('Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.', kind: SoftBannerKind.danger),
            gap(16),
            NeuButton('Simpan', onTap: () {
              vm.setDraft('unit', 'botol');
              vm.setDraft('personal', 'true');
              vm.addPantryItem();
              if (vm.error('name').isEmpty && vm.error('amount').isEmpty) Navigator.of(c).pushNamed('Stok tersimpan');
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
      final unit = _d(c, 'unit', 'buah');
      return [
        SheetScaffold(
          title: 'Ubah Tomat',
          height: 620,
          children: [
            FormBox(label: 'Jumlah', value: _d(c, 'amount', '3'), error: vm.error('amount'), onChanged: (v) => vm.setDraft('amount', v)),
            gap(8),
            Segmented(options: const ['buah', 'gram?'], active: unit, onChanged: (v) => vm.setDraft('unit', v)),
            gap(12),
            FormBox(label: 'Tanggal beli', value: _d(c, 'purchaseDate', '21 Des 2026'), onChanged: (v) => vm.setDraft('purchaseDate', v)),
            gap(12),
            FormBox(label: 'Tanggal pasti (opsional)', value: _d(c, 'exactExpiry', '—'), onChanged: (v) => vm.setDraft('exactExpiry', v)),
            gap(12),
            const SoftBanner('Perubahan tidak menghapus riwayat masak. Nilai asli tetap ditampilkan.'),
            gap(16),
            NeuButton('Simpan perubahan', onTap: () {
              vm.updatePantryItem('Tomat');
              if (vm.error('amount').isEmpty) Navigator.of(c).pushNamed('Stok tersimpan');
            }),
          ],
        ),
      ];
    },
  ),
  'Hapus bahan': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
      ConfirmDialog(
        title: 'Hapus Tomat dari stok?',
        body: 'Bahan ini dipakai 3 resep. Rencana yang sudah dibuat tidak berubah.',
        secondary: 'Batal',
        primary: 'Hapus',
        dangerPrimary: true,
        onPrimary: () {
          AppScope.of(c).deletePantryItem('Tomat');
          Navigator.of(c).pushNamed('Stok');
        },
      ),
    ],
  ),
  'Stok tersimpan': ScreenSpec(
    overlay: OverlayKind.toast,
    body: (c) => [ToastPill(message: AppScope.of(c).toast.isEmpty ? 'Stok tersimpan · Tomat 3 buah' : AppScope.of(c).toast)],
  ),
};
