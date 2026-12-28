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
  final query = _d(c, 'addIngredientQuery', '');
  final filtered = vm.ingredients
      .where((ingredient) => vm.matchesPantryQuery(query, ingredient.name))
      .toList();
  final unitOptions = selected?.unitOptions ?? const <String>[];
  final storedUnit = _d(c, 'addUnit', selected?.baseUnit ?? '');
  final effectiveUnit = unitOptions.contains(storedUnit)
      ? storedUnit
      : (unitOptions.firstOrNull ?? '');
  final quantityText = _d(c, 'addQuantity', '');
  final saving = vm.isActionBusy('addPantry');
  return [
    metaText('Bahan dari katalog', color: cInk),
    gap(6),
    SearchBox(
      value: query,
      hint: 'Cari bahan (mis. tomat, kangkung)',
      onChanged: (v) => vm.setDraft('addIngredientQuery', v),
    ),
    gap(8),
    if (selected != null) ...[
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: cSoft,
          borderRadius: BorderRadius.circular(radiusChip),
          border: Border.all(color: cAccentStrong),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 18, color: cOnAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${selected.name} (${selected.baseUnit}${selected.personal ? ' · pribadi' : ''})',
                style: AppTheme.body.copyWith(color: cOnAccent, fontWeight: FontWeight.w600),
              ),
            ),
            GestureDetector(
              onTap: () {
                vm.setDraft('addSelected', '');
                vm.setDraft('addUnit', '');
              },
              child: metaText('Ganti', color: cOnAccent, size: 12),
            ),
          ],
        ),
      ),
      gap(10),
    ] else ...[
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 196),
        child: filtered.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    metaText('Bahan "${query.trim()}" tidak ditemukan di katalog.'),
                    NeuLink('Tambah sebagai bahan pribadi', onTap: () {
                      vm.setDraft('personalName', query.trim());
                      Navigator.of(c).pop();
                      showAddPersonalDrawer(c);
                    }),
                  ],
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (_, index) {
                  final ingredient = filtered[index];
                  return Material(
                    color: cSurface,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        vm.setDraft('addSelected', ingredient.id);
                        vm.setDraft('addUnit', ingredient.baseUnit);
                        vm.setDraft('addIngredientQuery', '');
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0x142B2620)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                ingredient.name,
                                style: AppTheme.body.copyWith(color: cInk, fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            metaText(
                              ingredient.personal ? '${ingredient.baseUnit} · pribadi' : ingredient.baseUnit,
                              size: 11.5,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      gap(6),
    ],
    if (vm.error('name').isNotEmpty) ...[
      gap(4),
      metaText(vm.error('name'), color: cDanger, size: 12),
    ],
    gap(8),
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
    NeuButton(
      saving ? 'Menyimpan...' : 'Simpan ke stok',
      busy: saving,
      onTap: saving
          ? null
          : () async {
              vm.setDraft('name', selected?.name ?? '');
              vm.setDraft('quantity', quantityText);
              vm.setDraft('unit', effectiveUnit);
              vm.setDraft('personal', selected?.personal == true ? 'true' : 'false');
              if (await vm.addPantryItem() && c.mounted) {
                vm.setDraft('addSelected', '');
                vm.setDraft('addUnit', '');
                vm.setDraft('addQuantity', '');
                vm.setDraft('addIngredientQuery', '');
                _finishWithToast(c);
              }
            },
    ),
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
  final saving = vm.isActionBusy('addPantry');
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
    NeuButton(
      saving ? 'Menyimpan...' : 'Simpan',
      busy: saving,
      onTap: saving
          ? null
          : () async {
              if (await vm.addPersonalPantryItem(name: nameVal, rawAmount: amountVal) && c.mounted) {
                vm.setDraft('personalName', '');
                vm.setDraft('personalAmount', '');
                _finishWithToast(c);
              }
            },
    ),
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
