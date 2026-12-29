import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/format.dart';
import '../data/api_client.dart';
import '../data/auth_repository.dart';
import '../data/catalog_snapshot_service.dart';
import '../data/domain_repository.dart';
import '../data/local/local_database.dart';
import '../data/local/outbox_store.dart';
import '../data/local/snapshot_store.dart';
import '../data/models.dart';
import '../data/sync_service.dart';

class PantryGroup {
  final String key;
  final String name;
  final List<PantryItem> items;

  const PantryGroup({required this.key, required this.name, required this.items});

  bool get personal => items.every((item) => item.personal);
  double get totalBase => items.fold(0, (sum, item) => sum + item.quantityBase);
}

class AppViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final bool _authGateEnabled;
  late final DomainRepository _domain;
  LocalDatabase? _localDatabase;
  SnapshotStore? _snapshotStore;
  OutboxStore? _outboxStore;
  CatalogSnapshotService? _catalogSnapshotService;
  SyncService? _syncService;
  bool _ownsLocalDatabase = false;
  int _pendingSyncCount = 0;

  AppViewModel({
    AuthRepository? authRepository,
    DomainRepository? domainRepository,
    bool authGateEnabled = true,
    LocalDatabase? localDatabase,
    SnapshotStore? snapshotStore,
    CatalogSnapshotService? catalogSnapshotService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _authGateEnabled = authGateEnabled {
    _localDatabase = localDatabase;
    _snapshotStore = snapshotStore;
    _catalogSnapshotService = catalogSnapshotService;
    _domain = domainRepository ?? HttpDomainRepository(_authRepository.api);
    _authRepository.api.onUnauthorized = _handleUnauthorized;
  }

  LocalDatabase get _localDb {
    if (_localDatabase == null) {
      _localDatabase = LocalDatabase();
      _ownsLocalDatabase = true;
    }
    return _localDatabase!;
  }

  SnapshotStore get _snapshots =>
      _snapshotStore ??= SnapshotStore(_localDb);

  OutboxStore get _outbox =>
      _outboxStore ??= OutboxStore(_localDb, snapshotStore: _snapshots);

  CatalogSnapshotService get _catalogSnapshots =>
      _catalogSnapshotService ??= CatalogSnapshotService(_authRepository.api, _snapshots);

  SyncService get _sync =>
      _syncService ??= SyncService(_authRepository.api, _outbox, _snapshots);

  final Map<String, String> _draft = {};
  final Map<String, String> _errors = {};
  final Set<String> _busyActions = {};
  Timer? _simDebounce;
  bool _authInitializing = false;
  bool _authBusy = false;
  bool _authRoutePending = false;
  bool _sessionRestorePending = false;
  Future<bool> Function()? _pendingWriteAction;
  int _loadingCount = 0;
  String? _domainError;
  Future<void> Function()? _domainRetry;
  AuthUser? _currentUser;
  AuthSession? _currentSession;
  List<AuthSession> _sessions = const [];

  List<Ingredient> _ingredients = const [];
  List<PantryItem> _pantry = const [];
  List<Recipe> _recipes = const [];
  List<Recipe> _recommendations = const [];
  List<RecipeSummary> _favoriteRecipes = const [];
  RecipeSummary? _featuredRecipe;
  List<MealPlan> _plans = const [];
  List<CookedLog> _cookedLogs = const [];
  List<PlanDay> _simulation = const [];
  List<CookedLogItem> _lastCookItems = const [];
  Profile? _profile;

  List<MealPlanEntry> _draftEntries = const [];
  DateTime _startDate = DateTime.now();
  int _horizon = 5;
  DateTime? _activeDay;
  int _portions = 2;
  String? _selectedPlanId;
  String? _editingPlanId;
  String? _selectedIngredientId;
  String? _selectedRecipeId;
  String? _selectedCookLogId;
  String? _selectedMealEntryId;
  final Set<String> _shoppingChecked = {};
  String _toast = '';

  @override
  void dispose() {
    _simDebounce?.cancel();
    if (_ownsLocalDatabase) _localDatabase?.close();
    super.dispose();
  }

  List<Ingredient> get ingredients => _ingredients;
  List<PantryItem> get pantry => _pantry;
  List<PantryItem> get activePantry => _pantry.where((p) => !p.isOutOfStock).toList();

  String canonicalNameKey(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');

  /// Satu bahan tetap satu grup walau ditulis "Madu", "madu", atau "M adu".
  /// Satuan tanpa konversi (mis. botol) dipertahankan apa adanya, tidak diubah ke liter.
  List<PantryGroup> get pantryGroups {
    final groups = <String, List<PantryItem>>{};
    for (final item in activePantry) {
      groups.putIfAbsent(canonicalNameKey(item.name), () => []).add(item);
    }
    return groups.entries
        .map((entry) {
          final items = entry.value;
          final canonical = items.firstWhere(
            (item) => !item.personal,
            orElse: () => items.first,
          );
          return PantryGroup(key: entry.key, name: canonical.name, items: items);
        })
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  List<PantryItem> itemsForGroup(String key) => pantryGroups
      .where((group) => group.key == key)
      .expand((group) => group.items)
      .toList();
  List<Recipe> get recipes => _recipes;
  List<Recipe> get recommendations => _recommendations;
  List<RecipeSummary> get favoriteRecipes => _favoriteRecipes;
  RecipeSummary? get featuredRecipe => _featuredRecipe;
  List<MealPlan> get plans => _plans;
  List<MealPlan> get activePlans => _plans.where((p) => p.isActive).toList();
  List<MealPlan> get draftPlans => _plans.where((p) => p.isDraft).toList();
  bool isPlanCompleted(MealPlan target) =>
      target.isActive &&
      target.entries.isNotEmpty &&
      target.entries.every((e) => isMealCooked(e.id));
  List<MealPlan> get ongoingActivePlans =>
      activePlans.where((p) => !isPlanCompleted(p)).toList();
  List<MealPlan> get completedPlans =>
      activePlans.where(isPlanCompleted).toList();
  MealPlan? get plan =>
      _plans.where((p) => p.id == _selectedPlanId).firstOrNull ??
      ongoingActivePlans.firstOrNull ??
      activePlans.firstOrNull;
  MealPlan? get editingPlan =>
      _plans.where((p) => p.id == _editingPlanId).firstOrNull;
  bool get isSavingPlan => _busyActions.contains('savePlan');
  bool isActionBusy(String key) => _busyActions.contains(key);
  List<CookedLog> get cookedLogs => _cookedLogs;
  List<PlanDay> get simulation => _simulation;
  List<CookedLogItem> get lastCookItems => _lastCookItems;
  Profile? get profile => _profile;

  Future<bool> hasToken() => _authRepository.hasToken();

  bool get loggedIn => _currentUser != null;
  String get authDestination => _currentUser?.emailVerified == true ? 'Beranda' : 'Verifikasi email';
  bool get authInitializing => _authInitializing;
  bool get authBusy => _authBusy;
  bool get authRoutePending => _authRoutePending;
  bool get sessionRestorePending => _sessionRestorePending;
  int get pendingSyncCount => _pendingSyncCount;
  String? get syncStatusText {
    if (_pendingSyncCount > 0) return '$_pendingSyncCount perubahan menunggu sinkron';
    if (_sessionRestorePending) return 'Belum tersinkron';
    return null;
  }
  bool get domainLoading => _loadingCount > 0;
  String? get domainError => _domainError;
  bool get hasDomainRetry => _domainRetry != null;
  AuthUser? get currentUser => _currentUser;
  String get displayName {
    final user = _currentUser;
    if (user == null) return _profile?.name ?? '';
    final name = user.name?.trim();
    return name == null || name.isEmpty ? user.email.split('@').first : name;
  }

  String get displayEmail => _currentUser?.email ?? _profile?.email ?? '';
  String? get currentSessionId => _currentSession?.id;
  List<AuthSession> get sessionsList => _sessions;
  String get toast => _toast;

  void notifyToast(String message) {
    _toast = message;
    notifyListeners();
  }

  void clearToast() {
    if (_toast.isEmpty) return;
    _toast = '';
    notifyListeners();
  }

  int get horizon => _horizon;
  DateTime get startDate => _startDate;
  List<DateTime> get planDays =>
      List.generate(_horizon, (index) => _startDate.add(Duration(days: index)));
  DateTime get activeDay => _activeDay ?? _startDate;
  int get portions => _portions;
  String? get selectedIngredientId => _selectedIngredientId;
  String? get selectedRecipeId => _selectedRecipeId;
  String? get selectedCookLogId => _selectedCookLogId;
  String? get selectedMealEntryId => _selectedMealEntryId;

  PantryItem? get selectedIngredient =>
      _pantry.where((item) => item.id == _selectedIngredientId).firstOrNull;

  Recipe? get selectedRecipe =>
      _recipes.where((item) => item.id == _selectedRecipeId).firstOrNull;

  CookedLog? get selectedCookLog =>
      _cookedLogs.where((item) => item.id == _selectedCookLogId).firstOrNull;

  void _handleUnauthorized() {
    _authRepository.api.clearToken();
    _currentUser = null;
    _currentSession = null;
    _sessionRestorePending = false;
    _clearDomain();
    unawaited(loadCatalog());
    notifyListeners();
  }

  void _clearDomain() {
    _ingredients = const [];
    _pantry = const [];
    _recipes = const [];
    _recommendations = const [];
    _favoriteRecipes = const [];
    _featuredRecipe = null;
    _plans = const [];
    _cookedLogs = const [];
    _simulation = const [];
    _lastCookItems = const [];
    _profile = null;
    _draftEntries = const [];
    _selectedPlanId = null;
    _editingPlanId = null;
    _selectedIngredientId = null;
    _selectedRecipeId = null;
    _selectedCookLogId = null;
    _selectedMealEntryId = null;
    _busyActions.clear();
    _simDebounce?.cancel();
    _domainError = null;
    _domainRetry = null;
    _toast = '';
  }

  Recipe? recipeById(String id) =>
      _recipes.where((item) => item.id == id).firstOrNull;
  Ingredient? ingredientById(String id) =>
      _ingredients.where((item) => item.id == id).firstOrNull;

  List<MealPlanEntry> entriesForDay(DateTime day) => _draftEntries
      .where((entry) =>
          entry.entryDate.year == day.year &&
          entry.entryDate.month == day.month &&
          entry.entryDate.day == day.day)
      .toList();

  String titleForRecipe(String recipeId) =>
      recipeById(recipeId)?.title ??
      _favoriteRecipes.where((item) => item.id == recipeId).firstOrNull?.title ??
      _featuredRecipe?.title ??
      'Resep';

  int recipeUsageCount(String ingredientId) =>
      _recipes.where((recipe) => recipe.ingredients.any((i) => i.ingredientId == ingredientId)).length;

  List<RecipeIngredient> availableIngredientsFor(Recipe recipe) =>
      recipe.ingredients.where((i) => i.available).toList();

  List<RecipeIngredient> missingIngredientsFor(Recipe recipe) =>
      recipe.ingredients.where((i) => !i.available).toList();

  bool matchesPantryQuery(String query, String name) {
    final q = canonicalNameKey(query);
    return q.isEmpty || canonicalNameKey(name).contains(q);
  }

  List<Recipe> searchRecipes(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty
        ? _recipes
        : _recipes.where((recipe) => recipe.title.toLowerCase().contains(q)).toList();
  }

  bool isShoppingChecked(String name) => _shoppingChecked.contains(name);

  void toggleShoppingItem(String name) {
    if (!_shoppingChecked.remove(name)) {
      _shoppingChecked.add(name);
    }
    notifyListeners();
  }

  bool isFavorite(String recipeId) =>
      recipeById(recipeId)?.isFavorite ??
      _favoriteRecipes.where((item) => item.id == recipeId).firstOrNull?.isFavorite ??
      _featuredRecipe?.isFavorite ??
      false;

  int favoriteCount(String recipeId) =>
      recipeById(recipeId)?.favoriteCount ??
      _favoriteRecipes.where((item) => item.id == recipeId).firstOrNull?.favoriteCount ??
      _featuredRecipe?.favoriteCount ??
      0;

  String draft(String key) => _draft[key] ?? '';
  String error(String key) => _errors[key] ?? '';
  String? errorOrNull(String key) => _errors[key];

  void setDraft(String key, String value) {
    _draft[key] = value;
    _errors.remove(key);
    _errors.remove('auth');
    notifyListeners();
  }

  void setDomainLoading(bool value) {
    if (value) {
      _loadingCount++;
      _domainError = null;
    } else if (_loadingCount > 0) {
      _loadingCount--;
    }
    notifyListeners();
  }

  bool get _shouldGate => !loggedIn && _authGateEnabled;

  Future<bool> _gateWrite(Future<bool> Function() resume) async {
    _pendingWriteAction = resume;
    _authRoutePending = true;
    notifyListeners();
    return false;
  }

  void cancelAuthRoute() {
    if (!_authRoutePending) return;
    _authRoutePending = false;
    _pendingWriteAction = null;
    notifyListeners();
  }

  Future<void> resumePendingWrite() async {
    final pending = _pendingWriteAction;
    _pendingWriteAction = null;
    _authRoutePending = false;
    notifyListeners();
    if (pending == null) return;
    await pending();
  }

  Future<bool> _runExclusive(
    String key,
    Future<bool> Function() action, {
    bool local = false,
    Future<void> Function()? retry,
  }) async {
    if (_busyActions.contains(key)) return false;
    _busyActions.add(key);
    notifyListeners();
    try {
      if (local) {
        try {
          return await action();
        } catch (_) {
          _domainError = 'Perubahan belum tersimpan. Coba lagi.';
          return false;
        }
      }
      return await runDomainAction(action, retry: retry);
    } finally {
      _busyActions.remove(key);
      notifyListeners();
    }
  }

  Future<bool> runDomainAction(
    Future<bool> Function() action, {
    Future<void> Function()? retry,
  }) async {
    setDomainLoading(true);
    try {
      final ok = await action();
      if (ok) _domainRetry = null;
      return ok;
    } on DomainFailure catch (failure) {
      _domainError = failure.message;
      _domainRetry = retry;
      return false;
    } catch (_) {
      _domainError = 'Perubahan belum tersimpan. Coba lagi.';
      _domainRetry = retry;
      return false;
    } finally {
      setDomainLoading(false);
    }
  }

  void clearDomainError() {
    if (_domainError == null && _domainRetry == null) return;
    _domainError = null;
    _domainRetry = null;
    notifyListeners();
  }

  Future<void> retryDomain() async {
    final retry = _domainRetry;
    _domainRetry = null;
    _domainError = null;
    notifyListeners();
    if (retry == null) return;
    await retry();
  }

  bool validate(List<String> keys) {
    _errors.clear();
    var ok = true;
    for (final key in keys) {
      if (draft(key).trim().isEmpty) {
        _errors[key] = 'Kolom ini belum diisi.';
        ok = false;
      }
    }
    notifyListeners();
    return ok;
  }

  Future<bool> loadDomain() => runDomainAction(() async {
        final results = await Future.wait<dynamic>([
          _domain.ingredients(),
          _domain.pantry(),
          _domain.recipes(),
          _domain.recommendations(),
          _domain.featuredRecipe(),
          _domain.favoriteRecipes(),
          _domain.plans(),
          _domain.cookedLogs(),
          _domain.profile(),
        ]);

        final ingredients = results[0] as List<Ingredient>;
        final pantry = results[1] as List<PantryItem>;
        final recipes = results[2] as List<Recipe>;
        final recommendations = results[3] as List<Recipe>;
        final featured = results[4] as RecipeSummary;
        final favorites = results[5] as List<RecipeSummary>;
        final plans = results[6] as List<MealPlan>;
        final cookedLogs = results[7] as List<CookedLog>;
        final profile = results[8] as Profile;

        _ingredients = ingredients;
        _pantry = pantry;
        _recipes = recipes;
        _recommendations = recommendations;
        _featuredRecipe = featured;
        _favoriteRecipes = favorites;
        _plans = plans;
        _cookedLogs = cookedLogs;
        _profile = profile;

        final active = plans.where((p) => p.isActive).firstOrNull ?? plans.firstOrNull;
        _selectedPlanId = active?.id;
        _editingPlanId = active?.id;
        _startDate = active?.startDate ?? DateTime.now();
        _horizon = active?.horizonDays ?? 5;
        _draftEntries = active?.entries ?? const [];
        _simulation = active?.simulation ??
            await _domain.previewPlan(
              MealPlanPreviewRequest(
                startDate: _startDate,
                horizonDays: _horizon,
                entries: _draftEntries,
              ),
            );
        _activeDay = null;
        _selectedIngredientId ??= pantry.firstOrNull?.id;
        _selectedRecipeId ??= recipes.firstOrNull?.id;
        _selectedCookLogId ??= cookedLogs.firstOrNull?.id;
        return true;
      }, retry: loadDomain);

  Future<void> loadSnapshot() async {
    try {
      final ingredients = await _snapshots.catalogList(SnapshotKind.ingredients);
      final recipes = await _snapshots.catalogList(SnapshotKind.recipes);
      if (ingredients == null && recipes == null) return;
      if (ingredients != null) {
        _ingredients = ingredients
            .map((row) => Ingredient.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      if (recipes != null) {
        _recipes = recipes
            .map((row) => Recipe.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      _selectedRecipeId ??= _recipes.firstOrNull?.id;
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> refreshCatalogSnapshot() async {
    final updated = await _catalogSnapshots.refresh();
    if (updated) await loadSnapshot();
    return updated;
  }

  Future<void> loadUserSnapshot({String? userId}) async {
    final target = userId ?? _currentUser?.id;
    if (target == null) return;
    try {
      final pantry = await _snapshots.userList(target, SnapshotKind.pantry);
      final plans = await _snapshots.userList(target, SnapshotKind.plans);
      final cooked = await _snapshots.userList(target, SnapshotKind.cookedLogs);
      final favorites = await _snapshots.userList(target, SnapshotKind.favorites);
      final featured = await _snapshots.userMap(target, SnapshotKind.featured);
      if (pantry != null) {
        _pantry = pantry
            .map((row) => PantryItem.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      if (plans != null) {
        _plans = plans
            .map((row) => MealPlan.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      if (cooked != null) {
        _cookedLogs = cooked
            .map((row) => CookedLog.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      if (favorites != null) {
        _favoriteRecipes = favorites
            .map((row) => RecipeSummary.fromJson(row as Map<String, dynamic>))
            .toList();
      }
      if (featured != null) {
        _featuredRecipe = RecipeSummary.fromJson(featured);
      }
      final active = _plans.where((p) => p.isActive).firstOrNull ?? _plans.firstOrNull;
      if (active != null && _selectedPlanId == null) {
        _selectedPlanId = active.id;
        _editingPlanId = active.id;
        _startDate = active.startDate;
        _horizon = active.horizonDays;
        _draftEntries = active.entries;
        _simulation = active.simulation;
      }
      _selectedIngredientId ??= _pantry.firstOrNull?.id;
      _selectedCookLogId ??= _cookedLogs.firstOrNull?.id;
      _pendingSyncCount = await _outbox.countPending(target);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> syncNow() async {
    final userId = _currentUser?.id;
    if (userId == null) return;
    try {
      await _sync.flush(userId, onUnauthorized: _handleSyncUnauthorized);
      await loadUserSnapshot();
    } catch (_) {}
  }

  void _handleSyncUnauthorized() {
    final previousId = _currentUser?.id;
    _authRepository.api.clearToken();
    _currentUser = null;
    _currentSession = null;
    _sessionRestorePending = true;
    _pendingWriteAction = () async {
      await syncNow();
      return true;
    };
    _authRoutePending = true;
    _clearDomain();
    if (previousId != null) {
      unawaited(_outbox.countPending(previousId).then((count) {
        _pendingSyncCount = count;
        notifyListeners();
      }).catchError((_) {}));
    }
    notifyListeners();
  }

  Future<List<dynamic>> _snapshotList(String kind) async {
    final userId = _currentUser?.id;
    if (userId == null) return const [];
    return (await _snapshots.userList(userId, kind)) ?? const [];
  }

  Future<void> _commitLocal({
    required Map<String, Object> snapshotWrites,
    required OutboxEntry operation,
  }) async {
    final userId = _currentUser!.id;
    await _outbox.commitWithSnapshot(
      userId: userId,
      snapshotWrites: snapshotWrites,
      operation: operation,
    );
    await loadUserSnapshot();
    notifyListeners();
    unawaited(syncNow());
  }

  Map<String, dynamic> _optimisticPantry({
    required String id,
    required String name,
    required String ingredientId,
    required double quantity,
    required String unit,
    required String baseUnit,
    required bool personal,
  }) =>
      {
        'id': id,
        'ingredient_id': ingredientId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'quantity_base': quantity,
        'base_unit': baseUnit,
        'personal': personal,
        'status': quantity <= 0 ? 'Habis' : 'Tersedia',
      };

  Map<String, dynamic> _summaryJson(RecipeSummary item) => {
        'id': item.id,
        'title': item.title,
        'servings': item.servings,
        'source_reference': item.sourceReference,
        'favorite_count': item.favoriteCount,
        'is_favorite': item.isFavorite,
      };

  Future<bool> _fetchCatalog() async {
    final results = await Future.wait<dynamic>([
      _domain.ingredients(),
      _domain.recipes(),
      _domain.recommendations(),
      _domain.featuredRecipe(),
    ]);

    _ingredients = results[0] as List<Ingredient>;
    _recipes = results[1] as List<Recipe>;
    _recommendations = results[2] as List<Recipe>;
    _featuredRecipe = results[3] as RecipeSummary;
    _simulation = const [];
    _activeDay = null;
    _selectedRecipeId ??= _recipes.firstOrNull?.id;
    return true;
  }

  Future<bool> loadCatalog() async {
    if (_ingredients.isNotEmpty || _recipes.isNotEmpty) {
      try {
        return await _fetchCatalog();
      } catch (_) {
        return false;
      }
    }
    return runDomainAction(_fetchCatalog, retry: loadCatalog);
  }

  Future<void> restoreSession() async {
    try {
      if (!await _authRepository.hasToken()) {
        await loadCatalog();
        return;
      }
      final info = await _authRepository.sessionInfo();
      _currentUser = info.user;
      _currentSession = info.session;
      _sessionRestorePending = false;
      unawaited(_snapshots.setMeta('user_id', info.user.id));
      if (!info.user.emailVerified) {
        _draft['email'] = info.user.email;
        _draft['otpPurpose'] = 'email-verification';
      }
      await loadDomain();
      unawaited(syncNow());
    } on AuthFailure catch (failure) {
      if (failure.code == null) {
        _sessionRestorePending = true;
        unawaited(loadUserSnapshot(userId: await _snapshots.meta('user_id')));
      }
      if (failure.code != 'unauthorized' && failure.code != 'no_session') {
        _errors['startup'] = failure.message;
      }
      await loadCatalog();
    } finally {
      _authInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login() async {
    if (!validate(['email', 'password'])) return false;
    _authBusy = true;
    _errors.remove('auth');
    notifyListeners();
    try {
      final user = await _authRepository.login(
        email: draft('email').trim(),
        password: draft('password'),
      );
      await _setAuthenticated(user);
      if (!user.emailVerified) {
        _draft['email'] = user.email;
        _draft['otpPurpose'] = 'email-verification';
      }
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> register() async {
    if (!validate(['email', 'password', 'confirm'])) return false;
    if (draft('password').trim().length < 8) {
      _errors['password'] = 'Minimal 8 karakter.';
      notifyListeners();
      return false;
    }
    if (draft('password') != draft('confirm')) {
      _errors['confirm'] = 'Kata sandi tidak sama.';
      notifyListeners();
      return false;
    }
    if (draft('agree') != 'true') {
      _errors['agree'] = 'Setujui penyimpanan data stok dulu.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    _errors.remove('auth');
    notifyListeners();
    try {
      await _setAuthenticated(
        await _authRepository.register(
          email: draft('email').trim(),
          password: draft('password'),
          name: draft('name').trim().isEmpty ? null : draft('name').trim(),
        ),
      );
      _draft['otpPurpose'] = 'email-verification';
      _toast = 'Kode verifikasi dikirim ke emailmu.';
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<void> _setAuthenticated(AuthUser user) async {
    _currentUser = user;
    _sessionRestorePending = false;
    _toast = '';
    try {
      await _snapshots.setMeta('user_id', user.id);
    } catch (_) {}
    try {
      _currentSession = (await _authRepository.sessionInfo()).session;
    } catch (_) {
      _currentSession = null;
    }
    try {
      await loadDomain();
    } catch (_) {}
    await loadUserSnapshot();
    unawaited(syncNow());
    notifyListeners();
  }

  Future<bool> requestPasswordReset() async {
    if (!validate(['email'])) return false;
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.requestPasswordReset(draft('email').trim());
      _toast = 'Jika email terdaftar, tautan reset akan dikirim.';
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword() async {
    if (!validate(['password', 'confirm'])) return false;
    if (draft('password').length < 8) {
      _errors['password'] = 'Minimal 8 karakter.';
      notifyListeners();
      return false;
    }
    if (draft('password') != draft('confirm')) {
      _errors['confirm'] = 'Kata sandi tidak sama.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.resetPassword(
        token: draft('resetToken'),
        newPassword: draft('password'),
      );
      await _authRepository.clearToken();
      final previousId = _currentUser?.id;
      if (previousId != null) {
        try {
          await _snapshots.clearUser(previousId);
          await _snapshots.clearMeta('user_id');
        } catch (_) {}
      }
      _currentUser = null;
      _currentSession = null;
      _pendingSyncCount = 0;
      _clearDomain();
      unawaited(loadCatalog());
      _toast = 'Kata sandi diperbarui. Silakan masuk.';
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword() async {
    if (!validate(['currentPassword', 'newPassword', 'confirm'])) return false;
    if (draft('newPassword').length < 8) {
      _errors['newPassword'] = 'Minimal 8 karakter.';
      notifyListeners();
      return false;
    }
    if (draft('newPassword') != draft('confirm')) {
      _errors['confirm'] = 'Kata sandi tidak sama.';
      notifyListeners();
      return false;
    }
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.changePassword(
        currentPassword: draft('currentPassword'),
        newPassword: draft('newPassword'),
      );
      _toast = 'Kata sandi berhasil diubah.';
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> requestEmailVerificationOtp() async {
    if (!validate(['email'])) return false;
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.requestEmailVerificationOtp(draft('email').trim());
      _draft['otpPurpose'] = 'email-verification';
      _toast = 'Kode OTP dikirim ke emailmu.';
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> verifyEmailOtp() async {
    if (!validate(['email', 'otp'])) return false;
    _authBusy = true;
    notifyListeners();
    try {
      _currentUser = await _authRepository.verifyEmailOtp(
        email: draft('email').trim(),
        code: draft('otp').trim(),
      );
      _toast = 'Email berhasil diverifikasi.';
      await resumePendingWrite();
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<bool> startGoogleSignIn() async {
    _authBusy = true;
    _errors.remove('auth');
    notifyListeners();
    try {
      final url = await _authRepository.googleAuthorizationUrl();
      final launched = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!launched) throw const AuthFailure('Tidak bisa membuka halaman Google.');
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } catch (_) {
      _errors['auth'] = 'Tidak bisa membuka halaman Google. Coba lagi.';
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<String?> handleAuthDeepLink(Uri uri) async {
    final segments = uri.pathSegments;
    final action = segments.isEmpty ? '' : segments.last;
    final token = uri.queryParameters['token'];
    final code = uri.queryParameters['code'];
    _authBusy = true;
    notifyListeners();
    try {
      if (action == 'reset-password' && token != null) {
        _draft['resetToken'] = token;
        _errors.remove('auth');
        return 'Atur ulang kata sandi';
      }
      if (action == 'google' && uri.queryParameters['error'] != null) {
        _errors['auth'] = 'Login Google gagal (${uri.queryParameters['error']}).';
        return 'Masuk';
      }
      if (action == 'google' && code != null) {
        await _setAuthenticated(await _authRepository.exchangeGoogleCode(code));
        await resumePendingWrite();
        return authDestination;
      }
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return loggedIn ? authDestination : 'Masuk';
    } finally {
      _authBusy = false;
      notifyListeners();
    }
    return null;
  }

  Future<void> loadSessions() async {
    _authBusy = true;
    _errors.remove('auth');
    notifyListeners();
    try {
      _sessions = await _authRepository.sessions();
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<void> revokeSession(String id) async {
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.revokeSession(id);
      if (id == _currentSession?.id) {
        await _authRepository.clearToken();
        final previousId = _currentUser?.id;
        if (previousId != null) {
          try {
            await _snapshots.clearUser(previousId);
            await _snapshots.clearMeta('user_id');
          } catch (_) {}
        }
        _currentUser = null;
        _pendingSyncCount = 0;
          _clearDomain();
        unawaited(loadCatalog());
      }
      await loadSessions();
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      notifyListeners();
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  Future<void> logout({bool allSessions = false}) async {
    final previousId = _currentUser?.id;
    try {
      await _authRepository.logout(allSessions: allSessions);
    } catch (_) {}
    if (previousId != null) {
      try {
        await _snapshots.clearUser(previousId);
        await _snapshots.clearMeta('user_id');
      } catch (_) {}
    }
    _currentUser = null;
    _currentSession = null;
    _sessions = const [];
    _sessionRestorePending = false;
    _pendingSyncCount = 0;
    _clearDomain();
    unawaited(loadCatalog());
    notifyListeners();
  }

  Future<void> _tryPreview() async {
    try {
      _simulation = await _domain.previewPlan(
        MealPlanPreviewRequest(
          startDate: _startDate,
          horizonDays: _horizon,
          entries: _draftEntries,
        ),
      );
    } catch (_) {}
  }

  Future<bool> addPantryItem() {
    if (_shouldGate) return _gateWrite(addPantryItem);
    return _runExclusive('addPantry', () async {
        if (!validate(['name', 'quantity', 'unit'])) return false;
        final parsed = _parseAmount(draft('quantity'));
        if (parsed == null || parsed <= 0) {
          _errors['quantity'] = 'Masukkan angka yang valid.';
          notifyListeners();
          return false;
        }
        final body = PantryCreate(
          name: draft('name').trim(),
          quantity: parsed,
          unit: draft('unit').trim(),
          personal: draft('personal') == 'true',
        );
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'POST',
          path: '/pantry',
          payload: body.toJson(),
        );
        final selected = ingredientById(draft('addSelected'));
        final ingredientId = body.personal
            ? op.clientRequestId
            : selected?.id ?? op.clientRequestId;
        final baseUnit = selected?.baseUnit ?? body.unit;
        final row = _optimisticPantry(
          id: op.clientRequestId,
          name: body.name,
          ingredientId: ingredientId,
          quantity: body.quantity,
          unit: body.unit,
          baseUnit: baseUnit,
          personal: body.personal,
        );
        await _commitLocal(
          snapshotWrites: {SnapshotKind.pantry: [...await _snapshotList(SnapshotKind.pantry), row]},
          operation: op,
        );
        _selectedIngredientId = op.clientRequestId;
        if (body.personal && !_ingredients.any((i) => i.id == ingredientId)) {
          _ingredients = [
            ..._ingredients,
            Ingredient(
              id: ingredientId,
              name: body.name,
              baseUnit: baseUnit,
              personal: true,
              availableUnits: [baseUnit],
            ),
          ];
        }
        _toast = 'Stok tersimpan · ${formatAmountUnit(body.quantity, body.unit)}';
        return true;
      }, local: true);
  }

  Future<bool> addPersonalPantryItem({required String name, required String rawAmount}) {
    if (_shouldGate) return _gateWrite(() => addPersonalPantryItem(name: name, rawAmount: rawAmount));
    return _runExclusive('addPantry', () async {
        _errors.clear();
        if (name.trim().isEmpty) {
          _errors['personalName'] = 'Kolom ini belum diisi.';
        }
        if (rawAmount.trim().isEmpty) {
          _errors['personalAmount'] = 'Kolom ini belum diisi.';
        }
        if (_errors.isNotEmpty) {
          notifyListeners();
          return false;
        }
        final parts = _splitAmountAndUnit(rawAmount, fallbackUnit: 'botol');
        if (parts.amount <= 0 || parts.unit.isEmpty) {
          _errors['personalAmount'] = 'Masukkan angka dan satuan yang valid.';
          notifyListeners();
          return false;
        }
        final body = PantryCreate(
          name: name.trim(),
          quantity: parts.amount,
          unit: parts.unit,
          personal: true,
        );
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'POST',
          path: '/pantry',
          payload: body.toJson(),
        );
        final row = _optimisticPantry(
          id: op.clientRequestId,
          name: body.name,
          ingredientId: op.clientRequestId,
          quantity: body.quantity,
          unit: body.unit,
          baseUnit: body.unit,
          personal: true,
        );
        await _commitLocal(
          snapshotWrites: {SnapshotKind.pantry: [...await _snapshotList(SnapshotKind.pantry), row]},
          operation: op,
        );
        _selectedIngredientId = op.clientRequestId;
        _toast = 'Stok tersimpan · ${formatAmountUnit(body.quantity, body.unit)}';
        return true;
      }, local: true);
  }

  Future<bool> updatePantryItem(
    String itemId, {
    String? quantityText,
    String? unitText,
  }) {
    if (_shouldGate) return _gateWrite(() => updatePantryItem(itemId, quantityText: quantityText, unitText: unitText));
    return _runExclusive('updatePantry', () async {
        final existing = _pantry.where((item) => item.id == itemId).firstOrNull;
        if (existing == null) return false;
        final rawQuantity = quantityText ?? draft('editQuantity');
        final rawUnit = unitText ?? draft('editUnit');
        final effectiveUnit = rawUnit.trim().isEmpty ? existing.unit : rawUnit.trim();
        final parsed = _parseAmount(
          rawQuantity.trim().isEmpty ? formatQuantity(existing.quantity) : rawQuantity,
        );
        _errors.clear();
        if (parsed == null || parsed < 0) {
          _errors['editQuantity'] = 'Masukkan angka yang valid.';
          notifyListeners();
          return false;
        }
        final body = PantryUpdate(quantity: parsed, unit: effectiveUnit);
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'PATCH',
          path: '/pantry/$itemId',
          payload: body.toJson(),
        );
        final rows = await _snapshotList(SnapshotKind.pantry);
        final updatedRows = [
          for (final raw in rows)
            (raw as Map<String, dynamic>)['id'] == itemId
                ? {
                    ...raw,
                    'quantity': parsed,
                    'unit': effectiveUnit,
                    'quantity_base': parsed,
                    'status': parsed <= 0 ? 'Habis' : 'Tersedia',
                  }
                : raw,
        ];
        await _commitLocal(
          snapshotWrites: {SnapshotKind.pantry: updatedRows},
          operation: op,
        );
        _toast = 'Perubahan disimpan · ${formatAmountUnit(parsed, effectiveUnit)}';
        return true;
      }, local: true);
  }

  Future<bool> deletePantryItem(String itemId) {
    if (_shouldGate) return _gateWrite(() => deletePantryItem(itemId));
    return _runExclusive('deletePantry', () async {
        final rows = await _snapshotList(SnapshotKind.pantry);
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'DELETE',
          path: '/pantry/$itemId',
        );
        await _commitLocal(
          snapshotWrites: {
            SnapshotKind.pantry: rows
                .where((raw) => (raw as Map<String, dynamic>)['id'] != itemId)
                .toList(),
          },
          operation: op,
        );
        if (_selectedIngredientId == itemId) {
          _selectedIngredientId = _pantry.firstOrNull?.id;
        }
        _toast = 'Bahan dihapus';
        return true;
      }, local: true);
  }

  Future<bool> toggleFavorite(String recipeId) {
    if (_shouldGate) return _gateWrite(() => toggleFavorite(recipeId));
    return _runExclusive('toggleFavorite', () async {
        final favorite = !isFavorite(recipeId);
        final matched = recipeById(recipeId);
        final summary = _favoriteRecipes.where((item) => item.id == recipeId).firstOrNull ??
            _featuredRecipe;
        final count = ((matched?.favoriteCount ?? summary?.favoriteCount ?? 0) +
                (favorite ? 1 : -1))
            .clamp(0, 1 << 30);
        final optimistic = RecipeSummary(
          id: recipeId,
          title: matched?.title ?? summary?.title ?? titleForRecipe(recipeId),
          servings: matched?.servings ?? summary?.servings ?? 1,
          sourceReference: matched?.sourceReference ?? summary?.sourceReference,
          favoriteCount: count,
          isFavorite: favorite,
        );
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: favorite ? 'PUT' : 'DELETE',
          path: '/recipes/$recipeId/favorite',
        );
        final favoriteRows = await _snapshotList(SnapshotKind.favorites);
        final nextFavorites = favorite
            ? [...favoriteRows.where((r) => (r as Map<String, dynamic>)['id'] != recipeId), _summaryJson(optimistic)]
            : favoriteRows.where((r) => (r as Map<String, dynamic>)['id'] != recipeId).toList();
        final featuredJson = _featuredRecipe == null
            ? null
            : _featuredRecipe!.id == recipeId
                ? _summaryJson(optimistic)
                : _summaryJson(_featuredRecipe!);
        await _commitLocal(
          snapshotWrites: {
            SnapshotKind.favorites: nextFavorites,
            SnapshotKind.featured: ?featuredJson,
          },
          operation: op,
        );
        _recipes = [
          for (final item in _recipes)
            item.id == recipeId
                ? item.copyWith(isFavorite: favorite, favoriteCount: count)
                : item,
        ];
        _recommendations = [
          for (final item in _recommendations)
            item.id == recipeId
                ? item.copyWith(isFavorite: favorite, favoriteCount: count)
                : item,
        ];
        _favoriteRecipes = favorite
            ? [..._favoriteRecipes.where((item) => item.id != recipeId), optimistic]
            : _favoriteRecipes.where((item) => item.id != recipeId).toList();
        if (_featuredRecipe?.id == recipeId) _featuredRecipe = optimistic;
        return true;
      }, local: true);
  }

  void selectIngredient(String id) {
    _selectedIngredientId = id;
    final item = selectedIngredient;
    _draft['editQuantity'] = item == null ? '' : formatQuantity(item.quantity);
    _draft['editUnit'] = item?.unit ?? '';
    _errors.clear();
    notifyListeners();
  }

  void selectRecipe(String id) {
    _selectedRecipeId = id;
    _errors.clear();
    notifyListeners();
  }

  void selectCookLog(String id) {
    _selectedCookLogId = id;
    notifyListeners();
  }

  void selectMealEntry(String? id) {
    _selectedMealEntryId = id;
    notifyListeners();
  }

  bool isMealCooked(String? entryId) {
    if (entryId == null) return false;
    return _cookedLogs.any((log) => log.mealPlanEntryId == entryId && !log.undone);
  }

  void selectPlan(String id) {
    final target = _plans.where((item) => item.id == id).firstOrNull;
    if (target == null) return;
    _selectedPlanId = target.id;
    _simulation = target.simulation;
    notifyListeners();
  }

  void openPlanInPlanner(MealPlan target) {
    _simDebounce?.cancel();
    _selectedPlanId = target.id;
    _editingPlanId = target.id;
    _startDate = target.startDate;
    _horizon = target.horizonDays;
    _draftEntries = [...target.entries];
    _simulation = target.simulation;
    _activeDay = null;
    _draft['planName'] = target.name ?? '';
    notifyListeners();
  }

  void startNewPlan({int horizon = 5}) {
    _simDebounce?.cancel();
    _editingPlanId = null;
    _startDate = DateTime.now();
    _horizon = horizon;
    _draftEntries = const [];
    _simulation = const [];
    _activeDay = null;
    _draft['planName'] = '';
    notifyListeners();
  }

  Future<bool> refreshSimulation() {
    if (_shouldGate) return _gateWrite(refreshSimulation);
    _simDebounce?.cancel();
    return _runExclusive('refreshSimulation', () async {
      await _tryPreview();
      return true;
    }, local: true);
  }

  Future<bool> addMealToPlan(
    DateTime entryDate,
    String recipeId, {
    int? servingsOverride,
  }) {
    if (_shouldGate) return _gateWrite(() => addMealToPlan(entryDate, recipeId, servingsOverride: servingsOverride));
    return _runExclusive('addMeal', () async {
        final exists = _draftEntries.any(
          (entry) =>
              entry.entryDate.year == entryDate.year &&
              entry.entryDate.month == entryDate.month &&
              entry.entryDate.day == entryDate.day &&
              entry.recipeId == recipeId,
        );
        if (exists) {
          _toast = 'Menu ini sudah ada di hari yang sama.';
          return false;
        }
        final entry = MealPlanEntry(
          id: '',
          entryDate: entryDate,
          recipeId: recipeId,
          servings: (servingsOverride ?? _portions).clamp(1, 20),
        );
        _draftEntries = [..._draftEntries, entry];
        _activeDay = entryDate;
        _simDebounce?.cancel();
        await _tryPreview();
        _toast = 'Menu ditambahkan ke ${formatDayShort(entryDate)}';
        return true;
      }, local: true);
  }

  Future<bool> removeMealFromPlan(DateTime entryDate, String recipeId) {
    if (_shouldGate) return _gateWrite(() => removeMealFromPlan(entryDate, recipeId));
    return _runExclusive('removeMeal', () async {
        _draftEntries = _draftEntries
            .where((entry) => !(entry.entryDate.year == entryDate.year &&
                entry.entryDate.month == entryDate.month &&
                entry.entryDate.day == entryDate.day &&
                entry.recipeId == recipeId))
            .toList();
        _simDebounce?.cancel();
        await _tryPreview();
        _toast = 'Menu dihapus dari ${formatDayShort(entryDate)}';
        return true;
      }, local: true);
  }

  Future<bool> updateMealPortions(
    DateTime entryDate,
    String recipeId,
    int value,
  ) async {
    if (_shouldGate) return _gateWrite(() => updateMealPortions(entryDate, recipeId, value));
    _draftEntries = [
      for (final entry in _draftEntries)
        entry.entryDate.year == entryDate.year &&
                entry.entryDate.month == entryDate.month &&
                entry.entryDate.day == entryDate.day &&
                entry.recipeId == recipeId
            ? MealPlanEntry(
                id: entry.id,
                entryDate: entry.entryDate,
                recipeId: entry.recipeId,
                servings: value.clamp(1, 20),
              )
            : entry,
    ];
    notifyListeners();
    _simDebounce?.cancel();
    _simDebounce = Timer(const Duration(milliseconds: 350), () {
      refreshSimulation();
    });
    return true;
  }

  Future<bool> saveDraft({String? newName}) =>
      savePlan(newName: newName, status: 'draft');

  Future<bool> saveActivePlan({String? newName}) =>
      savePlan(newName: newName, status: 'active');

  Future<bool> savePlan({
    String? newName,
    String status = 'active',
    String? toastMessage,
    String? targetPlanId,
  }) {
    if (_shouldGate) return _gateWrite(() => savePlan(newName: newName, status: status, toastMessage: toastMessage, targetPlanId: targetPlanId));
    return _runExclusive('savePlan', () async {
        _simDebounce?.cancel();
        final resolvedId = targetPlanId ?? _editingPlanId;
        final body = MealPlanSaveRequest(
          startDate: _startDate,
          horizonDays: _horizon,
          entries: _draftEntries,
          name: newName?.trim().isEmpty == true ? null : newName,
          status: status,
        );
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: resolvedId == null ? 'POST' : 'PUT',
          path: resolvedId == null ? '/meal-plans' : '/meal-plans/$resolvedId',
          payload: body.toJson(),
        );
        final planId = resolvedId ?? op.clientRequestId;
        final entriesJson = [
          for (var i = 0; i < _draftEntries.length; i++)
            {
              ..._draftEntries[i].toJson(),
              'id': _draftEntries[i].id.isEmpty ? '${op.clientRequestId}-$i' : _draftEntries[i].id,
            },
        ];
        final row = {
          'id': planId,
          'name': body.name,
          'start_date': body.toJson()['start_date'],
          'horizon_days': _horizon,
          'status': status,
          'entries': entriesJson,
          'simulation': const [],
        };
        final rows = await _snapshotList(SnapshotKind.plans);
        final next = [
          row,
          ...rows.where((raw) => (raw as Map<String, dynamic>)['id'] != planId),
        ];
        await _commitLocal(
          snapshotWrites: {SnapshotKind.plans: next},
          operation: op,
        );
        _selectedPlanId = planId;
        _editingPlanId = planId;
        _simulation = const [];
        _toast = toastMessage ??
            (status == 'draft' ? 'Draf tersimpan' : 'Rencana tersimpan');
        return true;
      }, local: true);
  }

  Future<bool> updatePlanMetadata({required String newName}) {
    final target = plan;
    if (target == null) return saveActivePlan(newName: newName);
    _startDate = target.startDate;
    _horizon = target.horizonDays;
    _draftEntries = target.entries;
    return savePlan(
      newName: newName,
      status: target.status,
      targetPlanId: target.id,
      toastMessage: target.isDraft ? 'Draf diperbarui' : 'Perubahan disimpan',
    );
  }

  Future<bool> deletePlan({String? planId}) {
    if (_shouldGate) return _gateWrite(() => deletePlan(planId: planId));
    return _runExclusive('deletePlan', () async {
        final targetId = planId ?? plan?.id;
        final existing = _plans.where((item) => item.id == targetId).firstOrNull;
        if (existing == null) return true;
        final rows = await _snapshotList(SnapshotKind.plans);
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'DELETE',
          path: '/meal-plans/${existing.id}',
        );
        await _commitLocal(
          snapshotWrites: {
            SnapshotKind.plans: rows
                .where((raw) => (raw as Map<String, dynamic>)['id'] != existing.id)
                .toList(),
          },
          operation: op,
        );
        if (_editingPlanId == existing.id) {
          _editingPlanId = null;
          _draftEntries = const [];
          _simulation = const [];
        }
        if (_selectedPlanId == existing.id) {
          final next = ongoingActivePlans.firstOrNull ?? _plans.firstOrNull;
          _selectedPlanId = next?.id;
          _simulation = next?.simulation ?? const [];
        }
        _toast = existing.isDraft ? 'Draf dihapus' : 'Rencana dihapus';
        return true;
      }, local: true);
  }

  Future<void> setHorizon(String value) async {
    if (_shouldGate) {
      await _gateWrite(() async {
        await setHorizon(value);
        return true;
      });
      return;
    }
    final parsed = int.tryParse(value.replaceAll(RegExp(r'\D'), ''));
    if (parsed == null || !{3, 5, 7}.contains(parsed)) return;
    _horizon = parsed;
    notifyListeners();
    if (_draftEntries.isNotEmpty) {
      await refreshSimulation();
    }
  }

  void setActiveDay(DateTime day) {
    _activeDay = day;
    notifyListeners();
  }

  void setPortions(int value) {
    _portions = value.clamp(1, 20);
    notifyListeners();
  }

  Future<bool> markCooked({
    Recipe? recipeOverride,
    int? portionsOverride,
    String? mealEntryId,
  }) {
    if (_shouldGate) return _gateWrite(() => markCooked(recipeOverride: recipeOverride, portionsOverride: portionsOverride, mealEntryId: mealEntryId));
    return _runExclusive('markCooked', () async {
        final recipe = recipeOverride ?? selectedRecipe;
        if (recipe == null) return false;
        final entryId = mealEntryId ?? _selectedMealEntryId;
        if (entryId != null && isMealCooked(entryId)) return false;
        final body = CookedLogCreate(
          recipeId: recipe.id,
          mealPlanEntryId: entryId,
          servings: (portionsOverride ?? _portions).clamp(1, 20),
        );
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'POST',
          path: '/cooked-logs',
          payload: body.toJson(),
        );
        final row = {
          'id': op.clientRequestId,
          'recipe_id': body.recipeId,
          'meal_plan_entry_id': body.mealPlanEntryId,
          'servings': body.servings,
          'cooked_at': DateTime.now().toUtc().toIso8601String(),
          'undone_at': null,
          'items': const [],
        };
        await _commitLocal(
          snapshotWrites: {
            SnapshotKind.cookedLogs: [...await _snapshotList(SnapshotKind.cookedLogs), row],
          },
          operation: op,
        );
        _lastCookItems = const [];
        _selectedCookLogId = op.clientRequestId;
        _toast = 'Stok sudah dipotong';
        return true;
      }, local: true);
  }

  Future<bool> undoCook(String id) {
    if (_shouldGate) return _gateWrite(() => undoCook(id));
    return _runExclusive('undoCook', () async {
        final rows = await _snapshotList(SnapshotKind.cookedLogs);
        final op = OutboxEntry.create(
          userId: _currentUser!.id,
          method: 'POST',
          path: '/cooked-logs/$id/undo',
        );
        final updated = [
          for (final raw in rows)
            (raw as Map<String, dynamic>)['id'] == id
                ? {...raw, 'undone_at': DateTime.now().toUtc().toIso8601String()}
                : raw,
        ];
        await _commitLocal(
          snapshotWrites: {SnapshotKind.cookedLogs: updated},
          operation: op,
        );
        _toast = 'Catatan dibatalkan';
        return true;
      }, local: true);
  }

  Future<bool> updateProfile({String? nameOverride, String? emailOverride}) async {
    final name = (nameOverride ?? draft('name')).trim();
    final email = (emailOverride ?? draft('email')).trim();
    _errors.clear();
    if (name.isEmpty) _errors['name'] = 'Kolom ini belum diisi.';
    if (email.isEmpty) _errors['email'] = 'Kolom ini belum diisi.';
    if (_currentUser == null) _errors['auth'] = 'Masuk dulu untuk mengubah profil.';
    if (_errors.isNotEmpty) {
      notifyListeners();
      return false;
    }
    final emailChanged = email.toLowerCase() != _currentUser!.email.toLowerCase();
    _authBusy = true;
    notifyListeners();
    try {
      final user = await _authRepository.updateProfile(name: name, email: email);
      _currentUser = user;
      _profile = Profile(
        id: user.id,
        name: user.name,
        email: user.email,
        emailVerified: user.emailVerified,
      );
      if (emailChanged) {
        _draft['email'] = user.email;
        _draft['otpPurpose'] = 'email-verification';
        try {
          await _authRepository.requestEmailVerificationOtp(user.email);
          _toast = 'Profil tersimpan. Kode verifikasi dikirim ke email baru.';
        } on AuthFailure catch (failure) {
          _errors['auth'] = failure.message;
          _toast = 'Profil tersimpan. Kirim ulang kode verifikasi dari layar berikutnya.';
        }
      } else {
        _toast = 'Profil berhasil disimpan.';
      }
      return true;
    } on AuthFailure catch (failure) {
      _errors['auth'] = failure.message;
      return false;
    } finally {
      _authBusy = false;
      notifyListeners();
    }
  }

  double? _parseAmount(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.').replaceAll('½', '0.5'));

  ({double amount, String unit}) _splitAmountAndUnit(
    String raw, {
    required String fallbackUnit,
  }) {
    final cleaned = raw.trim().replaceAll('½', '0.5').replaceAll(',', '.');
    final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$').firstMatch(cleaned);
    if (match == null) return (amount: 1, unit: fallbackUnit);
    final amount = double.tryParse(match.group(1)!) ?? 1;
    final unit = (match.group(2) ?? '').trim();
    return (amount: amount, unit: unit.isEmpty ? fallbackUnit : unit);
  }
}
