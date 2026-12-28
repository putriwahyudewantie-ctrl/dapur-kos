import 'package:flutter/material.dart';

import '../../utils/format.dart';
import '../../viewmodels/scope.dart';
import '../common.dart';
import 'popups.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

Future<void> showEditIngredientPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const EditIngredientSheet());

Future<void> showDeleteIngredientPopup(BuildContext c) =>
    showAppPopup(c, builder: (_) => const DeleteIngredientDialog());

class EditIngredientSheet extends StatelessWidget {
  const EditIngredientSheet({super.key});

  @override
  Widget build(BuildContext c) {
    final vm = AppScope.of(c);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final item = vm.selectedIngredient;
        if (item == null) {
          return SheetScaffold(title: 'Ubah bahan', height: 260, children: [metaText('Bahan tidak ditemukan.')]);
        }
        final quantity = _d(c, 'editQuantity', formatQuantity(item.quantity));
        final unit = _d(c, 'editUnit', item.unit);
        final unitSet = <String>{
          item.unit,
          item.baseUnit,
          ...?vm.ingredientById(item.ingredientId)?.unitOptions,
        };
        final unitOptions = unitSet.toList();
        final saving = vm.isActionBusy('updatePantry');
        return SheetScaffold(
          title: 'Ubah ${item.name}',
          height: 440,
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
            NeuButton(
              saving ? 'Menyimpan...' : 'Simpan perubahan',
              busy: saving,
              onTap: saving
                  ? null
                  : () async {
                      if (await vm.updatePantryItem(
                        item.id,
                        quantityText: quantity,
                        unitText: unitOptions.contains(unit) ? unit : unitOptions.first,
                      ) && c.mounted) {
                        Navigator.of(c).pop();
                      }
                    },
            ),
          ],
        );
      },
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
    final deleting = vm.isActionBusy('deletePantry');
    return ConfirmDialog(
      title: 'Hapus ${item?.name ?? 'bahan'} dari stok?',
      body: 'Bahan ini dipakai $usage resep. Rencana yang sudah dibuat tidak berubah.',
      secondary: 'Batal',
      primary: deleting ? 'Menghapus...' : 'Hapus',
      dangerPrimary: true,
      onPrimary: deleting
          ? null
          : () async {
              if (item != null) await vm.deletePantryItem(item.id);
              if (c.mounted) Navigator.of(c).pop();
            },
    );
  }
}
