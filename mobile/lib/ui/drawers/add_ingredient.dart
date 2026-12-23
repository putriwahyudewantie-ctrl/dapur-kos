import 'package:flutter/material.dart';

import '../../viewmodels/app_viewmodel.dart';
import '../common.dart';

String _d(BuildContext c, String key, String fallback) {
  final v = AppScope.of(c).draft(key);
  return v.isEmpty ? fallback : v;
}

void _finishWithToast(BuildContext c) {
  Navigator.of(c).pop();
  Navigator.of(c).pushNamed('Stok tersimpan');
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
  final selected = _d(c, 'addSelected', 'Tomat');
  final defaultUnit = AppViewModel.defaultUnitByName[selected] ?? 'buah';
  final unit = _d(c, 'addUnit', defaultUnit);
  final amountText = _d(c, 'addAmount', '3');
  final parsedAmount = double.tryParse(amountText.replaceAll(',', '.')) ?? 3;
  final unitOptions = defaultUnit == 'gram' ? const ['gram'] : [defaultUnit, 'gram'];
  final weightHint = vm.estimateWeightLabel(parsedAmount, unit);
  return [
    SelectBox<String>(
      label: 'Bahan dari katalog',
      value: selected,
      options: [for (final name in AppViewModel.catalogIngredients) SelectOption(name, name)],
      onChanged: (v) {
        vm.setDraft('addSelected', v);
        vm.setDraft('addUnit', AppViewModel.defaultUnitByName[v] ?? 'buah');
      },
    ),
    gap(12),
    FormBox(
      label: 'Jumlah',
      value: amountText,
      keyboardType: TextInputType.number,
      error: vm.error('amount'),
      onChanged: (v) => vm.setDraft('addAmount', v),
    ),
    gap(8),
    SelectBox<String>(
      label: 'Satuan',
      value: unitOptions.contains(unit) ? unit : unitOptions.first,
      options: [for (final u in unitOptions) SelectOption(u, u)],
      onChanged: (v) => vm.setDraft('addUnit', v),
    ),
    gap(4),
    metaText('Opsional: $amountText $unit $weightHint (perkiraan)', size: 11.5),
    gap(12),
    const SoftBanner('Pakai satuan yang kamu lihat di dapur. Berat hanya perkiraan untuk menghitung.'),
    gap(14),
    NeuButton('Simpan ke stok', onTap: () {
      vm.setDraft('name', selected);
      vm.setDraft('amount', amountText);
      vm.setDraft('unit', unitOptions.contains(unit) ? unit : unitOptions.first);
      vm.setDraft('personal', 'false');
      vm.addPantryItem();
      if (vm.error('name').isEmpty && vm.error('amount').isEmpty && vm.error('unit').isEmpty) {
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
  final nameVal = _d(c, 'personalName', 'Saus sambal botolan');
  final amountVal = _d(c, 'personalAmount', '1 botol');
  final normalized = vm.normalizeName(nameVal);
  return [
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
