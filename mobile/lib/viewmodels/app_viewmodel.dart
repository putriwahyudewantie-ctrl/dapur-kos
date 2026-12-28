import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/format.dart';
import '../data/api_client.dart';
import '../data/auth_repository.dart';
import '../data/domain_repository.dart';
import '../data/models.dart';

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
  late final DomainRepository _domain;

  AppViewModel({AuthRepository? authRepository, DomainRepository? domainRepository})
      : _authRepository = authRepository ?? AuthRepository() {
    _domain = domainRepository ?? HttpDomainRepository(_authRepository.api);
    _authRepository.api.onUnauthorized = _handleUnauthorized;
  }

  final Map<String, String> _draft = {};
  final Map<String, String> _errors = {};
  bool _authInitializing = true;
  bool _authBusy = false;
  bool _domainLoading = false;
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
  String? _selectedIngredientId;
  String? _selectedRecipeId;
  String? _selectedCookLogId;
  String? _selectedMealEntryId;
  final Set<String> _shoppingChecked = {};
  String _toast = '';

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
  MealPlan? get plan => _plans.firstOrNull;
  List<CookedLog> get cookedLogs => _cookedLogs;
  List<PlanDay> get simulation => _simulation;
  List<CookedLogItem> get lastCookItems => _lastCookItems;
  Profile? get profile => _profile;

  bool get loggedIn => _currentUser != null;
  String get authDestination => _currentUser?.emailVerified == true ? 'Beranda' : 'Verifikasi email';
  bool get authInitializing => _authInitializing;
  bool get authBusy => _authBusy;
  bool get domainLoading => _domainLoading;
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
    _clearDomain();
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
    _selectedIngredientId = null;
    _selectedRecipeId = null;
    _selectedCookLogId = null;
    _selectedMealEntryId = null;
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
    _domainLoading = value;
    if (value) _domainError = null;
    notifyListeners();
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
      _domainLoading = false;
      notifyListeners();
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
        final ingredients = await _domain.ingredients();
        final pantry = await _domain.pantry();
        final recipes = await _domain.recipes();
        final recommendations = await _domain.recommendations();
        final featured = await _domain.featuredRecipe();
        final favorites = await _domain.favoriteRecipes();
        final plans = await _domain.plans();
        final cookedLogs = await _domain.cookedLogs();
        final profile = await _domain.profile();

        _ingredients = ingredients;
        _pantry = pantry;
        _recipes = recipes;
        _recommendations = recommendations;
        _featuredRecipe = featured;
        _favoriteRecipes = favorites;
        _plans = plans;
        _cookedLogs = cookedLogs;
        _profile = profile;

        final active = plans.firstOrNull;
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

  Future<void> restoreSession() async {
    try {
      final info = await _authRepository.sessionInfo();
      _currentUser = info.user;
      _currentSession = info.session;
      if (!info.user.emailVerified) {
        _draft['email'] = info.user.email;
        _draft['otpPurpose'] = 'email-verification';
      }
      await loadDomain();
    } on AuthFailure catch (failure) {
      await _authRepository.clearToken();
      if (failure.code != 'unauthorized') _errors['startup'] = failure.message;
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
    _toast = '';
    try {
      _currentSession = (await _authRepository.sessionInfo()).session;
    } catch (_) {
      _currentSession = null;
    }
    await loadDomain();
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
      _currentUser = null;
      _currentSession = null;
      _clearDomain();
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
        _currentUser = null;
        _clearDomain();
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
    try {
      await _authRepository.logout(allSessions: allSessions);
    } catch (_) {}
    _currentUser = null;
    _currentSession = null;
    _sessions = const [];
    _clearDomain();
    notifyListeners();
  }

  void _upsertPantry(PantryItem item) {
    final index = _pantry.indexWhere((existing) => existing.id == item.id);
    if (index == -1) {
      _pantry = [..._pantry, item];
    } else {
      _pantry = [
        for (var i = 0; i < _pantry.length; i++)
          i == index ? item : _pantry[i],
      ];
    }
  }

  Future<void> _refreshDerivedDomain() async {
    final recipesFuture = _domain.recipes();
    final recommendationsFuture = _domain.recommendations();
    final simulationFuture = _domain.previewPlan(
      MealPlanPreviewRequest(
        startDate: _startDate,
        horizonDays: _horizon,
        entries: _draftEntries,
      ),
    );
    _recipes = await recipesFuture;
    _recommendations = await recommendationsFuture;
    _simulation = await simulationFuture;
  }

  Future<bool> addPantryItem() => runDomainAction(() async {
        if (!validate(['name', 'quantity', 'unit'])) return false;
        final parsed = _parseAmount(draft('quantity'));
        if (parsed == null || parsed <= 0) {
          _errors['quantity'] = 'Masukkan angka yang valid.';
          notifyListeners();
          return false;
        }
        final created = await _domain.addPantry(
          PantryCreate(
            name: draft('name').trim(),
            quantity: parsed,
            unit: draft('unit').trim(),
            personal: draft('personal') == 'true',
          ),
        );
        _upsertPantry(created);
        _selectedIngredientId = created.id;
        if (!created.personal) await _refreshDerivedDomain();
        _toast = 'Stok tersimpan · ${created.name} ${formatAmountUnit(created.quantity, created.unit)}';
        return true;
      });

  Future<bool> addPersonalPantryItem({required String name, required String rawAmount}) =>
      runDomainAction(() async {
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
        final created = await _domain.addPantry(
          PantryCreate(
            name: name.trim(),
            quantity: parts.amount,
            unit: parts.unit,
            personal: true,
          ),
        );
        _upsertPantry(created);
        _selectedIngredientId = created.id;
        _toast = 'Stok tersimpan · ${created.name} ${formatAmountUnit(created.quantity, created.unit)}';
        return true;
      });

  Future<bool> updatePantryItem(
    String itemId, {
    String? quantityText,
    String? unitText,
  }) =>
      runDomainAction(() async {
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
        final updated = await _domain.updatePantry(
          itemId,
          PantryUpdate(quantity: parsed, unit: effectiveUnit),
        );
        _upsertPantry(updated);
        if (!updated.personal) await _refreshDerivedDomain();
        _toast = 'Perubahan disimpan · ${updated.name} ${formatAmountUnit(updated.quantity, updated.unit)}';
        return true;
      });

  Future<bool> deletePantryItem(String itemId) => runDomainAction(() async {
        final removed = _pantry.where((item) => item.id == itemId).firstOrNull;
        await _domain.deletePantry(itemId);
        _pantry = _pantry.where((item) => item.id != itemId).toList();
        if (_selectedIngredientId == itemId) {
          _selectedIngredientId = _pantry.firstOrNull?.id;
        }
        if (removed != null && !removed.personal) await _refreshDerivedDomain();
        _toast = 'Bahan dihapus';
        return true;
      });

  Future<bool> toggleFavorite(String recipeId) => runDomainAction(() async {
        final favorite = !isFavorite(recipeId);
        final out = await _domain.setFavorite(recipeId, favorite: favorite);
        _recipes = [
          for (final item in _recipes)
            item.id == recipeId
                ? item.copyWith(isFavorite: out.isFavorite, favoriteCount: out.favoriteCount)
                : item,
        ];
        _recommendations = [
          for (final item in _recommendations)
            item.id == recipeId
                ? item.copyWith(isFavorite: out.isFavorite, favoriteCount: out.favoriteCount)
                : item,
        ];
        _favoriteRecipes = favorite
            ? [..._favoriteRecipes.where((item) => item.id != recipeId), out]
            : _favoriteRecipes.where((item) => item.id != recipeId).toList();
        if (_featuredRecipe?.id == recipeId) _featuredRecipe = out;
        return true;
      });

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

  Future<bool> refreshSimulation() => runDomainAction(() async {
        _simulation = await _domain.previewPlan(
          MealPlanPreviewRequest(
            startDate: _startDate,
            horizonDays: _horizon,
            entries: _draftEntries,
          ),
        );
        return true;
      });

  Future<bool> addMealToPlan(
    DateTime entryDate,
    String recipeId, {
    int? servingsOverride,
  }) =>
      runDomainAction(() async {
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
        _simulation = await _domain.previewPlan(
          MealPlanPreviewRequest(
            startDate: _startDate,
            horizonDays: _horizon,
            entries: _draftEntries,
          ),
        );
        _toast = 'Menu ditambahkan ke ${formatDayShort(entryDate)}';
        return true;
      });

  Future<bool> updateMealPortions(
    DateTime entryDate,
    String recipeId,
    int value,
  ) =>
      runDomainAction(() async {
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
        _simulation = await _domain.previewPlan(
          MealPlanPreviewRequest(
            startDate: _startDate,
            horizonDays: _horizon,
            entries: _draftEntries,
          ),
        );
        return true;
      });

  Future<bool> savePlan({String? newName}) => runDomainAction(() async {
        final saved = await _domain.savePlan(
          MealPlanSaveRequest(
            startDate: _startDate,
            horizonDays: _horizon,
            entries: _draftEntries,
            name: newName?.trim().isEmpty == true ? null : newName,
          ),
          planId: plan?.id,
        );
        _plans = [saved, ..._plans.where((item) => item.id != saved.id)];
        _draftEntries = saved.entries;
        _simulation = saved.simulation;
        _toast = 'Draf tersimpan';
        return true;
      });

  Future<bool> deletePlan() => runDomainAction(() async {
        final existing = plan;
        if (existing == null) return true;
        await _domain.deletePlan(existing.id);
        _plans = _plans.where((item) => item.id != existing.id).toList();
        _draftEntries = const [];
        _simulation = const [];
        _toast = 'Rencana dihapus';
        return true;
      });

  Future<void> setHorizon(String value) async {
    final parsed = int.tryParse(value.replaceAll(RegExp(r'\D'), ''));
    if (parsed == null || !{3, 5, 7}.contains(parsed)) return;
    _horizon = parsed;
    await refreshSimulation();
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
  }) =>
      runDomainAction(() async {
        final recipe = recipeOverride ?? selectedRecipe;
        if (recipe == null) return false;
        final entryId = mealEntryId ?? _selectedMealEntryId;
        if (entryId != null && isMealCooked(entryId)) return false;
        final log = await _domain.markCooked(
          CookedLogCreate(
            recipeId: recipe.id,
            mealPlanEntryId: entryId,
            servings: (portionsOverride ?? _portions).clamp(1, 20),
          ),
        );
        _cookedLogs = await _domain.cookedLogs();
        _pantry = await _domain.pantry();
        await _refreshDerivedDomain();
        _lastCookItems = log.items;
        _selectedCookLogId = log.id;
        _toast = 'Stok sudah dipotong';
        return true;
      });

  Future<bool> undoCook(String id) => runDomainAction(() async {
        await _domain.undoCook(id);
        _cookedLogs = await _domain.cookedLogs();
        _pantry = await _domain.pantry();
        await _refreshDerivedDomain();
        _toast = 'Catatan dibatalkan';
        return true;
      });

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
