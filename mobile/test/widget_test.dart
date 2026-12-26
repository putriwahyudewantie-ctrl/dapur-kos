import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dapur_kos_mobile/data/auth_repository.dart';
import 'package:dapur_kos_mobile/main.dart';
import 'package:dapur_kos_mobile/ui/screens.dart';
import 'package:dapur_kos_mobile/viewmodels/app_viewmodel.dart';

class _OfflineAuthRepository extends AuthRepository {
  @override
  Future<void> clearToken() async {}

  @override
  Future<AuthSessionInfo> sessionInfo() async =>
      throw const AuthFailure('Belum ada sesi.', code: 'unauthorized');

  @override
  Future<AuthUser> login({required String email, required String password}) async =>
      throw const AuthFailure('Email ini belum terdaftar.', code: 'unauthorized');

  @override
  Future<AuthUser> register({required String email, required String password, String? name}) async =>
      throw const AuthFailure('Email ini sudah terdaftar.', code: 'conflict');

  @override
  Future<void> requestPasswordReset(String email) async {}
}

Widget _offlineApp() => DapurKosApp(viewModel: AppViewModel(authRepository: _OfflineAuthRepository()));

Future<void> _pumpOfflineApp(WidgetTester tester) async {
  await tester.pumpWidget(_offlineApp());
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('Splash menampilkan wordmark dan tombol Mulai', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);

    expect(find.text('Dapur Kos'), findsWidgets);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
  });

  testWidgets('Tombol Mulai membuka halaman Masuk tanpa auto-login', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository());
    await tester.pumpWidget(DapurKosApp(viewModel: vm));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();

    expect(vm.loggedIn, isFalse);
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Lupa kata sandi?'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
  });

  testWidgets('Lupa kata sandi membuka toast terkirim', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'name@example.com');
    await tester.tap(find.text('Kirim tautan'));
    await tester.pumpAndSettle();

    expect(find.text('Jika email terdaftar, tautan reset akan dikirim.'), findsOneWidget);
  });

  testWidgets('Kolom kosong memunculkan peringatan', (WidgetTester tester) async {
    final vm = AppViewModel();
    vm.setDraft('name', '');
    expect(vm.validate(['name']), isFalse);
    expect(vm.error('name'), 'Kolom ini belum diisi.');
  });

  test('ViewModel: tambah, ubah, dan hapus stok', () {
    final vm = AppViewModel();
    final before = vm.pantry.length;
    vm.setDraft('name', 'Bahan baru');
    vm.setDraft('amount', '1');
    vm.setDraft('unit', 'buah');
    vm.addPantryItem();
    expect(vm.pantry.length, before + 1);

    vm.selectIngredient('Tomat');
    expect(vm.updatePantryItem('Tomat', amountText: '5', unitText: 'buah'), isTrue);
    final tomat = vm.pantry.firstWhere((p) => p.name == 'Tomat');
    expect(tomat.name, 'Tomat');
    expect(tomat.amount, 5);

    vm.deletePantryItem('Bahan baru');
    expect(vm.pantry.length, before);
  });

  test('ViewModel: tambah bahan pribadi mem-parse angka dan satuan', () {
    final vm = AppViewModel();
    expect(vm.addPersonalPantryItem(name: 'Kecap manis', rawAmount: '2 botol'), isTrue);
    final item = vm.pantry.firstWhere((p) => p.name == 'Kecap manis');
    expect(item.amount, 2);
    expect(item.unit, 'botol');
    expect(item.personal, isTrue);
  });

  test('ViewModel: markCooked idempoten per entry dan undo mengembalikan stok', () {
    final vm = AppViewModel();
    final telurBefore = vm.pantry.firstWhere((p) => p.name == 'Telur').amount;
    final kangkungBefore = vm.pantry.firstWhere((p) => p.name == 'Kangkung').amount;

    vm.selectRecipe('Telur Dadar Sayur');
    expect(vm.markCooked(mealEntryId: 'm1', portionsOverride: 2), isTrue);
    expect(vm.markCooked(mealEntryId: 'm1', portionsOverride: 2), isFalse);

    final telurAfter = vm.pantry.firstWhere((p) => p.name == 'Telur').amount;
    final kangkungAfter = vm.pantry.firstWhere((p) => p.name == 'Kangkung').amount;
    expect(telurAfter, telurBefore - 2);
    expect(kangkungAfter, kangkungBefore - 1);

    final newLogId = vm.cookedLogs.first.id;
    vm.undoCook(newLogId);
    expect(vm.pantry.firstWhere((p) => p.name == 'Telur').amount, telurBefore);
    expect(vm.pantry.firstWhere((p) => p.name == 'Kangkung').amount, kangkungBefore);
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
    await _pumpOfflineApp(tester);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'baru@kos.id');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    expect(find.text('Email ini belum terdaftar.'), findsOneWidget);
  });

  testWidgets('Daftar dengan email sudah dipakai membuka layar error', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belum punya akun? Daftar sekarang'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Dewi');
    await tester.enterText(find.byType(TextField).at(1), 'name@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'rahasia123');
    await tester.enterText(find.byType(TextField).at(3), 'rahasia123');
    await tester.tap(find.text('Setuju untuk menyimpan data stok saya'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Buat akun'));
    await tester.tap(find.text('Buat akun'));
    await tester.pumpAndSettle();

    expect(find.text('Email ini sudah terdaftar.'), findsOneWidget);
  });

  testWidgets('Seluruh route dapat dirender tanpa exception', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));

    for (final route in screens.keys) {
      if (route == 'Splash') continue;
      nav.pushNamed(route);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'Exception di route: $route');
      nav.pop();
      await tester.pump();
    }
  });

  testWidgets('Cari resep inline memfilter nama dan detail resep menampilkan Langkah', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Resep');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'pisang');
    await tester.pumpAndSettle();
    expect(find.text('Hasil pencarian'), findsOneWidget);
    expect(find.text('Pancake Pisang Madu'), findsOneWidget);
    expect(find.text('Pisang Goreng'), findsOneWidget);
    expect(find.text('Telur Dadar Sayur'), findsNothing);

    await tester.tap(find.text('Pancake Pisang Madu'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah'), findsOneWidget);
  });

  testWidgets('Cari stok inline mengenali alias dan punya tombol hapus pencarian', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'baput');
    await tester.pumpAndSettle();
    expect(find.text('Bawang putih'), findsOneWidget);
    expect(find.text('Tomat'), findsNothing);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('Tomat'), findsOneWidget);
  });

  testWidgets('Route edge/error terhubung dan menampilkan isinya', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    const cases = {
      'Masuk — email belum terdaftar': 'Email ini belum terdaftar.',
      'Daftar — email sudah dipakai': 'Email ini sudah terdaftar.',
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
