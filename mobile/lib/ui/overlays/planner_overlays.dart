import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import 'popups.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

Future<void> showAddToPlanPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const AddToPlanSheet());

Future<void> showPickRecipePopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const PickRecipeSheet());

Future<void> showEditPlanPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const EditPlanSheet());

Future<void> showDeletePlanPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const DeletePlanDialog());

Future<void> showMarkCookedPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const MarkCookedDialog());

Future<void> showAlreadyMarkedPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const AlreadyMarkedDialog());

Future<void> showUndoCookPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const UndoCookDialog());

Future<void> showStockAfterCookPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const StockAfterCookSheet());

class AddToPlanSheet extends StatelessWidget {
  const AddToPlanSheet({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final recipe = vm.selectedRecipe;
        final days = vm.planDays.take(3).toList();
        final dayLabel = _d(c, 'addDay', formatDayShort(vm.activeDay));
        final selectedDay = days.firstWhere(
          (day) => formatDayShort(day) == dayLabel,
          orElse: () => days.first,
        );
        if (recipe == null || days.isEmpty) {
          return SheetScaffold(title: 'Tambah ke rencana', height: 280, children: [
            metaText('Pilih resep terlebih dahulu.'),
          ]);
        }
        return SheetScaffold(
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
                Navigator.of(c).pop();
              }
            }),
          ],
        );
      },
    );
  }
}

class PickRecipeSheet extends StatelessWidget {
  const PickRecipeSheet({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final query = vm.draft('plannerQuery');
        final list = vm.searchRecipes(query);
        return SheetScaffold(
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
                    if (await vm.addMealToPlan(vm.activeDay, r.id) && c.mounted) {
                      Navigator.of(c).pop();
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class EditPlanSheet extends StatelessWidget {
  const EditPlanSheet({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final nameVal = _d(c, 'planName', vm.plan?.name ?? 'Rencana ${vm.horizon} hari');
        final builtDays = vm.plan == null
            ? 0
            : vm.plan!.entries.map((e) =>
                '${e.entryDate.year}-${e.entryDate.month}-${e.entryDate.day}').toSet().length;
        return SheetScaffold(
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
            NeuButton('Buka rencana', primary: false, onTap: () {
              Navigator.of(c).pop();
              Navigator.of(c).pushNamed('Planner');
            }),
            gap(8),
            NeuButton('Simpan perubahan', onTap: () async {
              if (await vm.savePlan(newName: nameVal) && c.mounted) {
                Navigator.of(c).pop();
              }
            }),
          ],
        );
      },
    );
  }
}

class DeletePlanDialog extends StatelessWidget {
  const DeletePlanDialog({super.key});

  @override
  Widget build(BuildContext c) => ConfirmDialog(
        title: 'Hapus rencana ini?',
        body: 'Rencana dihapus. Stok dan riwayat masak tetap tersimpan.',
        secondary: 'Batal',
        primary: 'Hapus',
        dangerPrimary: true,
        onPrimary: () async {
          await AppScope.of(c).deletePlan();
          if (c.mounted) Navigator.of(c).pop();
        },
      );
}

class MarkCookedDialog extends StatelessWidget {
  const MarkCookedDialog({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final recipe = vm.selectedRecipe;
    final preview = recipe == null
        ? ''
        : recipe.ingredients.take(3).map((i) => '${i.name} ${formatAmountUnit(i.quantity, i.unit)}').join(' · ');
    return ConfirmDialog(
      title: 'Tandai sudah dimasak?',
      body: '${recipe?.title ?? 'Resep'} · ${vm.portions} porsi. $preview. Stok dipotong sekali untuk pencatatan ini.',
      secondary: 'Batal',
      primary: 'Tandai & potong',
      onPrimary: () async {
        final ok = await vm.markCooked(recipeOverride: recipe, portionsOverride: vm.portions);
        if (!c.mounted) return;
        Navigator.of(c).pop();
        if (ok) showStockAfterCookPopup(c);
      },
    );
  }
}

class AlreadyMarkedDialog extends StatelessWidget {
  const AlreadyMarkedDialog({super.key});

  @override
  Widget build(BuildContext c) => ConfirmDialog(
        title: 'Menu ini sudah ditandai.',
        body: 'Stok tidak dipotong dua kali. Pencatatan tersimpan di riwayat masak.',
        secondary: 'Lihat riwayat',
        primary: 'Mengerti',
        onSecondary: () {
          Navigator.of(c).pop();
          Navigator.of(c).pushNamed('Riwayat masak');
        },
        onPrimary: () => Navigator.of(c).pop(),
      );
}

class UndoCookDialog extends StatelessWidget {
  const UndoCookDialog({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final log = vm.selectedCookLog;
    return ConfirmDialog(
      title: 'Batalkan catatan?',
      body: log == null
          ? 'Stok yang sudah dipotong akan dikembalikan sekali ini.'
          : 'Catatan "${vm.titleForRecipe(log.recipeId ?? '')}" akan dibatalkan dan stok yang dipotong dikembalikan sekali ini.',
      secondary: 'Batal',
      primary: 'Batalkan',
      dangerPrimary: true,
      onPrimary: () async {
        if (log != null) await vm.undoCook(log.id);
        if (c.mounted) Navigator.of(c).pop();
      },
    );
  }
}

class StockAfterCookSheet extends StatelessWidget {
  const StockAfterCookSheet({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    final items = vm.lastCookItems;
    final rows = items
        .map((i) => [
              i.name,
              formatAmountUnit(i.amount, i.unit),
              formatAmountUnit(i.amountBase, i.baseUnit),
            ])
        .toList();
    return SheetScaffold(
      title: 'Stok sudah dipotong',
      height: 480,
      children: [
        const SoftBanner('Dipotong sekali. Menandai lagi tidak memotong dua kali.', kind: SoftBannerKind.sage),
        gap(16),
        DataTableBlock(
          headers: const ['Bahan', 'Dipotong', 'Satuan dasar'],
          rows: rows.isEmpty ? const [['—', '—', '—']] : rows,
        ),
        gap(18),
        NeuButton('Mengerti', primary: false, onTap: () => Navigator.of(c).pop()),
      ],
    );
  }
}
