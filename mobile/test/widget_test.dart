import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dapur_kos_mobile/data/api_client.dart';
import 'package:dapur_kos_mobile/data/auth_repository.dart';
import 'package:dapur_kos_mobile/data/domain_repository.dart';
import 'package:dapur_kos_mobile/data/models.dart';
import 'package:dapur_kos_mobile/main.dart';
import 'package:dapur_kos_mobile/ui/common.dart';
import 'package:dapur_kos_mobile/ui/routes.dart';
import 'package:dapur_kos_mobile/viewmodels/app_viewmodel.dart';

class _OfflineAuthRepository extends AuthRepository {
  int sessionInfoCalls = 0;

  @override
  Future<bool> hasToken() async => false;

  @override
  Future<void> clearToken() async {}

  @override
  Future<AuthSessionInfo> sessionInfo() async {
    sessionInfoCalls++;
    throw const AuthFailure('Belum ada sesi.', code: 'no_session');
  }

  @override
  Future<AuthUser> login({required String email, required String password}) async =>
      throw const AuthFailure('Email ini belum terdaftar.', code: 'unauthorized');

  @override
  Future<AuthUser> register({required String email, required String password, String? name}) async =>
      throw const AuthFailure('Email ini sudah terdaftar.', code: 'conflict');

  @override
  Future<void> requestPasswordReset(String email) async {}
}

class _LoginAuthRepository extends _OfflineAuthRepository {
  bool tokenPresent = false;

  @override
  Future<bool> hasToken() async => tokenPresent;

  @override
  Future<AuthSessionInfo> sessionInfo() async => AuthSessionInfo(
        user: const AuthUser(
          id: 'user-1',
          email: 'koki@example.com',
          name: 'Koki',
          emailVerified: true,
        ),
        session: AuthSession(
          id: 'session-1',
          createdAt: DateTime(2026),
          expiresAt: DateTime(2027),
        ),
      );

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    tokenPresent = true;
    return (await sessionInfo()).user;
  }

  @override
  Future<AuthUser> register({required String email, required String password, String? name}) async =>
      login(email: email, password: password);
}

class _FakeDomainRepository implements DomainRepository {
  final List<Ingredient> _ingredients = [
    const Ingredient(id: 'ing-telur', name: 'Telur', baseUnit: 'butir', personal: false),
    const Ingredient(id: 'ing-kangkung', name: 'Kangkung', baseUnit: 'gram', personal: false, availableUnits: ['gram', 'iket', 'kilogram']),
    const Ingredient(id: 'ing-wortel', name: 'Wortel', baseUnit: 'buah', personal: false),
    const Ingredient(id: 'ing-baput', name: 'Bawang putih', baseUnit: 'siung', personal: false),
    const Ingredient(id: 'ing-cabe', name: 'Cabe', baseUnit: 'buah', personal: false),
    const Ingredient(id: 'ing-tahu', name: 'Tahu', baseUnit: 'potong', personal: false),
    const Ingredient(id: 'ing-tomat', name: 'Tomat', baseUnit: 'buah', personal: false),
    const Ingredient(id: 'ing-nasi', name: 'Nasi', baseUnit: 'gram', personal: false),
    const Ingredient(id: 'ing-kecap', name: 'Kecap', baseUnit: 'mililiter', personal: false),
    const Ingredient(id: 'ing-terigu', name: 'Terigu', baseUnit: 'gram', personal: false),
    const Ingredient(id: 'ing-pisang', name: 'Pisang', baseUnit: 'buah', personal: false),
    const Ingredient(id: 'ing-susu', name: 'Susu', baseUnit: 'mililiter', personal: false),
    const Ingredient(id: 'ing-mentega', name: 'Mentega', baseUnit: 'gram', personal: false),
    const Ingredient(id: 'ing-madu', name: 'Madu', baseUnit: 'mililiter', personal: false),
  ];

  final List<PantryItem> _pantry = [
    const PantryItem(id: 'p-tomat', ingredientId: 'ing-tomat', name: 'Tomat', quantity: 3, unit: 'buah', quantityBase: 3, baseUnit: 'buah', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-kangkung', ingredientId: 'ing-kangkung', name: 'Kangkung', quantity: 1, unit: 'iket', quantityBase: 100, baseUnit: 'gram', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-ayam', ingredientId: 'ing-ayam', name: 'Ayam', quantity: 2, unit: 'potong', quantityBase: 2, baseUnit: 'potong', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-tahu', ingredientId: 'ing-tahu', name: 'Tahu', quantity: 3, unit: 'potong', quantityBase: 3, baseUnit: 'potong', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-telur', ingredientId: 'ing-telur', name: 'Telur', quantity: 6, unit: 'butir', quantityBase: 6, baseUnit: 'butir', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-baput', ingredientId: 'ing-baput', name: 'Bawang putih', quantity: 5, unit: 'siung', quantityBase: 5, baseUnit: 'siung', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-wortel', ingredientId: 'ing-wortel', name: 'Wortel', quantity: 4, unit: 'buah', quantityBase: 4, baseUnit: 'buah', personal: false, status: 'Aman'),
    const PantryItem(id: 'p-madu', ingredientId: 'ing-madu', name: 'Madu', quantity: 0, unit: 'g', quantityBase: 0, baseUnit: 'mililiter', personal: false, status: 'Habis'),
    const PantryItem(id: 'p-sambal', ingredientId: 'ing-sambal', name: 'Saus sambal botolan', quantity: 0, unit: 'botol', quantityBase: 0, baseUnit: 'botol', personal: true, status: 'Habis'),
  ];

  final Map<String, int> _favoriteCounts = {
    'r-pancake': 12,
    'r-dadar': 9,
    'r-tahu': 7,
    'r-nasi': 4,
  };
  final Set<String> _favorites = {};
  late List<Recipe> _recipes;
  late List<RecipeSummary> _featuredRecipes;
  late List<MealPlan> _plans;
  late List<CookedLog> _cookedLogs;
  final Profile _profile = const Profile(
    id: 'user-1',
    name: 'Dewantie',
    email: 'name@example.com',
    emailVerified: true,
  );

  _FakeDomainRepository({this.saveDelay = Duration.zero}) {
    _recipes = [
      _recipe('r-dadar', 'Telur Dadar Sayur', 2, [
        ('ing-telur', 'Telur', 2.0, 'butir', 2.0, 'butir'),
        ('ing-kangkung', 'Kangkung', 1.0, 'iket', 100.0, 'gram'),
        ('ing-wortel', 'Wortel', 1.0, 'buah', 1.0, 'buah'),
        ('ing-baput', 'Bawang putih', 2.0, 'siung', 2.0, 'siung'),
        ('ing-cabe', 'Cabe', 2.0, 'buah', 0.0, 'buah'),
      ], ['Kocok telur.', 'Tumis sampai matang.']),
      _recipe('r-tahu', 'Tumis Tahu Tomat', 2, [
        ('ing-tahu', 'Tahu', 3.0, 'potong', 3.0, 'potong'),
        ('ing-tomat', 'Tomat', 3.0, 'buah', 3.0, 'buah'),
        ('ing-cabe', 'Cabe', 2.0, 'buah', 0.0, 'buah'),
        ('ing-baput', 'Bawang putih', 2.0, 'siung', 2.0, 'siung'),
        ('ing-kangkung', 'Kangkung', 1.0, 'iket', 100.0, 'gram'),
      ], ['Potong tahu dan tomat.', 'Masak sampai matang.']),
      _recipe('r-nasi', 'Nasi Goreng Bawang', 2, [
        ('ing-nasi', 'Nasi', 100.0, 'gram', 0.0, 'gram'),
        ('ing-telur', 'Telur', 1.0, 'butir', 1.0, 'butir'),
        ('ing-baput', 'Bawang putih', 3.0, 'siung', 3.0, 'siung'),
        ('ing-cabe', 'Cabe', 2.0, 'buah', 0.0, 'buah'),
        ('ing-kecap', 'Kecap', 2.0, 'sdm', 0.0, 'sdm'),
      ], ['Tumis bawang putih dan cabe.', 'Bumbui kecap.']),
      _recipe('r-pancake', 'Pancake Pisang Madu', 3, [
        ('ing-terigu', 'Terigu', 100.0, 'gram', 0.0, 'gram'),
        ('ing-pisang', 'Pisang', 2.0, 'buah', 0.0, 'buah'),
        ('ing-telur', 'Telur', 1.0, 'butir', 1.0, 'butir'),
        ('ing-susu', 'Susu', 100.0, 'mililiter', 0.0, 'mililiter'),
        ('ing-mentega', 'Mentega', 20.0, 'gram', 0.0, 'gram'),
        ('ing-madu', 'Madu', 2.0, 'sdm', 0.0, 'sdm'),
      ], ['Campur terigu dan susu.', 'Panggang sampai keemasan.']),
    ];
    _featuredRecipes = _recipes
        .map((r) => RecipeSummary(
              id: r.id,
              title: r.title,
              servings: r.servings,
              sourceReference: null,
              favoriteCount: r.favoriteCount,
              isFavorite: r.isFavorite,
            ))
        .toList();
    final start = DateTime(2026, 12, 22);
    _plans = [
      MealPlan(
        id: 'plan-1',
        name: 'Rencana 5 hari',
        startDate: start,
        horizonDays: 5,
        entries: [
          MealPlanEntry(id: 'm1', entryDate: start, recipeId: 'r-dadar', servings: 2),
          MealPlanEntry(id: 'm2', entryDate: start.add(const Duration(days: 1)), recipeId: 'r-tahu', servings: 2),
          MealPlanEntry(id: 'm3', entryDate: start.add(const Duration(days: 2)), recipeId: 'r-nasi', servings: 2),
        ],
        simulation: [
          PlanDay(entryDate: start, recipeIds: const ['r-dadar'], needsRestock: false, shortages: const []),
          PlanDay(entryDate: start.add(const Duration(days: 1)), recipeIds: const ['r-tahu'], needsRestock: false, shortages: const []),
          PlanDay(entryDate: start.add(const Duration(days: 2)), recipeIds: const ['r-nasi'], needsRestock: true, shortages: const [
            Shortage(ingredientId: 'ing-nasi', name: 'Nasi', needed: 100, available: 0, shortage: 100, unit: 'gram'),
          ]),
          PlanDay(entryDate: start.add(const Duration(days: 3)), recipeIds: const [], needsRestock: false, shortages: const []),
          PlanDay(entryDate: start.add(const Duration(days: 4)), recipeIds: const [], needsRestock: false, shortages: const []),
        ],
      ),
    ];
    _cookedLogs = [
      CookedLog(
        id: '1',
        recipeId: 'r-dadar',
        mealPlanEntryId: null,
        servings: 2,
        cookedAt: DateTime(2026, 12, 22, 18),
        undoneAt: null,
        items: const [
          CookedLogItem(ingredientId: 'ing-telur', name: 'Telur', amount: 2, unit: 'butir', amountBase: 2, baseUnit: 'butir'),
          CookedLogItem(ingredientId: 'ing-kangkung', name: 'Kangkung', amount: 1, unit: 'iket', amountBase: 100, baseUnit: 'gram'),
        ],
      ),
    ];
  }

  Recipe _recipe(
    String id,
    String title,
    int servings,
    List<(String, String, double, String, double, String)> rows,
    List<String> steps,
  ) {
    final ingredients = rows
        .map((row) => RecipeIngredient(
              ingredientId: row.$1,
              name: row.$2,
              quantity: row.$3,
              unit: row.$4,
              availableQuantity: row.$5,
              availableUnit: row.$6,
              available: row.$5 > 0,
            ))
        .toList();
    final missing = ingredients.where((i) => !i.available).map((i) => i.name).toList();
    return Recipe(
      id: id,
      title: title,
      servings: servings,
      sourceReference: null,
      favoriteCount: _favoriteCounts[id] ?? 0,
      isFavorite: _favorites.contains(id),
      score: (ingredients.length - missing.length) / ingredients.length,
      availableIngredients: ingredients.length - missing.length,
      totalIngredients: ingredients.length,
      missingIngredients: missing,
      ingredients: ingredients,
      steps: steps.asMap().entries.map((e) => RecipeStep(position: e.key + 1, instruction: e.value)).toList(),
      images: const [],
    );
  }

  @override
  Future<List<Ingredient>> ingredients({String? q}) async => _ingredients.where((i) =>
      q == null || q.isEmpty || i.name.toLowerCase().contains(q.toLowerCase())).toList();

  @override
  Future<List<PantryItem>> pantry() async => List.unmodifiable(_pantry);

  @override
  Future<PantryItem> addPantry(PantryCreate body) async {
    final existingIdx = _pantry.indexWhere((p) => p.name.toLowerCase() == body.name.trim().toLowerCase());
    if (existingIdx != -1) {
      final old = _pantry[existingIdx];
      final updated = old.copyWith(
        quantity: old.quantity + body.quantity,
        quantityBase: old.quantityBase + body.quantity,
        status: 'Aman',
      );
      _pantry[existingIdx] = updated;
      return updated;
    }
    final item = PantryItem(
      id: 'p-${_pantry.length + 1}',
      ingredientId: 'ing-${_pantry.length + 1}',
      name: body.name.trim(),
      quantity: body.quantity,
      unit: body.unit,
      quantityBase: body.quantity,
      baseUnit: body.unit,
      personal: body.personal,
      status: 'Aman',
    );
    _pantry.add(item);
    return item;
  }

  @override
  Future<PantryItem> updatePantry(String itemId, PantryUpdate body) async {
    final idx = _pantry.indexWhere((p) => p.id == itemId);
    final old = _pantry[idx];
    final updated = old.copyWith(
      quantity: body.quantity ?? old.quantity,
      unit: body.unit ?? old.unit,
      quantityBase: body.quantity ?? old.quantityBase,
      status: (body.quantity ?? old.quantityBase) <= 0 ? 'Habis' : 'Aman',
    );
    _pantry[idx] = updated;
    return updated;
  }

  @override
  Future<void> deletePantry(String itemId) async {
    _pantry.removeWhere((p) => p.id == itemId);
  }

  @override
  Future<RecipeSummary> featuredRecipe() async => _featuredRecipes.reduce(
        (best, r) => r.favoriteCount > best.favoriteCount ? r : best,
      );

  @override
  Future<List<Recipe>> recipes() async => List.unmodifiable(_recipes);

  @override
  Future<List<Recipe>> recommendations() async {
    final sorted = [..._recipes]..sort((a, b) {
        final diff = b.score.compareTo(a.score);
        return diff == 0 ? a.title.compareTo(b.title) : diff;
      });
    return sorted;
  }

  @override
  Future<List<RecipeSummary>> favoriteRecipes() async =>
      _featuredRecipes.where((r) => _favorites.contains(r.id)).toList();

  @override
  Future<Recipe> recipe(String recipeId) async =>
      _recipes.firstWhere((r) => r.id == recipeId);

  @override
  Future<RecipeSummary> setFavorite(String recipeId, {required bool favorite}) async {
    if (favorite) {
      _favorites.add(recipeId);
      _favoriteCounts[recipeId] = (_favoriteCounts[recipeId] ?? 0) + 1;
    } else {
      _favorites.remove(recipeId);
      _favoriteCounts[recipeId] = (_favoriteCounts[recipeId] ?? 1) - 1;
    }
    final summary = _featuredRecipes.firstWhere((r) => r.id == recipeId);
    final updated = RecipeSummary(
      id: summary.id,
      title: summary.title,
      servings: summary.servings,
      sourceReference: summary.sourceReference,
      favoriteCount: _favoriteCounts[recipeId] ?? 0,
      isFavorite: favorite,
    );
    _featuredRecipes = [for (final r in _featuredRecipes) r.id == recipeId ? updated : r];
    _recipes = [for (final r in _recipes) r.id == recipeId ? r.copyWith(isFavorite: favorite, favoriteCount: updated.favoriteCount) : r];
    return updated;
  }

  @override
  Future<List<PlanDay>> previewPlan(MealPlanPreviewRequest body) async {
    final start = body.startDate;
    return List.generate(body.horizonDays, (index) {
      final day = start.add(Duration(days: index));
      final entries = body.entries.where((e) =>
          e.entryDate.year == day.year && e.entryDate.month == day.month && e.entryDate.day == day.day).toList();
      return PlanDay(
        entryDate: day,
        recipeIds: entries.map((e) => e.recipeId).toList(),
        needsRestock: false,
        shortages: const [],
      );
    });
  }

  @override
  Future<List<MealPlan>> plans() async => List.unmodifiable(_plans);

  final Duration saveDelay;
  int savePlanCalls = 0;

  @override
  Future<MealPlan> savePlan(MealPlanSaveRequest body, {String? planId}) async {
    savePlanCalls++;
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    final simulation = await previewPlan(body);
    final entries = body.entries.asMap().entries.map((e) => MealPlanEntry(
          id: 'entry-${e.key}',
          entryDate: e.value.entryDate,
          recipeId: e.value.recipeId,
          servings: e.value.servings,
        )).toList();
    final saved = MealPlan(
      id: planId ?? 'plan-new-$savePlanCalls',
      name: body.name,
      startDate: body.startDate,
      horizonDays: body.horizonDays,
      status: body.status,
      entries: entries,
      simulation: simulation,
    );
    _plans = [saved, ..._plans.where((p) => p.id != saved.id)];
    return saved;
  }

  @override
  Future<void> deletePlan(String planId) async {
    _plans.removeWhere((p) => p.id == planId);
  }

  @override
  Future<List<CookedLog>> cookedLogs() async => List.unmodifiable(_cookedLogs);

  @override
  Future<CookedLog> markCooked(CookedLogCreate body) async {
    if (body.mealPlanEntryId != null && _cookedLogs.any((l) => l.mealPlanEntryId == body.mealPlanEntryId && !l.undone)) {
      throw DomainFailure('Menu ini sudah ditandai.', code: 'conflict', statusCode: 409);
    }
    final recipe = _recipes.firstWhere((r) => r.id == body.recipeId);
    final scale = body.servings / recipe.servings;
    final items = <CookedLogItem>[];
    for (final ingredient in recipe.ingredients) {
      final idx = _pantry.indexWhere((p) => p.ingredientId == ingredient.ingredientId);
      if (idx == -1) continue;
      final item = _pantry[idx];
      final deduct = ingredient.quantity * scale;
      final factor = ingredient.unit == 'iket' && item.baseUnit == 'gram'
          ? 100.0
          : (ingredient.unit == 'sdm' && item.baseUnit == 'mililiter' ? 15.0 : 1.0);
      final deductBase = deduct * factor;
      final nextBase = item.quantityBase - deductBase;
      _pantry[idx] = item.copyWith(
        quantity: (item.quantity - deduct) < 0 ? 0 : item.quantity - deduct,
        quantityBase: nextBase < 0 ? 0 : nextBase,
        status: nextBase <= 0 ? 'Habis' : 'Aman',
      );
      items.add(CookedLogItem(
        ingredientId: item.ingredientId,
        name: item.name,
        amount: deduct,
        unit: ingredient.unit,
        amountBase: deductBase,
        baseUnit: item.baseUnit,
      ));
    }
    final log = CookedLog(
      id: 'log-${_cookedLogs.length + 1}',
      recipeId: body.recipeId,
      mealPlanEntryId: body.mealPlanEntryId,
      servings: body.servings,
      cookedAt: DateTime(2026, 12, 27),
      undoneAt: null,
      items: items,
    );
    _cookedLogs = [log, ..._cookedLogs];
    return log;
  }

  @override
  Future<CookedLog> undoCook(String logId) async {
    final idx = _cookedLogs.indexWhere((l) => l.id == logId);
    final old = _cookedLogs[idx];
    if (old.undone) throw DomainFailure('Catatan ini sudah dibatalkan.', code: 'conflict', statusCode: 409);
    for (final item in old.items) {
      final pIdx = _pantry.indexWhere((p) => p.ingredientId == item.ingredientId);
      if (pIdx == -1) continue;
      final p = _pantry[pIdx];
      _pantry[pIdx] = p.copyWith(
        quantity: p.quantity + item.amount,
        quantityBase: p.quantityBase + item.amountBase,
        status: 'Aman',
      );
    }
    final restored = CookedLog(
      id: old.id,
      recipeId: old.recipeId,
      mealPlanEntryId: old.mealPlanEntryId,
      servings: old.servings,
      cookedAt: old.cookedAt,
      undoneAt: DateTime(2026, 12, 27),
      items: old.items,
    );
    _cookedLogs[idx] = restored;
    return restored;
  }

  @override
  Future<Profile> profile() async => _profile;
}

Widget _offlineApp({AppViewModel? viewModel}) => DapurKosApp(
      viewModel: viewModel ?? AppViewModel(
        authRepository: _OfflineAuthRepository(),
        authGateEnabled: false,
        domainRepository: _FakeDomainRepository(),
      ),
    );

Future<void> _pumpOfflineApp(WidgetTester tester) async {
  await tester.pumpWidget(_offlineApp());
  await tester.pump();
  await tester.pump();
}

Future<void> _pumpGuestApp(WidgetTester tester, {AppViewModel? viewModel}) async {
  await tester.pumpWidget(_offlineApp(viewModel: viewModel));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Jelajahi dulu tanpa akun'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash menampilkan opsi Masuk, Daftar, dan Jelajahi dulu tanpa akun', (WidgetTester tester) async {
    final auth = _OfflineAuthRepository();
    final vm = AppViewModel(authRepository: auth, domainRepository: _FakeDomainRepository());
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();

    expect(find.text('Dapur Kos'), findsWidgets);
    expect(find.text('Masak dari yang kamu punya.'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Jelajahi dulu tanpa akun'), findsOneWidget);
    expect(vm.loggedIn, isFalse);
    expect(auth.sessionInfoCalls, 0);
  });

  testWidgets('Tanpa token katalog dan rekomendasi anonim tampil dengan stok kosong', (WidgetTester tester) async {
    final auth = _OfflineAuthRepository();
    final vm = AppViewModel(authRepository: auth, domainRepository: _FakeDomainRepository());
    await _pumpGuestApp(tester, viewModel: vm);
    await vm.loadCatalog();
    await tester.pumpAndSettle();

    expect(vm.loggedIn, isFalse);
    expect(vm.pantry, isEmpty);
    expect(vm.recommendations, isNotEmpty);
    expect(find.text('Dapur masih kosong.'), findsOneWidget);
    expect(find.text('Masak hari ini'), findsOneWidget);
    expect(auth.sessionInfoCalls, 0);
  });

  testWidgets('Aksi tulis pertama mengarah ke route Masuk lalu melanjutkan aksi', (WidgetTester tester) async {
    final auth = _LoginAuthRepository();
    final vm = AppViewModel(authRepository: auth, domainRepository: _FakeDomainRepository());
    await _pumpGuestApp(tester, viewModel: vm);

    await vm.toggleFavorite('r-dadar');
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(vm.loggedIn, isFalse);

    await tester.enterText(find.byType(TextField).at(0), 'koki@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    expect(vm.loggedIn, isTrue);
    expect(find.text('Selamat datang'), findsNothing);
    expect(vm.isFavorite('r-dadar'), isTrue);
  });

  testWidgets('Tambah bahan saat anonim mengarah ke route Masuk', (WidgetTester tester) async {
    final auth = _OfflineAuthRepository();
    final vm = AppViewModel(authRepository: auth, domainRepository: _FakeDomainRepository());
    await _pumpGuestApp(tester, viewModel: vm);

    await tester.ensureVisible(find.text('Tambah bahan pertama'));
    await tester.tap(find.text('Tambah bahan pertama'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan ke stok'));
    await tester.tap(find.text('Simpan ke stok'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(vm.loggedIn, isFalse);
  });

  testWidgets('Lupa kata sandi dari route Masuk membuka toast terkirim', (WidgetTester tester) async {
    final auth = _OfflineAuthRepository();
    final vm = AppViewModel(authRepository: auth, domainRepository: _FakeDomainRepository());
    await _pumpGuestApp(tester, viewModel: vm);

    await vm.toggleFavorite('r-dadar');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'name@example.com');
    await tester.tap(find.text('Kirim tautan'));
    await tester.pumpAndSettle();

    expect(find.text('Jika email terdaftar, tautan reset akan dikirim.'), findsOneWidget);
  });

  testWidgets('Kolom kosong memunculkan peringatan', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    vm.setDraft('name', '');
    expect(vm.validate(['name']), isFalse);
    expect(vm.error('name'), 'Kolom ini belum diisi.');
  });

  test('ViewModel: tambah, ubah, dan hapus stok lewat repository', () async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    final before = vm.pantry.length;
    vm.setDraft('name', 'Kecap');
    vm.setDraft('quantity', '2');
    vm.setDraft('unit', 'sdm');
    vm.setDraft('personal', 'false');
    expect(await vm.addPantryItem(), isTrue);
    expect(vm.pantry.length, before + 1);

    final created = vm.pantry.last;
    expect(created.quantity, 2);
    expect(created.quantityBase, 2);
    vm.selectIngredient(created.id);
    expect(await vm.updatePantryItem(created.id, quantityText: '5', unitText: 'sdm'), isTrue);
    expect(vm.pantry.firstWhere((p) => p.id == created.id).quantity, 5);

    expect(await vm.deletePantryItem(created.id), isTrue);
    expect(vm.pantry.length, before);
  });

  test('ViewModel: tambah bahan pribadi mem-parse angka dan satuan', () async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    expect(await vm.addPersonalPantryItem(name: 'Kecap manis', rawAmount: '2 botol'), isTrue);
    final item = vm.pantry.firstWhere((p) => p.name == 'Kecap manis');
    expect(item.quantity, 2);
    expect(item.unit, 'botol');
    expect(item.personal, isTrue);
  });

  test('ViewModel: markCooked idempoten per entry dan undo mengembalikan stok', () async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    final telurBefore = vm.pantry.firstWhere((p) => p.name == 'Telur').quantity;
    final kangkungBefore = vm.pantry.firstWhere((p) => p.name == 'Kangkung').quantityBase;

    vm.selectRecipe('r-dadar');
    expect(await vm.markCooked(mealEntryId: 'm1', portionsOverride: 2), isTrue);
    expect(await vm.markCooked(mealEntryId: 'm1', portionsOverride: 2), isFalse);

    expect(vm.pantry.firstWhere((p) => p.name == 'Telur').quantity, telurBefore - 2);
    expect(vm.pantry.firstWhere((p) => p.name == 'Kangkung').quantityBase, kangkungBefore - 100);

    final newLogId = vm.cookedLogs.first.id;
    expect(await vm.undoCook(newLogId), isTrue);
    expect(vm.pantry.firstWhere((p) => p.name == 'Telur').quantity, telurBefore);
    expect(vm.pantry.firstWhere((p) => p.name == 'Kangkung').quantityBase, kangkungBefore);
  });

  test('ViewModel: undo catatan masak dan hapus rencana', () async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    expect(vm.plan, isNotNull);
    expect(await vm.undoCook('1'), isTrue);
    expect(vm.cookedLogs.first.undone, isTrue);
    expect(await vm.deletePlan(), isTrue);
    expect(vm.plan, isNull);
  });

  test('ViewModel: favorit per akun mengubah count tanpa menggeser urutan rekomendasi', () async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    final order = vm.recipes.map((r) => r.title).toList();
    expect(vm.featuredRecipe?.title, 'Pancake Pisang Madu');
    expect(vm.favoriteCount('r-pancake'), 12);

    expect(await vm.toggleFavorite('r-pancake'), isTrue);
    expect(vm.isFavorite('r-pancake'), isTrue);
    expect(vm.favoriteCount('r-pancake'), 13);

    expect(await vm.toggleFavorite('r-pancake'), isTrue);
    expect(vm.isFavorite('r-pancake'), isFalse);
    expect(vm.favoriteCount('r-pancake'), 12);
    expect(vm.recipes.map((r) => r.title).toList(), order);
  });

  testWidgets('Masuk dengan email belum terdaftar membuka layar error', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('Masuk');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'baru@kos.id');
    await tester.enterText(find.byType(TextField).at(1), 'rahasia123');
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    expect(find.text('Email ini belum terdaftar.'), findsOneWidget);
  });

  testWidgets('Daftar dengan email sudah dipakai membuka layar error', (WidgetTester tester) async {
    await _pumpOfflineApp(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('Masuk');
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

    for (final route in appRoutes.keys) {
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
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Resep');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'pisang');
    await tester.pumpAndSettle();
    expect(find.text('Hasil pencarian'), findsOneWidget);
    expect(find.text('Pancake Pisang Madu'), findsOneWidget);
    expect(find.text('Telur Dadar Sayur'), findsNothing);

    await tester.tap(find.text('Pancake Pisang Madu'));
    await tester.pumpAndSettle();
    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Cara masak'), findsOneWidget);

    await tester.tap(find.text('Cara masak'));
    await tester.pumpAndSettle();
    expect(find.text('Semua langkah'), findsOneWidget);
    expect(find.text('LANGKAH 1'), findsOneWidget);
  });

  testWidgets('Cari stok inline memfilter nama dan punya tombol hapus pencarian', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'bawang');
    await tester.pumpAndSettle();
    expect(find.text('Bawang putih'), findsOneWidget);
    expect(find.text('Tomat'), findsNothing);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pumpAndSettle();
    expect(find.text('Tomat'), findsOneWidget);
  });

  testWidgets('Drawer Tambah bahan aman saat katalog belum dipilih', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tambah bahan'));
    await tester.tap(find.text('Tambah bahan'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Tambah bahan'), findsWidgets);
    expect(find.text('Pilih bahan dulu untuk menentukan satuan.'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan ke stok'));
    await tester.tap(find.text('Simpan ke stok'));
    await tester.pumpAndSettle();
    expect(find.text('Kolom ini belum diisi.'), findsWidgets);
    expect(tester.takeException(), isNull);

    vm.setDraft('addSelected', 'ing-telur');
    vm.setDraft('addUnit', 'butir');
    vm.setDraft('addQuantity', '2');
    await tester.pumpAndSettle();
    expect(find.text('Satuan'), findsOneWidget);
    expect(find.text('butir'), findsWidgets);

    await tester.ensureVisible(find.text('Simpan ke stok'));
    await tester.tap(find.text('Simpan ke stok'));
    await tester.pumpAndSettle();
    expect(vm.draft('name'), 'Telur');
    expect(vm.draft('personal'), 'false');
    expect(tester.takeException(), isNull);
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

  testWidgets('Error domain muncul sebagai toast overlay dan hilang otomatis', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();

    await vm.runDomainAction(() async {
      throw const DomainFailure('Gagal menyimpan stok.');
    });
    await tester.pump();
    expect(find.text('Gagal menyimpan stok.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3600));
    await tester.pump();
    expect(find.text('Gagal menyimpan stok.'), findsNothing);
    expect(vm.domainError, isNull);
  });

  testWidgets('Beranda menampilkan 3 rekomendasi terdekat beserta bahan kurang', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();

    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Beranda');
    await tester.pumpAndSettle();

    expect(find.text('Masak hari ini'), findsOneWidget);
    expect(find.text('Telur Dadar Sayur'), findsOneWidget);
    expect(find.textContaining('Kurang '), findsWidgets);
    expect(find.textContaining('untuk membuka resep pertama'), findsNothing);
  });

  testWidgets('Profil tidak menampilkan menu duplikat Resep favorit, Kelola stok, Ubah profil', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Profil');
    await tester.pumpAndSettle();

    expect(find.text('Resep favorit'), findsNothing);
    expect(find.text('Kelola stok'), findsNothing);
    expect(find.text('Ubah profil'), findsNothing);
    expect(find.text('Riwayat masak'), findsOneWidget);
    expect(find.text('Akun & keamanan'), findsOneWidget);
    expect(find.text('Tentang normalisasi'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('Tombol Hapus membuka dialog konfirmasi, bukan halaman baru', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();
    final before = vm.pantry.length;

    await tester.ensureVisible(find.text('Tomat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomat'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Tomat dari stok?'), findsOneWidget);
    expect(vm.pantry.length, before);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus Tomat dari stok?'), findsNothing);
    expect(vm.pantry.length, before);
  });

  testWidgets('Madu, madu, dan M adu tampil sebagai satu bahan dengan satuan aslinya', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _DuplicateMaduRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();

    expect(vm.pantryGroups.where((g) => g.key == 'madu'), hasLength(1));
    expect(find.text('Madu'), findsOneWidget);
    expect(find.textContaining('7 mililiter'), findsOneWidget);
    expect(find.textContaining('3 botol'), findsOneWidget);
    expect(find.text('madu'), findsNothing);
    expect(find.text('M adu'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'M adu');
    await tester.pumpAndSettle();
    expect(find.text('Madu'), findsOneWidget);
  });

  testWidgets('Tambah menu di Planner membuka PickRecipeSheet tanpa error Material', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Planner');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Tambah menu'));
    await tester.tap(find.text('+ Tambah menu'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Pilih resep'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('Pencarian bahan di drawer Tambah bahan memfilter katalog dan menampilkan satuan konversi', (WidgetTester tester) async {
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: _FakeDomainRepository());
    await vm.loadDomain();
    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Stok');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tambah bahan'));
    await tester.tap(find.text('Tambah bahan'));
    await tester.pumpAndSettle();

    final drawer = find.byType(BottomDrawer);
    final searchField = find.descendant(of: drawer, matching: find.byType(TextField)).first;
    await tester.enterText(searchField, 'kang');
    await tester.pumpAndSettle();
    expect(find.descendant(of: drawer, matching: find.text('Kangkung')), findsOneWidget);
    expect(find.descendant(of: drawer, matching: find.text('Telur')), findsNothing);

    await tester.tap(find.descendant(of: drawer, matching: find.text('Kangkung')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: drawer, matching: find.textContaining('Kangkung (gram)')), findsOneWidget);
    expect(vm.ingredientById('ing-kangkung')?.unitOptions, contains('iket'));
  });

  test('Simpan Rencana vs Simpan Draft membedakan status, toast, dan mencegah klik ganda', () async {
    final repo = _FakeDomainRepository(saveDelay: const Duration(milliseconds: 20));
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();

    vm.startNewPlan(horizon: 5);
    final draftFutures = [vm.saveDraft(newName: 'Draf uji'), vm.saveDraft(newName: 'Draf uji')];
    final draftResults = await Future.wait(draftFutures);
    expect(draftResults, [true, false]);
    expect(repo.savePlanCalls, 1);
    expect(vm.toast, 'Draf tersimpan');
    expect(vm.draftPlans.length, 1);
    expect(vm.draftPlans.first.name, 'Draf uji');

    final activeResults = await Future.wait([vm.saveActivePlan(newName: 'Rencana uji'), vm.saveActivePlan(newName: 'Rencana uji')]);
    expect(activeResults, [true, false]);
    expect(repo.savePlanCalls, 2);
    expect(vm.toast, 'Rencana tersimpan');
    expect(vm.draftPlans, isEmpty);
    expect(vm.activePlans.any((p) => p.name == 'Rencana uji'), isTrue);
  });

  testWidgets('Tab Rencana menampilkan Draf terpisah dan menyembunyikan Hapus rencana di tab Selesai', (WidgetTester tester) async {
    final repo = _FakeDomainRepository();
    final vm = AppViewModel(authRepository: _OfflineAuthRepository(), authGateEnabled: false, domainRepository: repo);
    await vm.loadDomain();
    vm.startNewPlan(horizon: 3);
    await vm.saveDraft(newName: 'Draf mingguan');
    vm.clearToast();

    await tester.pumpWidget(_offlineApp(viewModel: vm));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('Rencana');
    await tester.pumpAndSettle();

    expect(find.text('Aktif (1)'), findsOneWidget);
    expect(find.text('Draf (1)'), findsOneWidget);
    expect(find.text('Selesai (0)'), findsOneWidget);
    expect(find.text('Hapus rencana'), findsOneWidget);

    await tester.tap(find.text('Selesai (0)'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada rencana selesai.'), findsOneWidget);
    expect(find.text('Hapus rencana'), findsNothing);

    await tester.tap(find.text('Draf (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Draf mingguan'), findsOneWidget);
    expect(find.text('Hapus draf'), findsOneWidget);
    await tester.tap(find.text('Hapus draf'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus draf ini?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
  });
}

class _DuplicateMaduRepository extends _FakeDomainRepository {
  @override
  Future<List<PantryItem>> pantry() async => [
        ...await super.pantry(),
        const PantryItem(id: 'p-madu-1', ingredientId: 'ing-madu', name: 'Madu', quantity: 7, unit: 'mililiter', quantityBase: 7, baseUnit: 'mililiter', personal: false, status: 'Aman'),
        const PantryItem(id: 'p-madu-2', ingredientId: 'ing-madu-p', name: 'madu', quantity: 3, unit: 'botol', quantityBase: 3, baseUnit: 'botol', personal: true, status: 'Aman'),
        const PantryItem(id: 'p-madu-3', ingredientId: 'ing-madu-p2', name: 'M adu', quantity: 1, unit: 'sdm', quantityBase: 15, baseUnit: 'mililiter', personal: true, status: 'Aman'),
      ];
}
