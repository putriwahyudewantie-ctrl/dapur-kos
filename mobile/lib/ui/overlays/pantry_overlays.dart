import 'package:flutter/material.dart';

import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import '../screen_shell.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

class EditIngredientSheet extends StatelessWidget {
  const EditIngredientSheet({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      if (item == null) {
        return OverlayShell(
          kind: OverlayKind.sheet,
          children: [SheetScaffold(title: 'Ubah bahan', height: 260, children: [metaText('Bahan tidak ditemukan.')])],
        );
      }
      final quantity = _d(c, 'editQuantity', formatQuantity(item.quantity));
      final unit = _d(c, 'editUnit', item.unit);
      final unitOptions = <String>[
        item.unit,
        if (item.baseUnit != item.unit) item.baseUnit,
      ];
      return OverlayShell(
        kind: OverlayKind.sheet,
        children: [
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
        ),],
    );
  }
}


class DeleteIngredientDialog extends StatelessWidget {
  const DeleteIngredientDialog({super.key});

  @override
  Widget build(BuildContext c) {
      final vm = AppScope.of(c);
      final item = vm.selectedIngredient;
      final usage = item == null ? 0 : vm.recipeUsageCount(item.ingredientId);
    return OverlayShell(
      kind: OverlayKind.dialog,

      children: [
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
        ),],
    );
  }
}


class StockSavedToast extends StatelessWidget {
  const StockSavedToast({super.key});

  @override
  Widget build(BuildContext c) => OverlayShell(
      kind: OverlayKind.toast,

      children: [ToastPill(message: AppScope.of(c).toast.isEmpty ? 'Stok tersimpan.' : AppScope.of(c).toast)],
  );
}
