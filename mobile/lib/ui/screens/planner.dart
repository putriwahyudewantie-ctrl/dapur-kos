import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

final Map<String, ScreenSpec> plannerScreens = {
  'Tambah ke rencana': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final day = _d(c, 'addDay', 'Sen 22');
      return [
        SheetScaffold(
          title: 'Tambah ke rencana',
          height: 620,
          children: [
            ListRow(title: 'Telur Dadar Sayur', meta: '${vm.portions} porsi', icon: null),
            gap(16),
            metaText('Hari', color: cInk),
            gap(6),
            Segmented(options: const ['Sen 22', 'Sel 23', 'Rab 24'], active: day, onChanged: (v) => vm.setDraft('addDay', v)),
            gap(16),
            Row(
              children: [
                metaText('Porsi', color: cInk),
                const Spacer(),
                PortionStepper(value: vm.portions, onChanged: vm.setPortions),
              ],
            ),
            gap(16),
            const SoftBanner('Stok setelah masak: Telur 4 butir · Kangkung ½ iket', kind: SoftBannerKind.sage),
            gap(18),
            NeuButton('Tambahkan', onTap: () {
              vm.savePlan();
              Navigator.of(c).pushNamed('Detail rencana');
            }),
          ],
        ),
      ];
    },
  ),
  'Rencana': ScreenSpec(
    wordmark: false,
    title: 'Rencana',
    chef: true,
    tabs: true,
    activeTab: 'Rencana',
    body: (c) {
      final vm = AppScope.of(c);
      final plan = vm.plan;
      return [
        Segmented(
          options: const ['Aktif (1)', 'Selesai (0)'],
          active: _d(c, 'planFilter', 'Aktif (1)'),
          onChanged: (v) => vm.setDraft('planFilter', v),
        ),
        gap(16),
        if (_d(c, 'planFilter', 'Aktif (1)') == 'Selesai (0)')
          ListRow(title: 'Belum ada rencana selesai.', meta: 'Tandai menu sudah dimasak', icon: null)
        else if (plan == null)
          ListRow(title: 'Belum ada rencana.', meta: 'Pilih 3, 5, atau 7 hari', onTap: () => Navigator.of(c).pushNamed('Buat rencana'))
        else
          InfoCard(
            title: plan.name,
            subtitle: '${plan.dateRange} · ${plan.daysBuilt} dari ${plan.totalDays} hari tersusun',
            action: '1 hari butuh restock',
            fill: cDangerSoft,
            onTap: () => Navigator.of(c).pushNamed('Detail rencana'),
          ),
        if (plan != null && _d(c, 'planFilter', 'Aktif (1)') == 'Aktif (1)') ...[
          gap(12),
          const SoftBanner('Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!', kind: SoftBannerKind.sage),
        ],
        gap(20),
        NeuButton('Buat rencana baru', onTap: () => Navigator.of(c).pushNamed('Buat rencana')),
        NeuLink('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
        NeuLink('Hapus rencana', color: cDanger, onTap: () => Navigator.of(c).pushNamed('Hapus rencana')),
      ];
    },
  ),
  'Rencana kosong': ScreenSpec(
    tabs: true,
    activeTab: 'Rencana',
    wordmark: true,
    chef: true,
    body: (c) => [
      gap(90),
      Center(child: emptyIllustration(Icons.calendar_month)),
      gap(60),
      const Center(child: Text('Belum ada rencana.', style: TextStyle(fontFamily: 'Georgia', fontSize: 30, color: cInk))),
      gap(24),
      NeuButton('Buat rencana', onTap: () => Navigator.of(c).pushNamed('Buat rencana')),
      gap(8),
      NeuButton('Lihat resep dulu', primary: false, onTap: () => Navigator.of(c).pushNamed('Rekomendasi')),
    ],
  ),
  'Buat rencana': ScreenSpec(
    title: 'Buat rencana',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final horizon = '${vm.horizon} hari';
      return [
        const DisplayTitle('Berapa hari mau', highlight: 'direncanakan?'),
        gap(16),
        Segmented(
          options: const ['3 hari', '5 hari', '7 hari'],
          active: horizon,
          height: 52,
          onChanged: vm.setHorizon,
        ),
        gap(16),
        const SoftBanner('Planner hanya menyimulasi. Stok belum berubah.'),
        gap(8),
        const SoftBanner('Dengan stok kamu saat ini, 5 hari paling realistis.', kind: SoftBannerKind.sage),
        gap(22),
        NeuButton('Lanjut susun', onTap: () {
          if (vm.horizon > 7) {
            Navigator.of(c).pushNamed('Rencana ditolak');
          } else {
            Navigator.of(c).pushNamed('Planner');
          }
        }),
        gap(8),
        NeuButton('Lihat daftar belanja dulu', primary: false, onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
      ];
    },
  ),
  'Planner': ScreenSpec(
    title: 'Rencana 5 hari',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final days = const ['Sen 22', 'Sel 23', 'Rab 24', 'Kam 25', 'Jum 26'];
      return [
        metaText('22–26 Des 2026'),
        gap(12),
        Segmented(options: days, active: vm.activeDay, onChanged: vm.setActiveDay),
        gap(16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: neuDecoration(radius: radiusCard, strong: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle('Senin, 22 Desember'),
              const Divider(height: 24),
              Row(
                children: [
                  const Expanded(child: Text('Telur Dadar Sayur', style: AppTheme.rowTitle)),
                  PortionStepper(value: vm.portions, onChanged: vm.setPortions),
                ],
              ),
              gap(4),
              metaText('${vm.portions} porsi'),
              gap(14),
              Row(
                children: [
                  const Expanded(child: Text('Tumis Tahu Tomat', style: AppTheme.rowTitle)),
                  PortionStepper(
                    value: int.tryParse(_d(c, 'portion2', '2')) ?? 2,
                    onChanged: (v) => vm.setDraft('portion2', '$v'),
                  ),
                ],
              ),
              gap(4),
              metaText('2 porsi'),
            ],
          ),
        ),
        gap(16),
        NeuButton('+ Tambah menu', primary: false, onTap: () => Navigator.of(c).pushNamed('Pilih resep')),
        gap(12),
        metaText('Sisa stok setelah hari ini: Telur 2 butir, Kangkung 0 iket'),
        gap(18),
        NeuButton('Pratinjau rencana', onTap: () => Navigator.of(c).pushNamed('Pratinjau rencana')),
        gap(8),
        NeuButton('Simpan draf', primary: false, onTap: () {
          vm.savePlan();
          Navigator.of(c).pushNamed('Rencana');
        }),
      ];
    },
  ),
  'Pilih resep': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        SheetScaffold(
          title: 'Pilih resep · Senin 22 Des',
          height: 640,
          children: [
            SearchBox(
              hint: 'Cari resep',
              onChanged: (v) => vm.setDraft('plannerQuery', v),
            ),
            gap(14),
            ...vm.recipes.map(
              (r) => ListRow(
                title: r.name,
                meta: '${r.available}/${r.total}',
                icon: Icons.add,
                onTap: () => Navigator.of(c).pop(),
              ),
            ),
          ],
        ),
      ];
    },
  ),
  'Pratinjau rencana': ScreenSpec(
    title: 'Pratinjau rencana',
    back: true,
    body: (c) => [
      const DisplayTitle('Simulasi 5', highlight: 'hari.'),
      gap(16),
      DataTableBlock(
        headers: const ['Hari', 'Sisa stok / status'],
        rows: const [
          ['H1', 'Telur 4 butir'],
          ['H2', 'Telur 2 butir'],
          ['H3', 'Kurang telur 1 butir · butuh restock'],
          ['H4', 'Tumis Tahu Tomat'],
          ['H5', 'Telur Dadar Sayur'],
        ],
      ),
      gap(14),
      const SoftBanner('1 hari tidak bisa dipenuhi stok.', kind: SoftBannerKind.danger),
      gap(16),
      NeuButton('Lihat hari yang bermasalah', onTap: () => Navigator.of(c).pushNamed('Pratinjau — butuh restock')),
      gap(8),
      NeuButton('Sesuaikan rencana', primary: false, onTap: () => Navigator.of(c).pop()),
      NeuLink('Simpan rencana', onTap: () => Navigator.of(c).pushNamed('Detail rencana')),
    ],
  ),
  'Pratinjau — butuh restock': ScreenSpec(
    title: 'Hari 3 butuh restock.',
    back: true,
    body: (c) => [
      const SoftBanner('Perkiraan konsumsi hari 3 melebihi sisa stok.', kind: SoftBannerKind.danger),
      gap(14),
      const DataTableBlock(
        headers: ['Bahan', 'Kebutuhan', 'Sisa', 'Kurang'],
        rows: [
          ['Telur', '2 butir', '1 butir', '1 butir'],
          ['Kangkung', '½ iket', '0 iket', '½ iket'],
        ],
      ),
      gap(14),
      const InfoCard(title: 'Menu terdampak', subtitle: 'Telur Dadar Sayur · 2 porsi', fill: cSoft),
      gap(18),
      NeuButton('Buat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
      gap(8),
      NeuButton('Kembali ke planner', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),
    ],
  ),
  'Rencana ditolak': ScreenSpec(
    title: 'Rencana 30 hari terlalu jauh.',
    body: (c) => [
      const SoftBanner('Stok kamu hanya cukup untuk sekitar 3 hari menu ini.', kind: SoftBannerKind.danger),
      gap(18),
      InfoCard(title: 'Persingkat jadi 3 hari', subtitle: 'Lebih realistis', action: '›', onTap: () {
        AppScope.of(c).setHorizon('3 hari');
        Navigator.of(c).pushNamed('Planner');
      }),
      gap(10),
      InfoCard(title: 'Lihat daftar belanja', subtitle: 'Tutup kekurangan', action: '›', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
      gap(20),
      NeuButton('Ubah horizon', primary: false, onTap: () => Navigator.of(c).pushNamed('Buat rencana')),
    ],
  ),
  'Daftar belanja': ScreenSpec(
    title: 'Daftar belanja',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      bool checked(String key) => _d(c, key, 'false') == 'true';
      void toggle(String key) => vm.setDraft(key, checked(key) ? 'false' : 'true');
      final total = ['beli1', 'beli2', 'beli3'].where(checked).length;
      return [
        const DisplayTitle('Daftar', highlight: 'belanja.'),
        gap(16),
        metaText('3 bahan untuk menutup rencana 5 hari.'),
        gap(14),
        _shoppingRow(c, 'Telur', '1 butir', 'beli1', checked('beli1'), toggle),
        _shoppingRow(c, 'Kangkung', '½ iket', 'beli2', checked('beli2'), toggle),
        _shoppingRow(c, 'Madu', '2 sdm', 'beli3', checked('beli3'), toggle),
        gap(10),
        metaText('$total dari 3 dibeli'),
        gap(10),
        const SoftBanner('Madu tidak ada resep lain yang memakainya minggu ini.'),
        gap(18),
        NeuButton('Sudah belanja, tambah stok', onTap: () => Navigator.of(c).pushNamed('Tambah bahan')),
        gap(8),
        NeuButton('Kembali ke rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Rencana')),
      ];
    },
  ),
  'Detail rencana': ScreenSpec(
    title: 'Detail rencana',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        const DisplayTitle('Rencana 5 hari'),
        gap(6),
        metaText(vm.plan?.dateRange ?? '22–26 Des 2026'),
        gap(10),
        const SoftBanner('3 dari 5 hari tersusun · 1 hari butuh restock', kind: SoftBannerKind.danger),
        gap(14),
        ListRow(title: 'Senin 22', meta: 'Telur Dadar Sayur + Tumis Tahu', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Detail resep')),
        ListRow(title: 'Rabu 24', meta: 'Butuh restock', icon: Icons.arrow_forward_ios, iconColor: cMuted, onTap: () => Navigator.of(c).pushNamed('Pratinjau — butuh restock')),
        ListRow(title: 'Telur Dadar Sayur', meta: '${vm.portions} porsi', icon: null, onTap: () => Navigator.of(c).pushNamed('Sudah dimasak')),
        gap(12),
        NeuButton('Tandai sudah dimasak', onTap: () => Navigator.of(c).pushNamed('Sudah dimasak')),
        gap(8),
        NeuButton('Sudah ditandai', primary: false, onTap: () => Navigator.of(c).pushNamed('Sudah ditandai')),
        gap(8),
        NeuButton('Selesai masak & keluar', primary: false, onTap: () => Navigator.of(c).pushNamed('Sudah dimasak')),
        NeuLink('Ubah rencana', onTap: () => Navigator.of(c).pushNamed('Ubah rencana')),
      ];
    },
  ),
  'Ubah rencana': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      return [
        SheetScaffold(
          title: 'Ubah rencana',
          height: 620,
          children: [
            FormBox(label: 'Nama rencana', value: _d(c, 'planName', vm.plan?.name ?? 'Rencana 5 hari'), onChanged: (v) => vm.setDraft('planName', v)),
            gap(12),
            FormBox(label: 'Hari yang disusun', value: 'Sen 22 – Jum 26 Des 2026'),
            gap(12),
            FormBox(label: 'Menu per hari', value: '3 dari 5 hari tersusun'),
            gap(12),
            const SoftBanner('Perubahan rencana dihitung ulang dari sisa stok harian.'),
            gap(16),
            NeuButton('Buka planner', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),
            gap(8),
            NeuButton('Simpan perubahan', onTap: () => Navigator.of(c).pushNamed('Detail rencana')),
          ],
        ),
      ];
    },
  ),
  'Hapus rencana': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
      ConfirmDialog(
        title: 'Hapus rencana ini?',
        body: 'Rencana dihapus. Stok dan riwayat masak tetap tersimpan.',
        secondary: 'Batal',
        primary: 'Hapus',
        dangerPrimary: true,
        onPrimary: () {
          AppScope.of(c).deletePlan();
          Navigator.of(c).pushNamed('Rencana kosong');
        },
      ),
    ],
  ),
  'Sudah dimasak': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
      ConfirmDialog(
        title: 'Tandai sudah dimasak?',
        body: 'Telur Dadar Sayur · 2 porsi. Telur 2 butir · Kangkung ½ iket · Wortel 1 buah. Stok dipotong sekali untuk pencatatan ini.',
        secondary: 'Batal',
        primary: 'Tandai & potong',
        onPrimary: () {
          AppScope.of(c).markCooked();
          Navigator.of(c).pushNamed('Stok setelah masak');
        },
      ),
    ],
  ),
  'Stok setelah masak': ScreenSpec(
    title: 'Stok setelah masak',
    back: true,
    body: (c) => [
      const DisplayTitle('Stok setelah', highlight: 'masak.'),
      gap(16),
      DataTableBlock(
        headers: const ['Bahan', 'Sebelum', 'Sesudah'],
        rows: const [
          ['Telur', '6 butir', '4 butir'],
          ['Kangkung', '1 iket', '½ iket'],
          ['Tahu', '3 potong', '2 potong'],
        ],
      ),
      gap(14),
      const SoftBanner('Dipotong sekali. Menandai lagi tidak memotong dua kali.', kind: SoftBannerKind.sage),
      gap(18),
      NeuButton('Lihat stok', onTap: () => Navigator.of(c).pushNamedAndRemoveUntil('Stok', (_) => false)),
      gap(8),
      NeuButton('Lihat rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Detail rencana')),
    ],
  ),
  'Sudah ditandai': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
      ConfirmDialog(
        title: 'Menu ini sudah ditandai.',
        body: 'Stok tidak dipotong dua kali. Pencatatan tersimpan di riwayat masak.',
        secondary: 'Lihat riwayat',
        primary: 'Mengerti',
        onSecondary: () => Navigator.of(c).pushNamed('Riwayat masak'),
        onPrimary: () => Navigator.of(c).pushNamed('Detail rencana'),
      ),
    ],
  ),
  'Batalkan catatan': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) => [
      ConfirmDialog(
        title: 'Batalkan catatan?',
        body: 'Stok yang sudah dipotong akan dikembalikan sekali ini.',
        secondary: 'Batal',
        primary: 'Batalkan',
        dangerPrimary: true,
        onPrimary: () {
          AppScope.of(c).undoCook('1');
          Navigator.of(c).pushNamed('Riwayat masak');
        },
      ),
    ],
  ),
};

Widget _shoppingRow(BuildContext c, String name, String amount, String key, bool checked, void Function(String) toggle) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () => toggle(key),
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: neuDecoration(radius: radiusRow),
          child: Row(
            children: [
              Icon(checked ? Icons.check_box : Icons.check_box_outline_blank, size: 22, color: checked ? cSage : cInk),
              gap(12),
              Expanded(child: Text(name, style: AppTheme.rowTitle)),
              metaText(amount),
            ],
          ),
        ),
      ),
    );
