import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';
import '../drawers/add_ingredient.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

const Map<String, String> _fullDayNames = {
  'Sen 22': 'Senin, 22 Desember',
  'Sel 23': 'Selasa, 23 Desember',
  'Rab 24': 'Rabu, 24 Desember',
  'Kam 25': 'Kamis, 25 Desember',
  'Jum 26': 'Jumat, 26 Desember',
};

String _fmtAmt(double v) {
  if (v == 0.5) return '½';
  if (v == v.roundToDouble()) return v.round().toString();
  return v.toStringAsFixed(1);
}

final Map<String, ScreenSpec> plannerScreens = {
  'Tambah ke rencana': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final day = _d(c, 'addDay', 'Sen 22');
      final preview = vm.remainingPreviewForRecipe(recipe, vm.portions);
      return [
        SheetScaffold(
          title: 'Tambah ke rencana',
          height: 620,
          children: [
            ListRow(title: recipe.name, meta: '${vm.portions} porsi', photo: recipe.photo, icon: null),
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
            SoftBanner(preview, kind: SoftBannerKind.sage),
            gap(18),
            NeuButton('Tambahkan', onTap: () {
              vm.addMealToPlan(day, recipe.name, portionsOverride: vm.portions);
              Navigator.of(c).pushNamed('Planner');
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
      final activeCount = plan == null ? 0 : 1;
      final filter = _d(c, 'planFilter', 'Aktif ($activeCount)');
      final activeLabel = 'Aktif ($activeCount)';
      final doneLabel = 'Selesai (0)';
      final isDoneTab = filter == doneLabel;
      final sim = vm.simulatePlan();
      final restockDays = sim.where((s) => s.needsRestock).length;
      return [
        Segmented(
          options: [activeLabel, doneLabel],
          active: isDoneTab ? doneLabel : activeLabel,
          onChanged: (v) => vm.setDraft('planFilter', v),
        ),
        gap(16),
        if (isDoneTab)
          const ListRow(title: 'Belum ada rencana selesai.', meta: 'Tandai menu sudah dimasak', leadingIcon: Icons.event_available_outlined, icon: null)
        else if (plan == null)
          ListRow(
            title: 'Belum ada rencana.',
            meta: 'Pilih 3, 5, atau 7 hari',
            leadingIcon: Icons.calendar_today_outlined,
            onTap: () => Navigator.of(c).pushNamed('Buat rencana'),
          )
        else
          InfoCard(
            title: plan.name,
            subtitle: plan.dateRange,
            fill: cCanvas,
            progressLabel: '${plan.daysBuilt} dari ${plan.totalDays} hari disusun',
            progress: plan.totalDays == 0 ? 0 : plan.daysBuilt / plan.totalDays,
            badgeText: restockDays > 0 ? '$restockDays hari butuh restock' : 'Stok cukup',
            badgeColor: restockDays > 0 ? cDangerSoft : cSoft,
            badgeTextColor: restockDays > 0 ? cDanger : cSage,
            onTap: () => Navigator.of(c).pushNamed('Detail rencana'),
          ),
        if (plan != null && !isDoneTab) ...[
          gap(12),
          const SoftBanner('Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!', kind: SoftBannerKind.sage),
        ],
        gap(20),
        NeuButton('Buat rencana baru', onTap: () => Navigator.of(c).pushNamed('Buat rencana')),
        NeuLink('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
        if (plan != null)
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
      Center(child: emptyIllustration(Icons.calendar_today_outlined)),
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
      final sim = vm.simulatePlan();
      final restockCount = sim.where((s) => s.needsRestock).length;
      final tooFar = vm.horizon >= 7 && restockCount > 0;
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
        const SoftBanner('Rencana hanya menyimulasi. Stok belum berubah.'),
        gap(8),
        SoftBanner(
          tooFar
              ? 'Dengan stok saat ini, $horizon berisiko kurang bahan. Coba 3 atau 5 hari dulu.'
              : 'Dengan stok kamu saat ini, $horizon realistis untuk disusun.',
          kind: tooFar ? SoftBannerKind.danger : SoftBannerKind.sage,
        ),
        gap(22),
        NeuButton('Lanjut susun', onTap: () {
          if (tooFar) {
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
    title: 'Rencana',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final plan = vm.plan;
      final days = const ['Sen 22', 'Sel 23', 'Rab 24', 'Kam 25', 'Jum 26'];
      final currentDay = plan?.days.where((d) => d.day == vm.activeDay).firstOrNull;
      final sim = vm.simulatePlan();
      final dayIdx = days.indexOf(vm.activeDay);
      final daySim = (dayIdx >= 0 && dayIdx < sim.length) ? sim[dayIdx] : null;
      final telurLeft = daySim?.remainingAfter['telur'];
      final kangkungLeft = daySim?.remainingAfter['kangkung'];
      final summaryParts = <String>[
        if (telurLeft != null) 'Telur ${_fmtAmt(telurLeft)} butir',
        if (kangkungLeft != null) 'Kangkung ${_fmtAmt(kangkungLeft)} iket',
      ];
      return [
        metaText(plan?.dateRange ?? '22–26 Des 2026'),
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
              sectionTitle(_fullDayNames[vm.activeDay] ?? vm.activeDay),
              const Divider(height: 24),
              if (currentDay == null || currentDay.meals.isEmpty)
                metaText('Belum ada menu untuk hari ini. Tambahkan menu di bawah.')
              else
                ...currentDay.meals.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final meal = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(bottom: idx == currentDay.meals.length - 1 ? 0 : 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => Navigator.of(c).pushNamed('Pilih resep'),
                                child: Text(meal.recipeName, style: AppTheme.rowTitle),
                              ),
                            ),
                            PortionStepper(
                              value: meal.portions,
                              onChanged: (v) => vm.updateMealPortions(vm.activeDay, meal.id, v),
                            ),
                          ],
                        ),
                        gap(2),
                        metaText('${meal.portions} porsi'),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        gap(16),
        NeuButton('+ Tambah menu', primary: false, onTap: () => Navigator.of(c).pushNamed('Pilih resep')),
        gap(12),
        metaText(
          summaryParts.isEmpty
              ? 'Pratinjau tidak mengubah stok sampai kamu tandai sudah dimasak.'
              : 'Sisa stok setelah hari ini: ${summaryParts.join(', ')}',
        ),
        gap(18),
        NeuButton('Pratinjau rencana', onTap: () => Navigator.of(c).pushNamed('Pratinjau rencana')),
        gap(8),
        NeuButton('Simpan draf', primary: false, onTap: () {
          vm.savePlan();
          Navigator.of(c).pushNamed('Rencana');
          Navigator.of(c).pushNamed('Stok tersimpan');
        }),
      ];
    },
  ),
  'Pilih resep': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final query = vm.draft('plannerQuery');
      final list = vm.searchRecipes(query);
      return [
        SheetScaffold(
          title: 'Pilih resep · ${vm.activeDay}',
          height: 640,
          children: [
            SearchBox(
              value: query,
              hint: 'Cari resep',
              onChanged: (v) => vm.setDraft('plannerQuery', v),
            ),
            gap(14),
            if (list.isEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: metaText('Tidak ada resep yang cocok.'),
              ),
              NeuLink('Hapus pencarian', onTap: () => vm.setDraft('plannerQuery', '')),
            ] else
              ...list.map(
              (r) => ListRow(
                title: r.name,
                meta: r.scoreLabel,
                photo: r.photo,
                trailingText: r.shortScore,
                icon: Icons.add,
                onTap: () {
                  vm.addMealToPlan(vm.activeDay, r.name);
                  Navigator.of(c).pop();
                },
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
    body: (c) {
      final vm = AppScope.of(c);
      final sim = vm.simulatePlan();
      final restockCount = sim.where((d) => d.needsRestock).length;
      final rows = sim.map((d) {
        if (d.needsRestock) {
          return [d.shortLabel, 'Kurang ${d.shortages.first} · butuh restock'];
        }
        final menuText = d.meals.isEmpty ? 'Kosong' : d.meals.join(', ');
        return [d.shortLabel, menuText];
      }).toList();
      return [
        DisplayTitle('Simulasi ${sim.length}', highlight: 'hari.'),
        gap(16),
        DataTableBlock(
          headers: const ['Hari', 'Sisa stok / status'],
          rows: rows.isEmpty ? const [['—', 'Belum ada rencana']] : rows,
        ),
        gap(14),
        SoftBanner(
          restockCount > 0
              ? '$restockCount hari tidak bisa dipenuhi stok.'
              : 'Semua hari bisa dipenuhi stok saat ini.',
          kind: restockCount > 0 ? SoftBannerKind.danger : SoftBannerKind.sage,
        ),
        gap(16),
        NeuButton(
          restockCount > 0 ? 'Lihat hari yang bermasalah' : 'Simpan rencana',
          onTap: () => Navigator.of(c).pushNamed(restockCount > 0 ? 'Pratinjau — butuh restock' : 'Detail rencana'),
        ),
        gap(8),
        NeuButton('Sesuaikan rencana', primary: false, onTap: () => Navigator.of(c).pop()),
        if (restockCount > 0)
          NeuLink('Simpan rencana', onTap: () => Navigator.of(c).pushNamed('Detail rencana')),
      ];
    },
  ),
  'Pratinjau — butuh restock': ScreenSpec(
    title: 'Butuh restock',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final sim = vm.simulatePlan();
      final badDay = sim.where((d) => d.needsRestock).firstOrNull;
      final rows = (badDay != null && badDay.shortageRows.isNotEmpty)
          ? badDay.shortageRows.map((r) => [r.name, r.needed, r.remaining, r.shortage]).toList()
          : const [
              ['Telur', '2 butir', '1 butir', '1 butir'],
              ['Kangkung', '½ iket', '0 iket', '½ iket'],
            ];
      return [
        DisplayTitle(badDay == null ? 'Hari 3 butuh' : '${badDay.label} butuh', highlight: 'restock.', highlightColor: cDanger),
        gap(12),
        SoftBanner(
          'Perkiraan konsumsi ${badDay?.label.toLowerCase() ?? 'hari 3'} melebihi sisa stok.',
          kind: SoftBannerKind.danger,
        ),
        gap(14),
        DataTableBlock(
          headers: const ['Bahan', 'Kebutuhan', 'Sisa', 'Kurang'],
          rows: rows,
        ),
        gap(14),
        InfoCard(
          title: 'Menu terdampak',
          subtitle: badDay == null || badDay.meals.isEmpty ? 'Telur Dadar Sayur · 2 porsi' : badDay.meals.join(' + '),
          fill: cSoft,
        ),
        gap(18),
        NeuButton('Buat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
        gap(8),
        NeuButton('Kembali ke rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),
      ];
    },
  ),
  'Rencana ditolak': ScreenSpec(
    title: 'Rencana ditolak',
    body: (c) => [
      const DisplayTitle('Rencana 7 hari', highlight: 'terlalu jauh.', highlightColor: cDanger),
      gap(14),
      const SoftBanner('Stok kamu belum cukup untuk menjalani seluruh jadwal ini. Coba persingkat horizon atau belanja dulu.', kind: SoftBannerKind.danger),
      gap(18),
      InfoCard(
        title: 'Persingkat jadi 3 hari',
        subtitle: 'Lebih realistis dengan stok saat ini',
        action: '›',
        onTap: () {
          AppScope.of(c).setHorizon('3 hari');
          Navigator.of(c).pushNamed('Planner');
        },
      ),
      gap(10),
      InfoCard(
        title: 'Lihat daftar belanja',
        subtitle: 'Tutup kekurangan bahan dulu',
        action: '›',
        onTap: () => Navigator.of(c).pushNamed('Daftar belanja'),
      ),
      gap(20),
      NeuButton('Ubah horizon', primary: false, onTap: () => Navigator.of(c).pushNamed('Buat rencana')),
    ],
  ),
  'Daftar belanja': ScreenSpec(
    title: 'Daftar belanja',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      const items = [
        (name: 'Telur', amount: '1 butir'),
        (name: 'Kangkung', amount: '1 iket'),
        (name: 'Madu', amount: '2 sdm'),
      ];
      final checkedCount = items.where((i) => vm.isShoppingChecked(i.name)).length;
      return [
        const DisplayTitle('Daftar', highlight: 'belanja.'),
        gap(12),
        metaText('${items.length} bahan untuk menutup rencana.'),
        gap(14),
        ...items.map((i) => _shoppingRow(i.name, i.amount, vm.isShoppingChecked(i.name), () => vm.toggleShoppingItem(i.name))),
        gap(10),
        metaText('$checkedCount dari ${items.length} dibeli', color: cBody),
        gap(6),
        ProgressBar(value: checkedCount / items.length),
        gap(12),
        const SoftBanner('Madu tidak ada resep lain yang memakainya minggu ini.'),
        gap(18),
        NeuButton('Sudah belanja, tambah stok', onTap: () => showAddIngredientDrawer(c)),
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
      final plan = vm.plan;
      final sim = vm.simulatePlan();
      final restockCount = sim.where((d) => d.needsRestock).length;
      final primaryMeal = plan?.days.expand((d) => d.meals).firstOrNull;
      final isCooked = primaryMeal != null && vm.isMealCooked(primaryMeal.id);
      return [
        DisplayTitle(plan?.name ?? 'Rencana 5 hari'),
        gap(6),
        metaText(plan?.dateRange ?? '22–26 Des 2026'),
        gap(10),
        SoftBanner(
          '${plan?.daysBuilt ?? 3} dari ${plan?.totalDays ?? 5} hari tersusun · $restockCount hari butuh restock',
          kind: restockCount > 0 ? SoftBannerKind.danger : SoftBannerKind.sage,
        ),
        gap(14),
        if (plan != null)
          ...plan.days.asMap().entries.map((entry) {
            final idx = entry.key;
            final day = entry.value;
            final daySim = idx < sim.length ? sim[idx] : null;
            final needsRestock = daySim?.needsRestock ?? day.needsRestock;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () {
                  if (needsRestock) {
                    Navigator.of(c).pushNamed('Pratinjau — butuh restock');
                  } else if (day.meals.isNotEmpty) {
                    vm.selectRecipe(day.meals.first.recipeName);
                    Navigator.of(c).pushNamed('Detail resep');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: neuDecoration(radius: radiusRow),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: needsRestock ? cDanger : cSage,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(day.day, style: AppTheme.rowTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                            gap(2),
                            metaText(
                              needsRestock ? 'Butuh restock' : (day.menu.isEmpty ? 'Belum ada menu' : day.menu),
                              color: needsRestock ? cDanger : cSage,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: cMuted),
                    ],
                  ),
                ),
              ),
            );
          }),
        gap(8),
        if (primaryMeal != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: cSoft, borderRadius: BorderRadius.circular(radiusRow)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(primaryMeal.recipeName, style: AppTheme.rowTitle),
                gap(2),
                metaText('${primaryMeal.portions} porsi'),
                gap(10),
                NeuButton(
                  isCooked ? 'Sudah ditandai' : 'Tandai sudah dimasak',
                  primary: !isCooked,
                  height: 44,
                  onTap: () {
                    vm.selectRecipe(primaryMeal.recipeName);
                    vm.setPortions(primaryMeal.portions);
                    vm.selectMealEntry(primaryMeal.id);
                    Navigator.of(c).pushNamed(isCooked ? 'Sudah ditandai' : 'Sudah dimasak');
                  },
                ),
              ],
            ),
          ),
        gap(12),
        NeuButton('Selesai masak & keluar', primary: false, onTap: () {
          if (primaryMeal != null) {
            vm.selectRecipe(primaryMeal.recipeName);
            vm.selectMealEntry(primaryMeal.id);
          }
          Navigator.of(c).pushNamed(isCooked ? 'Sudah ditandai' : 'Sudah dimasak');
        }),
        NeuLink('Ubah rencana', onTap: () => Navigator.of(c).pushNamed('Ubah rencana')),
      ];
    },
  ),
  'Ubah rencana': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final nameVal = _d(c, 'planName', vm.plan?.name ?? 'Rencana 5 hari');
      return [
        SheetScaffold(
          title: 'Ubah rencana',
          height: 620,
          children: [
            FormBox(
              label: 'Nama rencana',
              value: nameVal,
              onChanged: (v) => vm.setDraft('planName', v),
            ),
            gap(12),
            FormBox(label: 'Hari yang disusun', value: vm.plan?.dateRange ?? '22–26 Des 2026', readOnly: true),
            gap(12),
            FormBox(
              label: 'Menu per hari',
              value: '${vm.plan?.daysBuilt ?? 3} dari ${vm.plan?.totalDays ?? 5} hari tersusun',
              readOnly: true,
            ),
            gap(12),
            const SoftBanner('Perubahan rencana dihitung ulang dari sisa stok harian.'),
            gap(16),
            NeuButton('Buka rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),
            gap(8),
            NeuButton('Simpan perubahan', onTap: () {
              vm.savePlan(newName: nameVal);
              Navigator.of(c).pushNamed('Detail rencana');
            }),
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
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final preview = recipe.ingredients.take(3).map((i) => '${i.name} ${i.amount}').join(' · ');
      return [
        ConfirmDialog(
          title: 'Tandai sudah dimasak?',
          body: '${recipe.name} · ${vm.portions} porsi. $preview. Stok dipotong sekali untuk pencatatan ini.',
          secondary: 'Batal',
          primary: 'Tandai & potong',
          onPrimary: () {
            final ok = vm.markCooked(recipeOverride: recipe, portionsOverride: vm.portions);
            Navigator.of(c).pushNamed(ok ? 'Stok setelah masak' : 'Sudah ditandai');
          },
        ),
      ];
    },
  ),
  'Stok setelah masak': ScreenSpec(
    title: 'Stok setelah masak',
    back: true,
    body: (c) {
      final vm = AppScope.of(c);
      final deltas = vm.lastCookDeltas;
      final rows = deltas.isNotEmpty
          ? deltas.map((d) => [d.name, '${_fmtAmt(d.before)} ${d.unit}', '${_fmtAmt(d.after)} ${d.unit}']).toList()
          : const [
              ['Telur', '6 butir', '4 butir'],
              ['Kangkung', '1 iket', '½ iket'],
              ['Tahu', '3 potong', '2 potong'],
            ];
      return [
        const DisplayTitle('Stok setelah', highlight: 'masak.'),
        gap(16),
        DataTableBlock(
          headers: const ['Bahan', 'Sebelum', 'Sesudah'],
          rows: rows,
        ),
        gap(14),
        const SoftBanner('Dipotong sekali. Menandai lagi tidak memotong dua kali.', kind: SoftBannerKind.sage),
        gap(18),
        NeuButton('Lihat stok', onTap: () => Navigator.of(c).pushNamed('Stok')),
        gap(8),
        NeuButton('Lihat rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Detail rencana')),
      ];
    },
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
    body: (c) {
      final vm = AppScope.of(c);
      final log = vm.selectedCookLog;
      return [
        ConfirmDialog(
          title: 'Batalkan catatan?',
          body: log == null
              ? 'Stok yang sudah dipotong akan dikembalikan sekali ini.'
              : 'Catatan "${log.recipeName}" akan dibatalkan dan stok yang dipotong dikembalikan sekali ini.',
          secondary: 'Batal',
          primary: 'Batalkan',
          dangerPrimary: true,
          onPrimary: () {
            if (log != null) vm.undoCook(log.id);
            Navigator.of(c).pushNamed('Riwayat masak');
          },
        ),
      ];
    },
  ),
};

Widget _shoppingRow(String name, String amount, bool checked, VoidCallback toggle) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: neuDecoration(radius: radiusRow),
          child: Row(
            children: [
              Icon(checked ? Icons.check_box : Icons.check_box_outline_blank, size: 22, color: checked ? cSage : cInk),
              const SizedBox(width: 12),
              Expanded(child: Text(name, style: AppTheme.rowTitle)),
              metaText(amount),
            ],
          ),
        ),
      ),
    );
