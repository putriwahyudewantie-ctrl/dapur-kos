import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../common.dart';
import '../drawers/add_ingredient.dart';
import '../screen_spec.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

String _dayHeading(DateTime date) =>
    '${_fullDayName(date.weekday)}, ${date.day} ${_fullMonthName(date.month)}';

String _fullDayName(int weekday) => const [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ][weekday - 1];

String _fullMonthName(int month) => const [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ][month - 1];

String _shortageText(List<Shortage> shortages) =>
    shortages.map((s) => '${s.name} ${formatAmountUnit(s.shortage, s.unit)}').join(', ');

List<String> _menuTitles(BuildContext c, List<String> recipeIds) =>
    recipeIds.map((id) => AppScope.of(c).titleForRecipe(id)).toList();

final Map<String, ScreenSpec> plannerScreens = {
  'Tambah ke rencana': ScreenSpec(
    overlay: OverlayKind.sheet,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final days = vm.planDays.take(3).toList();
      final dayLabel = _d(c, 'addDay', formatDayShort(vm.activeDay));
      final selectedDay = days.firstWhere(
        (day) => formatDayShort(day) == dayLabel,
        orElse: () => days.first,
      );
      if (recipe == null || days.isEmpty) {
        return [
          SheetScaffold(title: 'Tambah ke rencana', height: 280, children: [
            metaText('Pilih resep terlebih dahulu.'),
          ]),
        ];
      }
      return [
        SheetScaffold(
          title: 'Tambah ke rencana',
          height: 620,
          children: [
            ListRow(
              title: recipe.title,
              meta: '${vm.portions} porsi',
              photoUrl: recipe.primaryImageUrl,
              icon: null,
            ),
            gap(16),
            metaText('Hari', color: cInk),
            gap(6),
            Segmented(
              options: days.map(formatDayShort).toList(),
              active: formatDayShort(selectedDay),
              onChanged: (v) => vm.setDraft('addDay', v),
            ),
            gap(16),
            Row(
              children: [
                metaText('Porsi', color: cInk),
                const Spacer(),
                PortionStepper(value: vm.portions, onChanged: vm.setPortions),
              ],
            ),
            gap(16),
            const SoftBanner('Pratinjau hanya simulasi. Stok belum berubah sampai kamu tandai sudah dimasak.', kind: SoftBannerKind.sage),
            gap(18),
            NeuButton('Tambahkan', onTap: () async {
              if (await vm.addMealToPlan(selectedDay, recipe.id, servingsOverride: vm.portions) && c.mounted) {
                Navigator.of(c).pushNamed('Planner');
              }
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
      final sim = vm.simulation;
      final restockDays = sim.where((s) => s.needsRestock).length;
      final builtDays = plan == null
          ? 0
          : plan.entries.map((e) =>
              '${e.entryDate.year}-${e.entryDate.month}-${e.entryDate.day}').toSet().length;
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
            title: plan.name ?? 'Rencana ${plan.horizonDays} hari',
            subtitle: formatDateRange(plan.startDate, plan.horizonDays),
            fill: cCanvas,
            progressLabel: '$builtDays dari ${plan.horizonDays} hari disusun',
            progress: plan.horizonDays == 0 ? 0 : builtDays / plan.horizonDays,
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
      final sim = vm.simulation;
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
      final days = vm.planDays;
      final active = vm.activeDay;
      final activeLabel = formatDayShort(active);
      final currentEntries = vm.entriesForDay(active);
      final dayIdx = days.indexWhere((day) =>
          day.year == active.year && day.month == active.month && day.day == active.day);
      final daySim = (dayIdx >= 0 && dayIdx < vm.simulation.length) ? vm.simulation[dayIdx] : null;
      return [
        metaText(vm.plan == null ? formatDateRange(vm.startDate, vm.horizon) : formatDateRange(vm.plan!.startDate, vm.plan!.horizonDays)),
        gap(12),
        Segmented(options: days.map(formatDayShort).toList(), active: activeLabel, onChanged: (v) {
          final picked = days.firstWhere((day) => formatDayShort(day) == v, orElse: () => active);
          vm.setActiveDay(picked);
        }),
        gap(16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: neuDecoration(radius: radiusCard, strong: true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              sectionTitle(_dayHeading(active)),
              const Divider(height: 24),
              if (currentEntries.isEmpty)
                metaText('Belum ada menu untuk hari ini. Tambahkan menu di bawah.')
              else
                ...currentEntries.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final meal = entry.value;
                  final title = vm.titleForRecipe(meal.recipeId);
                  return Padding(
                    padding: EdgeInsets.only(bottom: idx == currentEntries.length - 1 ? 0 : 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  vm.selectRecipe(meal.recipeId);
                                  Navigator.of(c).pushNamed('Detail resep');
                                },
                                child: Text(title, style: AppTheme.rowTitle),
                              ),
                            ),
                            PortionStepper(
                              value: meal.servings,
                              onChanged: (v) => vm.updateMealPortions(active, meal.recipeId, v),
                            ),
                          ],
                        ),
                        gap(2),
                        metaText('${meal.servings} porsi'),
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
          daySim != null && daySim.shortages.isNotEmpty
              ? 'Kurang ${_shortageText(daySim.shortages)} pada hari ini.'
              : 'Pratinjau tidak mengubah stok sampai kamu tandai sudah dimasak.',
          color: daySim != null && daySim.shortages.isNotEmpty ? cDanger : cBody,
        ),
        gap(18),
        NeuButton('Pratinjau rencana', onTap: () => Navigator.of(c).pushNamed('Pratinjau rencana')),
        gap(8),
        NeuButton('Simpan draf', primary: false, onTap: () async {
          if (await vm.savePlan() && c.mounted) {
            Navigator.of(c).pushNamed('Rencana');
            Navigator.of(c).pushNamed('Stok tersimpan');
          }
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
          title: 'Pilih resep · ${formatDayShort(vm.activeDay)}',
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
                  title: r.title,
                  meta: '${r.availableIngredients}/${r.totalIngredients} bahan ada',
                  photoUrl: r.primaryImageUrl,
                  trailingText: '${r.availableIngredients}/${r.totalIngredients}',
                  icon: Icons.add,
                  onTap: () async {
                    if (await vm.addMealToPlan(vm.activeDay, r.id)) {
                      if (c.mounted) Navigator.of(c).pop();
                    }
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
      final sim = vm.simulation;
      final restockCount = sim.where((d) => d.needsRestock).length;
      final rows = sim.asMap().entries.map((entry) {
        final idx = entry.key;
        final d = entry.value;
        final label = 'H${idx + 1} · ${formatDayShort(d.entryDate)}';
        if (d.needsRestock) {
          return [label, 'Kurang ${_shortageText(d.shortages)} · butuh restock'];
        }
        final titles = _menuTitles(c, d.recipeIds);
        final menuText = titles.isEmpty ? 'Kosong' : titles.join(', ');
        return [label, menuText];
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
      final badEntries = vm.simulation.asMap().entries.where((e) => e.value.needsRestock).toList();
      final first = badEntries.firstOrNull;
      final rows = first == null
          ? const <List<String>>[]
          : first.value.shortages
              .map((s) => [
                    s.name,
                    formatAmountUnit(s.needed, s.unit),
                    formatAmountUnit(s.available, s.unit),
                    formatAmountUnit(s.shortage, s.unit),
                  ])
              .toList();
      final heading = first == null ? 'Hari ini butuh' : '${formatDayShort(first.value.entryDate)} butuh';
      final titles = first == null ? const <String>[] : _menuTitles(c, first.value.recipeIds);
      return [
        DisplayTitle(heading, highlight: 'restock.', highlightColor: cDanger),
        gap(12),
        SoftBanner(
          'Perkiraan konsumsi ${heading.toLowerCase()} melebihi sisa stok.',
          kind: SoftBannerKind.danger,
        ),
        gap(14),
        DataTableBlock(
          headers: const ['Bahan', 'Kebutuhan', 'Sisa', 'Kurang'],
          rows: rows.isEmpty ? const [['—', '—', '—', '—']] : rows,
        ),
        gap(14),
        InfoCard(
          title: 'Menu terdampak',
          subtitle: titles.isEmpty ? 'Belum ada menu' : titles.join(' + '),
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
      final seen = <String>{};
      final items = <String, String>{};
      for (final day in vm.simulation) {
        for (final shortage in day.shortages) {
          if (seen.add(shortage.ingredientId)) {
            items[shortage.name] = formatAmountUnit(shortage.shortage, shortage.unit);
          }
        }
      }
      final checkedCount = items.keys.where(vm.isShoppingChecked).length;
      return [
        const DisplayTitle('Daftar', highlight: 'belanja.'),
        gap(12),
        metaText('${items.length} bahan untuk menutup rencana.'),
        gap(14),
        if (items.isEmpty)
          metaText('Belum ada kekurangan bahan dari simulasi rencana.')
        else ...[
          ...items.entries.map(
            (i) => _shoppingRow(i.key, i.value, vm.isShoppingChecked(i.key), () => vm.toggleShoppingItem(i.key)),
          ),
          gap(10),
          metaText('$checkedCount dari ${items.length} dibeli', color: cBody),
          gap(6),
          ProgressBar(value: checkedCount / items.length),
        ],
        gap(12),
        const SoftBanner('Daftar ini dihitung dari simulasi stok di server.'),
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
      final sim = vm.simulation;
      final restockCount = sim.where((d) => d.needsRestock).length;
      final primaryMeal = plan?.entries.firstOrNull;
      final isCooked = primaryMeal != null && vm.isMealCooked(primaryMeal.id);
      final builtDays = plan == null
          ? 0
          : plan.entries.map((e) =>
              '${e.entryDate.year}-${e.entryDate.month}-${e.entryDate.day}').toSet().length;
      final dayLabels = plan == null
          ? vm.planDays
          : List.generate(plan.horizonDays, (i) => plan.startDate.add(Duration(days: i)));
      return [
        DisplayTitle(plan?.name ?? 'Rencana ${vm.horizon} hari'),
        gap(6),
        metaText(plan == null ? formatDateRange(vm.startDate, vm.horizon) : formatDateRange(plan.startDate, plan.horizonDays)),
        gap(10),
        SoftBanner(
          '$builtDays dari ${plan?.horizonDays ?? vm.horizon} hari tersusun · $restockCount hari butuh restock',
          kind: restockCount > 0 ? SoftBannerKind.danger : SoftBannerKind.sage,
        ),
        gap(14),
        ...dayLabels.asMap().entries.map((entry) {
          final idx = entry.key;
          final day = entry.value;
          final daySim = idx < sim.length ? sim[idx] : null;
          final needsRestock = daySim?.needsRestock ?? false;
          final titles = daySim == null ? <String>[] : _menuTitles(c, daySim.recipeIds);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                if (needsRestock) {
                  Navigator.of(c).pushNamed('Pratinjau — butuh restock');
                } else if (titles.isNotEmpty) {
                  vm.selectRecipe(daySim!.recipeIds.first);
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
                          Text(formatDayShort(day), style: AppTheme.rowTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                          gap(2),
                          metaText(
                            needsRestock ? 'Butuh restock' : (titles.isEmpty ? 'Belum ada menu' : titles.join(' + ')),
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
                Text(vm.titleForRecipe(primaryMeal.recipeId), style: AppTheme.rowTitle),
                gap(2),
                metaText('${primaryMeal.servings} porsi'),
                gap(10),
                NeuButton(
                  isCooked ? 'Sudah ditandai' : 'Tandai sudah dimasak',
                  primary: !isCooked,
                  height: 44,
                  onTap: () {
                    vm.selectRecipe(primaryMeal.recipeId);
                    vm.setPortions(primaryMeal.servings);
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
            vm.selectRecipe(primaryMeal.recipeId);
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
      final nameVal = _d(c, 'planName', vm.plan?.name ?? 'Rencana ${vm.horizon} hari');
      final builtDays = vm.plan == null
          ? 0
          : vm.plan!.entries.map((e) =>
              '${e.entryDate.year}-${e.entryDate.month}-${e.entryDate.day}').toSet().length;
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
            FormBox(
              label: 'Hari yang disusun',
              value: formatDateRange(vm.startDate, vm.horizon),
              readOnly: true,
            ),
            gap(12),
            FormBox(
              label: 'Menu per hari',
              value: '$builtDays dari ${vm.horizon} hari tersusun',
              readOnly: true,
            ),
            gap(12),
            const SoftBanner('Perubahan rencana dihitung ulang dari sisa stok harian.'),
            gap(16),
            NeuButton('Buka rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),
            gap(8),
            NeuButton('Simpan perubahan', onTap: () async {
              if (await vm.savePlan(newName: nameVal) && c.mounted) {
                Navigator.of(c).pushNamed('Detail rencana');
              }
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
        onPrimary: () async {
          await AppScope.of(c).deletePlan();
          if (c.mounted) Navigator.of(c).pushNamed('Rencana kosong');
        },
      ),
    ],
  ),
  'Sudah dimasak': ScreenSpec(
    overlay: OverlayKind.dialog,
    body: (c) {
      final vm = AppScope.of(c);
      final recipe = vm.selectedRecipe;
      final preview = recipe == null
          ? ''
          : recipe.ingredients.take(3).map((i) => '${i.name} ${formatAmountUnit(i.quantity, i.unit)}').join(' · ');
      return [
        ConfirmDialog(
          title: 'Tandai sudah dimasak?',
          body: '${recipe?.title ?? 'Resep'} · ${vm.portions} porsi. $preview. Stok dipotong sekali untuk pencatatan ini.',
          secondary: 'Batal',
          primary: 'Tandai & potong',
          onPrimary: () async {
            final ok = await vm.markCooked(recipeOverride: recipe, portionsOverride: vm.portions);
            if (c.mounted) {
              Navigator.of(c).pushNamed(ok ? 'Stok setelah masak' : 'Sudah ditandai');
            }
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
      final items = vm.lastCookItems;
      final rows = items
          .map((i) => [
                i.name,
                formatAmountUnit(i.amount, i.unit),
                formatAmountUnit(i.amountBase, i.baseUnit),
              ])
          .toList();
      return [
        const DisplayTitle('Stok setelah', highlight: 'masak.'),
        gap(16),
        DataTableBlock(
          headers: const ['Bahan', 'Dipotong', 'Satuan dasar'],
          rows: rows.isEmpty ? const [['—', '—', '—']] : rows,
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
              : 'Catatan "${vm.titleForRecipe(log.recipeId ?? '')}" akan dibatalkan dan stok yang dipotong dikembalikan sekali ini.',
          secondary: 'Batal',
          primary: 'Batalkan',
          dangerPrimary: true,
          onPrimary: () async {
            if (log != null) await vm.undoCook(log.id);
            if (c.mounted) Navigator.of(c).pushNamed('Riwayat masak');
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
