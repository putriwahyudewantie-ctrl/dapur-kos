import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dapur_kos_mobile/main.dart';
import 'package:dapur_kos_mobile/viewmodels/app_viewmodel.dart';

void main() {
  testWidgets('Splash menampilkan wordmark dan tombol Mulai', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());

    expect(find.text('Dapur Kos'), findsWidgets);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('Tombol Mulai membuka halaman Masuk', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Lupa kata sandi?'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
  });

  testWidgets('Lupa kata sandi membuka toast terkirim', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'nadia@kos.id');
    await tester.tap(find.text('Kirim tautan'));
    await tester.pumpAndSettle();

    expect(find.text('Tautan reset dikirim ke emailmu.'), findsOneWidget);
  });

  testWidgets('Kolom kosong memunculkan peringatan', (WidgetTester tester) async {
    final vm = AppViewModel();
    vm.setDraft('name', '');
    expect(vm.validate(['name']), isFalse);
    expect(vm.error('name'), 'Kolom ini belum diisi.');
  });

  test('ViewModel: tambah dan hapus stok', () {
    final vm = AppViewModel();
    final before = vm.pantry.length;
    vm.setDraft('name', 'Bahan baru');
    vm.setDraft('amount', '1');
    vm.setDraft('unit', 'buah');
    vm.addPantryItem();
    expect(vm.pantry.length, before + 1);
    vm.deletePantryItem('Bahan baru');
    expect(vm.pantry.length, before);
  });

  test('ViewModel: undo catatan masak dan hapus rencana', () {
    final vm = AppViewModel();
    expect(vm.plan, isNotNull);
    vm.undoCook('1');
    expect(vm.cookedLogs.first.undone, isTrue);
    vm.deletePlan();
    expect(vm.plan, isNull);
  });

  test('ViewModel: favorit per akun mengubah count global tanpa menggeser urutan rekomendasi', () {
    final vm = AppViewModel();
    final order = vm.recipes.map((r) => r.name).toList();
    expect(vm.featuredRecipe.name, 'Pancake Pisang Madu');
    expect(vm.favoriteCount('Pancake Pisang Madu'), 12);

    vm.toggleFavorite('Pancake Pisang Madu');
    expect(vm.isFavorite('Pancake Pisang Madu'), isTrue);
    expect(vm.favoriteCount('Pancake Pisang Madu'), 13);

    vm.toggleFavorite('Pancake Pisang Madu');
    expect(vm.isFavorite('Pancake Pisang Madu'), isFalse);
    expect(vm.favoriteCount('Pancake Pisang Madu'), 12);
    expect(vm.recipes.map((r) => r.name).toList(), order);
  });

  testWidgets('Masuk dengan email belum terdaftar membuka layar error', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'baru@kos.id');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    expect(find.text('Email ini belum terdaftar.'), findsOneWidget);
  });

  testWidgets('Daftar dengan email sudah dipakai membuka layar error', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'nadia@kos.id');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
    await tester.tap(find.text('Buat akun'));
    await tester.pumpAndSettle();

    expect(find.text('Email ini sudah terdaftar.'), findsOneWidget);
  });

  testWidgets('Lima route edge/error terhubung dan menampilkan isinya', (WidgetTester tester) async {
    await tester.pumpWidget(const DapurKosApp());
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    const cases = {
      'Masuk — email belum terdaftar': 'Email ini belum terdaftar.',
      'Daftar — email sudah dipakai': 'Email ini sudah terdaftar.',
      'Stok — cari bahan': 'Alias → Tomat',
      'Stok — habis': 'bahan sudah habis',
      'Rekomendasi kosong': 'Belum ada resep yang cocok.',
    };
    for (final entry in cases.entries) {
      nav.pushNamed(entry.key);
      await tester.pumpAndSettle();
      expect(find.textContaining(entry.value), findsWidgets, reason: entry.key);
      nav.pop();
      await tester.pumpAndSettle();
    }
  });
}
