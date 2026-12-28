import '../../viewmodels/scope.dart';
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../common.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

void _finishWithToast(BuildContext c) {
  Navigator.of(c).pop();
}

Widget _listening(BuildContext c, List<Widget> Function() build) {
  final vm = AppScope.of(c);
  return ListenableBuilder(
    listenable: vm,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: build(),
    ),
  );
}

List<Widget> _addIngredientFields(BuildContext c) {
  final vm = AppScope.of(c);
  final selectedId = _d(c, 'addSelected', '');
  final selected = vm.ingredientById(selectedId);
  final unitOptions = <String>[
    if (selected != null) selected.baseUnit,
    if (selected?.baseUnit == 'gram') 'kilogram',
    if (selected?.baseUnit == 'mililiter') 'liter',
  ];
  final storedUnit = _d(c, 'addUnit', selected?.baseUnit ?? '');
  final effectiveUnit = unitOptions.contains(storedUnit)
      ? storedUnit
      : (unitOptions.firstOrNull ?? '');
  final quantityText = _d(c, 'addQuantity', '');
  return [
    SelectBox<String>(
      label: 'Bahan dari katalog',
      value: selectedId,
      options: [
        const SelectOption('', 'Pilih bahan'),
        for (final ingredient in vm.ingredients)
          SelectOption(ingredient.id, ingredient.name),
      ],
      onChanged: (v) {
        vm.setDraft('addSelected', v);
        vm.setDraft('addUnit', vm.ingredientById(v)?.baseUnit ?? '');
      },
    ),
    if (vm.error('name').isNotEmpty) ...[
      gap(4),
      metaText(vm.error('name'), color: cDanger, size: 12),
    ],
    gap(12),
    FormBox(
      label: 'Jumlah',
      value: quantityText,
      hint: 'mis. 3',
      keyboardType: TextInputType.number,
      error: vm.error('quantity'),
      onChanged: (v) => vm.setDraft('addQuantity', v),
    ),
    gap(8),
    if (unitOptions.isEmpty)
      metaText('Pilih bahan dulu untuk menentukan satuan.', size: 11.5)
    else
      SelectBox<String>(
        label: 'Satuan',
        value: effectiveUnit,
        options: [for (final unit in unitOptions) SelectOption(unit, unit)],
        onChanged: (v) => vm.setDraft('addUnit', v),
      ),
    gap(8),
    const SoftBanner('Nilai asli dan hasil normalisasi ditampilkan berdampingan di stok.'),
    gap(14),
    NeuButton('Simpan ke stok', onTap: () async {
      vm.setDraft('name', selected?.name ?? '');
      vm.setDraft('quantity', quantityText);
      vm.setDraft('unit', effectiveUnit);
      vm.setDraft('personal', selected?.personal == true ? 'true' : 'false');
      if (await vm.addPantryItem() && c.mounted) {
        vm.setDraft('addSelected', '');
        vm.setDraft('addUnit', '');
        vm.setDraft('addQuantity', '');
        _finishWithToast(c);
      }
    }),
    NeuLink('Bahan tidak ditemukan?', onTap: () {
      Navigator.of(c).pop();
      showAddPersonalDrawer(c);
    }),
  ];
}

List<Widget> _addPersonalFields(BuildContext c) {
  final vm = AppScope.of(c);
  final nameVal = _d(c, 'personalName', '');
  final amountVal = _d(c, 'personalAmount', '');
  return [
    FormBox(
      label: 'Nama bahan',
      value: nameVal,
      hint: 'mis. Saus sambal botolan',
      error: vm.error('personalName'),
      onChanged: (v) => vm.setDraft('personalName', v),
    ),
    gap(12),
    FormBox(
      label: 'Jumlah & satuan',
      value: amountVal,
      hint: 'mis. 1 botol',
      error: vm.error('personalAmount'),
      onChanged: (v) => vm.setDraft('personalAmount', v),
    ),
    gap(12),
    const SoftBanner('Nama yang sama dengan katalog (mis. "madu" / "Madu") dikenali sebagai satu bahan. Satuan tanpa konversi, seperti botol, tetap ditampilkan apa adanya.'),
    gap(10),
    const SoftBanner('Belum ada resep yang pakai ini. Bahan ini tidak menaikkan skor rekomendasi.', kind: SoftBannerKind.danger),
    gap(16),
    NeuButton('Simpan', onTap: () async {
      if (await vm.addPersonalPantryItem(name: nameVal, rawAmount: amountVal) && c.mounted) {
        vm.setDraft('personalName', '');
        vm.setDraft('personalAmount', '');
        _finishWithToast(c);
      }
    }),
    NeuLink('Kembali ke daftar bahan', onTap: () {
      Navigator.of(c).pop();
      showAddIngredientDrawer(c);
    }),
  ];
}

void showAddIngredientDrawer(BuildContext c) {
  showBottomDrawer(
    c,
    title: 'Tambah bahan',
    children: [_listening(c, () => _addIngredientFields(c))],
  );
}

void showAddPersonalDrawer(BuildContext c) {
  showBottomDrawer(
    c,
    title: 'Tambah bahan pribadi',
    children: [_listening(c, () => _addPersonalFields(c))],
  );
}
