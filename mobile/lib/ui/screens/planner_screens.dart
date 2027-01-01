import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../overlays/add_ingredient.dart';
import '../overlays/planner_overlays.dart';
import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

String _shortageText(List<Shortage> shortages) =>
    shortages.map((s) => '${s.name} ${formatAmountUnit(s.shortage, s.unit)}').join(', ');

List<String> _menuTitles(BuildContext c, List<String> recipeIds) =>
    recipeIds.map((id) => AppScope.of(c).titleForRecipe(id)).toList();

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

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

int _builtDaysCount(MealPlan plan) => plan.entries
    .map((e) => '${e.entryDate.year}-${e.entryDate.month}-${e.entryDate.day}')
    .toSet()
    .length;

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final ongoing = vm.ongoingActivePlans;
    final drafts = vm.draftPlans;
    final completed = vm.completedPlans;
    final filterKey = _d(c, 'planFilterKey', 'aktif');
    final activeLabel = 'Aktif (${ongoing.length})';
    final draftLabel = 'Draf (${drafts.length})';
    final doneLabel = 'Selesai (${completed.length})';
    final activeText = switch (filterKey) {
      'draf' => draftLabel,
      'selesai' => doneLabel,
      _ => activeLabel,
    };
    final isDraftTab = filterKey == 'draf';
    final isDoneTab = filterKey == 'selesai';
    return ScreenShell(
      wordmark: false,
      title: 'Rencana',
      chef: true,
      tabs: true,
      activeTab: 'Rencana',
      children: [
        Segmented(
          options: [activeLabel, draftLabel, doneLabel],
          active: activeText,
          onChanged: (v) {
            final next = v == draftLabel
                ? 'draf'
                : (v == doneLabel ? 'selesai' : 'aktif');
            vm.setDraft('planFilterKey', next);
          },
        ),
        gap(16),
        if (isDoneTab)
          if (completed.isEmpty)
            const ListRow(
              title: 'Belum ada rencana selesai.',
              meta: 'Tandai menu sudah dimasak',
              leadingIcon: Icons.event_available_outlined,
              icon: null,
            )
          else
            ...completed.map((p) {
              final builtDays = _builtDaysCount(p);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoCard(
                  title: p.name ?? 'Rencana ${p.horizonDays} hari',
                  subtitle: formatDateRange(p.startDate, p.horizonDays),
                  fill: cCanvas,
                  progressLabel: '$builtDays dari ${p.horizonDays} hari selesai',
                  progress: 1,
                  badgeText: 'Selesai',
                  badgeColor: cSoft,
                  badgeTextColor: cSage,
                  onTap: () {
                    vm.selectPlan(p.id);
                    Navigator.of(c).pushNamed('Detail rencana');
                  },
                ),
              );
            })
        else if (isDraftTab)
          if (drafts.isEmpty)
            ListRow(
              title: 'Belum ada draf tersimpan.',
              meta: 'Simpan draf dari penyusun rencana',
              leadingIcon: Icons.edit_note_outlined,
              onTap: () {
                vm.startNewPlan();
                Navigator.of(c).pushNamed('Buat rencana');
              },
            )
          else
            ...drafts.map((d) {
              final builtDays = _builtDaysCount(d);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoCard(
                      title: d.name ?? 'Draf ${d.horizonDays} hari',
                      subtitle: formatDateRange(d.startDate, d.horizonDays),
                      fill: cCanvas,
                      progressLabel: '$builtDays dari ${d.horizonDays} hari disusun',
                      progress: d.horizonDays == 0 ? 0 : builtDays / d.horizonDays,
                      badgeText: 'Draf',
                      badgeColor: cSurfaceMuted,
                      badgeTextColor: cBody,
                      onTap: () {
                        vm.openPlanInPlanner(d);
                        Navigator.of(c).pushNamed('Planner');
                      },
                    ),
                    Row(
                      children: [
                        NeuLink(
                          'Lanjutkan draf',
                          color: cInk,
                          onTap: () {
                            vm.openPlanInPlanner(d);
                            Navigator.of(c).pushNamed('Planner');
                          },
                        ),
                        const SizedBox(width: 8),
                        NeuLink(
                          'Hapus draf',
                          color: cDanger,
                          onTap: () => showDeletePlanPopup(c, planId: d.id, isDraft: true),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            })
        else if (ongoing.isEmpty)
          ListRow(
            title: 'Belum ada rencana.',
            meta: 'Pilih 3, 5, atau 7 hari',
            leadingIcon: Icons.calendar_today_outlined,
            onTap: () {
              vm.startNewPlan();
              Navigator.of(c).pushNamed('Buat rencana');
            },
          )
        else ...[
          ...ongoing.map((p) {
            final restockDays = p.simulation.where((s) => s.needsRestock).length;
            final builtDays = _builtDaysCount(p);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoCard(
                    title: p.name ?? 'Rencana ${p.horizonDays} hari',
                    subtitle: formatDateRange(p.startDate, p.horizonDays),
                    fill: cCanvas,
                    progressLabel: '$builtDays dari ${p.horizonDays} hari disusun',
                    progress: p.horizonDays == 0 ? 0 : builtDays / p.horizonDays,
                    badgeText: restockDays > 0 ? '$restockDays hari butuh restock' : 'Stok cukup',
                    badgeColor: restockDays > 0 ? cDangerSoft : cSoft,
                    badgeTextColor: restockDays > 0 ? cDanger : cSage,
                    onTap: () {
                      vm.selectPlan(p.id);
                      Navigator.of(c).pushNamed('Detail rencana');
                    },
                  ),
                  NeuLink(
                    'Hapus rencana',
                    color: cDanger,
                    onTap: () => showDeletePlanPopup(c, planId: p.id),
                  ),
                ],
              ),
            );
          }),
          const SoftBanner('Hari ini kamu ada jadwal masak. Jangan lupa masak, ya!', kind: SoftBannerKind.sage),
        ],
        gap(20),
        NeuButton('Buat rencana baru', onTap: () {
          vm.startNewPlan();
          Navigator.of(c).pushNamed('Buat rencana');
        }),
        NeuLink('Lihat daftar belanja', onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),
      ],
    );
  }
}


class CreatePlanScreen extends StatelessWidget {
  const CreatePlanScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final horizon = '${vm.horizon} hari';
      final sim = vm.simulation;
      final restockCount = sim.where((s) => s.needsRestock).length;
      final tooFar = vm.horizon >= 7 && restockCount > 0;
    return ScreenShell(
      title: 'Buat rencana',
      back: true,
      children: [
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
        NeuButton('Lihat daftar belanja dulu', primary: false, onTap: () => Navigator.of(c).pushNamed('Daftar belanja')),],
    );
  }
}


class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final days = vm.planDays;
    final active = vm.activeDay;
    final activeLabel = formatDayShort(active);
    final currentEntries = vm.entriesForDay(active);
    final dayIdx = days.indexWhere((day) =>
        day.year == active.year && day.month == active.month && day.day == active.day);
    final daySim = (dayIdx >= 0 && dayIdx < vm.simulation.length) ? vm.simulation[dayIdx] : null;
    final editing = vm.editingPlan;
    final saving = vm.isSavingPlan;
    final removing = vm.isActionBusy('removeMeal');
    return ScreenShell(
      title: editing?.isDraft == true ? 'Edit draf' : 'Rencana',
      back: true,
      children: [
        metaText(formatDateRange(vm.startDate, vm.horizon)),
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
              sectionTitle(formatDayFull(active)),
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
                            IconButton(
                              tooltip: 'Hapus menu $title',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.delete_outline, size: 18, color: cDanger),
                              onPressed: removing
                                  ? null
                                  : () => vm.removeMealFromPlan(active, meal.recipeId),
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
        NeuButton('+ Tambah menu', primary: false, onTap: () => showPickRecipePopup(c)),
        gap(12),
        metaText(
          daySim != null && daySim.shortages.isNotEmpty
              ? 'Kurang ${_shortageText(daySim.shortages)} pada hari ini.'
              : 'Pratinjau tidak mengubah stok sampai kamu tandai sudah dimasak.',
          color: daySim != null && daySim.shortages.isNotEmpty ? cDanger : cBody,
        ),
        gap(18),
        NeuButton('Pratinjau rencana', onTap: () async {
          await vm.refreshSimulation();
          if (c.mounted) Navigator.of(c).pushNamed('Pratinjau rencana');
        }),
        gap(8),
        NeuButton(
          saving ? 'Menyimpan...' : 'Simpan draf',
          primary: false,
          busy: saving,
          onTap: saving
              ? null
              : () async {
                  await vm.saveDraft();
                },
        ),
      ],
    );
  }
}


class PlanPreviewScreen extends StatelessWidget {
  const PlanPreviewScreen({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final sim = vm.simulation;
      final restockCount = sim.where((d) => d.needsRestock).length;
      final saving = vm.isSavingPlan;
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
      return ScreenShell(
        title: 'Pratinjau rencana',
        back: true,
        children: [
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
          restockCount > 0
              ? 'Lihat hari yang bermasalah'
              : (saving ? 'Menyimpan...' : 'Simpan rencana'),
          busy: restockCount == 0 && saving,
          onTap: restockCount > 0
              ? () => Navigator.of(c).pushNamed('Pratinjau — butuh restock')
              : (saving
                  ? null
                  : () async {
                      if (await vm.saveActivePlan() && c.mounted) {
                        Navigator.of(c).pushReplacementNamed('Detail rencana');
                      }
                    }),
        ),
        gap(8),
        NeuButton('Sesuaikan rencana', primary: false, onTap: () => Navigator.of(c).pop()),
        if (restockCount > 0)
          NeuLink(
            saving ? 'Menyimpan...' : 'Simpan rencana',
            onTap: saving
                ? null
                : () async {
                    if (await vm.saveActivePlan() && c.mounted) {
                      Navigator.of(c).pushReplacementNamed('Detail rencana');
                    }
                  },
          ),
      ],
    );
  }
}


class RestockPreviewScreen extends StatelessWidget {
  const RestockPreviewScreen({super.key});

  @override
  Widget build(BuildContext c) {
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
    return ScreenShell(
      title: 'Butuh restock',
      back: true,
      children: [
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
        NeuButton('Kembali ke rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Planner')),],
    );
  }
}


class PlanRejectedScreen extends StatelessWidget {
  const PlanRejectedScreen({super.key});

  @override
  Widget build(BuildContext c) => ScreenShell(
      title: 'Rencana ditolak',
      children: [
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
  );
}


class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext c) {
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
    return ScreenShell(
      title: 'Daftar belanja',
      back: true,
      children: [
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
        NeuButton('Kembali ke rencana', primary: false, onTap: () => Navigator.of(c).pushNamed('Rencana')),],
    );
  }
}


class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final plan = vm.plan;
    final sim = plan?.simulation ?? vm.simulation;
    final restockCount = sim.where((d) => d.needsRestock).length;
    final entries = plan?.entries ?? const <MealPlanEntry>[];
    final builtDays = plan == null ? 0 : _builtDaysCount(plan);
    final dayLabels = plan == null
        ? vm.planDays
        : List.generate(plan.horizonDays, (i) => plan.startDate.add(Duration(days: i)));
    final saving = vm.isSavingPlan;
    return ScreenShell(
      title: 'Detail rencana',
      back: true,
      children: [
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
                } else {
                  vm.setActiveDay(day);
                  showPickRecipePopup(c);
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
        if (entries.isNotEmpty) ...[
          gap(8),
          sectionTitle('Menu terjadwal'),
          gap(8),
          ...entries.map((meal) {
            final isCooked = vm.isMealCooked(meal.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: cSoft, borderRadius: BorderRadius.circular(radiusRow)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vm.titleForRecipe(meal.recipeId), style: AppTheme.rowTitle),
                    gap(2),
                    metaText('${formatDayShort(meal.entryDate)} · ${meal.servings} porsi'),
                    gap(10),
                    NeuButton(
                      isCooked ? 'Sudah ditandai' : 'Tandai sudah dimasak',
                      primary: !isCooked,
                      height: 44,
                      onTap: () {
                        vm.selectRecipe(meal.recipeId);
                        vm.setPortions(meal.servings);
                        vm.selectMealEntry(meal.id);
                        isCooked ? showAlreadyMarkedPopup(c) : showMarkCookedPopup(c);
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
        if (plan != null && plan.isDraft) ...[
          gap(8),
          NeuButton(
            saving ? 'Menyimpan...' : 'Simpan rencana',
            busy: saving,
            onTap: saving
                ? null
                : () async {
                    vm.openPlanInPlanner(plan);
                    await vm.saveActivePlan();
                  },
          ),
        ],
        gap(12),
        Row(
          children: [
            NeuLink('Ubah rencana', onTap: () => showEditPlanPopup(c)),
            if (plan != null) ...[
              const SizedBox(width: 8),
              NeuLink(
                plan.isDraft ? 'Hapus draf' : 'Hapus rencana',
                color: cDanger,
                onTap: () => showDeletePlanPopup(c, planId: plan.id, isDraft: plan.isDraft),
              ),
            ],
          ],
        ),
      ],
    );
  }
}



