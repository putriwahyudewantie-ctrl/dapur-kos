import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/auth_repository.dart';
import '../data/models.dart';
import '../data/repository.dart';

class AppViewModel extends ChangeNotifier {
  final AppRepository _repo = AppRepository();
  final AuthRepository _authRepository;

  AppViewModel({AuthRepository? authRepository}) : _authRepository = authRepository ?? AuthRepository();

  // =============================================================
  // DEV ONLY — HAPUS SEBELUM FINAL / PRODUCTION
  // true = lewati seluruh auth server, langsung masuk Stok pakai
  // user dummy (tanpa input email/password, tanpa panggil API).
  // Cara pakai: ubah ke true saat development UI, lalu KEMBALIKAN
  // ke false (atau hapus flag + _applyDevBypass + guard di
  // restoreSession/login/logout) saat auth sudah final.
  // JANGAN commit dalam kondisi true.
  // =============================================================
  static const bool devBypassAuth = false;

  void _applyDevBypass() {
    _currentUser = const AuthUser(
      id: 'dev-user',
      email: 'dev@dapurkos.local',
      name: 'Dev',
      emailVerified: true,
    );
    _currentSession = AuthSession(
      id: 'dev-session',
      createdAt: DateTime.utc(2026, 1, 1),
      expiresAt: DateTime.utc(2099, 1, 1),
    );
    _draft['email'] = _currentUser!.email;
    _draft['name'] = 'Dev';
  }

  final Map<String, String> _draft = {};
  final Map<String, String> _errors = {};
  bool _authInitializing = true;
  bool _authBusy = false;
  AuthUser? _currentUser;
  AuthSession? _currentSession;
  List<AuthSession> _sessions = const [];

  List<PantryItem> get pantry => List.unmodifiable(_repo.pantry);
  List<PantryItem> get activePantry => _repo.pantry.where((p) => !p.isOutOfStock).toList();
  List<PantryItem> get expiringSoon => _repo.pantry.where((p) => p.isExpiringSoon).toList();
  List<PantryItem> get outOfStock => _repo.pantry.where((p) => p.isOutOfStock).toList();
  List<Recipe> get recipes => List.unmodifiable(_repo.recipes);
  List<Recipe> get allSearchableRecipes => List.unmodifiable([..._repo.recipes, ..._repo.searchCatalogExtras]);
  List<CookedLog> get cookedLogs => List.unmodifiable(_repo.cookedLogs);
  List<StockDelta> get lastCookDeltas => List.unmodifiable(_repo.lastCookDeltas);
  MealPlan? get plan => _repo.plan;
  UserProfile get profile => _repo.profile;
  ReminderSettings get reminder => _repo.reminder;
  bool get loggedIn => _currentUser != null;
  String get authDestination => _currentUser?.emailVerified == true ? 'Stok' : 'Verifikasi email';
  bool get authInitializing => _authInitializing;
  bool get authBusy => _authBusy;
  AuthUser? get currentUser => _currentUser;
  String get displayName {
    final user = _currentUser;
    if (user == null) return _repo.profile.name;
    final name = user.name?.trim();
    return name == null || name.isEmpty ? user.email.split('@').first : name;
  }

  String get displayEmail => _currentUser?.email ?? _repo.profile.email;
  String? get currentSessionId => _currentSession?.id;
  List<AuthSession> get sessionsList => List.unmodifiable(_sessions);
  String get toast => _repo.toast;
  int get horizon => _repo.horizon;
  String get activeDay => _repo.activeDay;
  int get portions => _repo.portions;
  String get selectedIngredientName => _repo.selectedIngredientName;
  String get selectedRecipeName => _repo.selectedRecipeName;
  String get selectedCookLogId => _repo.selectedCookLogId;
  String? get selectedMealEntryId => _repo.selectedMealEntryId;
  String get outOfStockLabel => '${outOfStock.length} bahan sudah habis';

  static const Map<String, String> _aliases = {
    'baput': 'Bawang putih',
    'bawang putih': 'Bawang putih',
    'bamer': 'Bawang merah',
    'bawang merah': 'Bawang merah',
    'cabe': 'Cabe',
    'cabai': 'Cabe',
    'tomat merah': 'Tomat',
    'tomato': 'Tomat',
    'tomat': 'Tomat',
    'kangkung': 'Kangkung',
    'bayam': 'Kangkung',
    'telur': 'Telur',
    'telur ayam': 'Telur',
    'ayam': 'Ayam',
    'tahu': 'Tahu',
    'wortel': 'Wortel',
    'nasi': 'Nasi',
    'terigu': 'Terigu',
    'tepung terigu': 'Terigu',
    'pisang': 'Pisang',
    'madu': 'Madu',
    'susu': 'Susu',
  };

  static const Map<String, double> _gramsPerUnit = {
    'buah': 100,
    'butir': 55,
    'iket': 100,
    'potong': 100,
    'siung': 5,
    'sdm': 15,
    'botol': 250,
    'gram': 1,
    'g': 1,
    'ml': 1,
  };

  static const Map<String, int> _shelfLifeByName = {
    'Tomat': 7,
    'Kangkung': 3,
    'Ayam': 2,
    'Tahu': 3,
    'Telur': 7,
    'Bawang putih': 14,
    'Wortel': 14,
    'Pisang': 5,
    'Susu': 7,
    'Terigu': 90,
    'Madu': 365,
  };

  static const List<String> catalogIngredients = [
    'Tomat',
    'Telur',
    'Kangkung',
    'Tahu',
    'Ayam',
    'Bawang putih',
    'Wortel',
  ];

  static const Map<String, String> defaultUnitByName = {
    'Tomat': 'buah',
    'Telur': 'butir',
    'Kangkung': 'iket',
    'Tahu': 'potong',
    'Ayam': 'potong',
    'Bawang putih': 'siung',
    'Wortel': 'buah',
    'Madu': 'g',
  };

  String normalizeName(String raw) {
    final key = raw.trim().toLowerCase();
    return _aliases[key] ?? raw.trim();
  }

  String estimateWeightLabel(double amount, String unit) {
    final normalizedUnit = unit.trim().toLowerCase();
    if (normalizedUnit == 'gram' || normalizedUnit == 'g' || normalizedUnit == 'ml') {
      return '${_fmtNum(amount)} ${normalizedUnit == 'ml' ? 'ml' : 'g'}';
    }
    final factor = _gramsPerUnit[normalizedUnit];
    if (factor == null) return 'perkiraan belum tersedia';
    return '≈ ${_fmtNum(amount * factor)} g';
  }

  String estimateExpiryText(String ingredientName, String purchaseLabel) {
    final days = _shelfLifeByName[normalizeName(ingredientName)] ?? 7;
    final baseDay = purchaseLabel == 'Kemarin' ? 21 : 22;
    final expDay = baseDay + days;
    if (expDay <= 31) {
      return 'Perkiraan habis $expDay Des 2026 · perkiraan';
    }
    final janDay = expDay - 31;
    return 'Perkiraan habis $janDay Jan 2027 · perkiraan';
  }

  String expiryBadgeFor(PantryItem item) {
    if (item.exactExpiry.isNotEmpty && item.exactExpiry != '—') {
      return 'Kedaluwarsa ${item.exactExpiry} (pasti)';
    }
    if (item.status.startsWith('Segera')) {
      return item.status.replaceFirst('Segera', 'Perkiraan');
    }
    if (item.isOutOfStock) return 'Habis';
    return 'Perkiraan · aman';
  }

  int recipeUsageCount(String ingredientName) {
    final norm = normalizeName(ingredientName).toLowerCase();
    return _repo.recipes.where((r) => r.ingredients.any((i) => normalizeName(i.name).toLowerCase() == norm)).length;
  }

  PantryItem get selectedIngredient =>
      _repo.pantry.firstWhere((p) => p.name == _repo.selectedIngredientName, orElse: () => _repo.pantry.first);

  Recipe get selectedRecipe =>
      allSearchableRecipes.firstWhere((r) => r.name == _repo.selectedRecipeName, orElse: () => _repo.recipes.first);

  CookedLog? get selectedCookLog {
    for (final log in _repo.cookedLogs) {
      if (log.id == _repo.selectedCookLogId) return log;
    }
    return _repo.cookedLogs.isEmpty ? null : _repo.cookedLogs.first;
  }

  void selectIngredient(String name) {
    _repo.selectedIngredientName = name;
    final item = selectedIngredient;
    _draft['editAmount'] = _fmtNum(item.amount);
    _draft['editUnit'] = item.unit;
    _draft['editPurchaseDate'] = item.purchasedAt;
    _draft['editExactExpiry'] = item.exactExpiry.isEmpty ? '—' : item.exactExpiry;
    _errors.clear();
    notifyListeners();
  }

  void selectRecipe(String name) {
    _repo.selectedRecipeName = name;
    final r = selectedRecipe;
    _draft['recipeName'] = r.name;
    _draft['recipeSteps'] = r.steps.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n');
    _errors.clear();
    notifyListeners();
  }

  void selectCookLog(String id) {
    _repo.selectedCookLogId = id;
    notifyListeners();
  }

  void selectMealEntry(String? id) {
    _repo.selectedMealEntryId = id;
    notifyListeners();
  }

  List<RecipeIngredient> availableIngredientsFor(Recipe recipe) {
    final stockNames = activePantry.map((p) => normalizeName(p.name).toLowerCase()).toSet();
    final missingLower = recipe.missing.trim().toLowerCase();
    return recipe.ingredients.where((ing) {
      final norm = normalizeName(ing.name).toLowerCase();
      if (missingLower.isNotEmpty && norm == missingLower) return false;
      if (stockNames.contains(norm)) return true;
      return missingLower.isEmpty || norm != missingLower;
    }).toList();
  }

  List<RecipeIngredient> missingIngredientsFor(Recipe recipe) {
    final missingLower = recipe.missing.trim().toLowerCase();
    if (missingLower.isEmpty) return const [];
    final exact = recipe.ingredients.where((i) => normalizeName(i.name).toLowerCase() == missingLower).toList();
    if (exact.isNotEmpty) return exact;
    return [RecipeIngredient(recipe.missing, 'secukupnya')];
  }

  List<({PantryItem? item, String displayName, String meta, bool isAlias})> searchPantry(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return activePantry.map((p) => (item: p, displayName: p.name, meta: p.amountLabel, isAlias: false)).toList();
    }
    final results = <({PantryItem? item, String displayName, String meta, bool isAlias})>[];
    final seen = <String>{};
    for (final p in _repo.pantry) {
      if (p.name.toLowerCase().contains(q)) {
        results.add((item: p, displayName: p.name, meta: '${p.amountLabel} · ${expiryBadgeFor(p)}', isAlias: false));
        seen.add(p.name.toLowerCase());
      }
    }
    for (final entry in _aliases.entries) {
      if (entry.key.contains(q)) {
        final canonical = entry.value;
        if (entry.key == canonical.toLowerCase()) continue;
        final matchedItem = _repo.pantry.where((p) => p.name.toLowerCase() == canonical.toLowerCase()).firstOrNull;
        if (matchedItem != null) {
          final label = entry.key[0].toUpperCase() + entry.key.substring(1);
          results.add((item: matchedItem, displayName: label, meta: 'Alias → $canonical', isAlias: true));
        }
      }
    }
    return results;
  }

  List<Recipe> searchRecipes(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allSearchableRecipes;
    return allSearchableRecipes.where((r) {
      if (r.name.toLowerCase().contains(q)) return true;
      return r.ingredients.any((i) => i.name.toLowerCase().contains(q));
    }).toList();
  }

  bool isShoppingChecked(String name) => _repo.shoppingChecked.contains(name);

  int get shoppingCheckedCount => _repo.shoppingChecked.length;

  void toggleShoppingItem(String name) {
    if (!_repo.shoppingChecked.remove(name)) {
      _repo.shoppingChecked.add(name);
    }
    notifyListeners();
  }

  Set<String> get favoriteRecipes => Set.unmodifiable(_repo.favoriteRecipes);

  bool isFavorite(String name) => _repo.favoriteRecipes.contains(name);

  int favoriteCount(String name) => _repo.globalFavoriteCounts[name] ?? 0;

  Recipe get featuredRecipe =>
      _repo.recipes.reduce((best, r) => favoriteCount(r.name) > favoriteCount(best.name) ? r : best);

  void toggleFavorite(String name) {
    if (!_repo.favoriteRecipes.remove(name)) {
      _repo.favoriteRecipes.add(name);
      _repo.globalFavoriteCounts[name] = favoriteCount(name) + 1;
    } else {
      _repo.globalFavoriteCounts[name] = favoriteCount(name) > 0 ? favoriteCount(name) - 1 : 0;
    }
    notifyListeners();
  }

  String draft(String key) => _draft[key] ?? '';
  String error(String key) => _errors[key] ?? '';
  String? errorOrNull(String key) => _errors[key];

  void setDraft(String key, String value) {
    _draft[key] = value;
    _errors.remove(key);
    _errors.remove('auth');
    notifyListeners();
  }

  void seedDraft(Map<String, String> values) {
    for (final entry in values.entries) {
      _draft.putIfAbsent(entry.key, () => entry.value);
    }
    notifyListeners();
  }

  void clearErrors() {
    _errors.clear();
    notifyListeners();
  }

  void clearDraft() {
    _draft.clear();
    _errors.clear();
    notifyListeners();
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

  Future<void> restoreSession() async {
    if (devBypassAuth) { // DEV ONLY — hapus saat final
      _applyDevBypass();
      _authInitializing = false;
      notifyListeners();
      return;
    }
    try {
      final info = await _authRepository.sessionInfo();
      _currentUser = info.user;
      _currentSession = info.session;
      if (!info.user.emailVerified) {
        _draft['email'] = info.user.email;
        _draft['otpPurpose'] = 'email-verification';
      }
    } on AuthFailure catch (failure) {
      await _authRepository.clearToken();
      if (failure.code != 'unauthorized') _errors['startup'] = failure.message;
    } finally {
      _authInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login() async {
    if (devBypassAuth) { // DEV ONLY — hapus saat final
      _applyDevBypass();
      notifyListeners();
      return true;
    }
    if (!validate(['email', 'password'])) return false;
    _authBusy = true;
    _errors.remove('auth');
    notifyListeners();
    try {
      final user = await _authRepository.login(email: draft('email').trim(), password: draft('password'));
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
      _repo.toast = 'Kode verifikasi dikirim ke emailmu.';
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
    _repo.toast = '';
    try {
      _currentSession = (await _authRepository.sessionInfo()).session;
    } catch (_) {
      _currentSession = null;
    }
    notifyListeners();
  }

  Future<bool> requestPasswordReset() async {
    if (!validate(['email'])) return false;
    _authBusy = true;
    notifyListeners();
    try {
      await _authRepository.requestPasswordReset(draft('email').trim());
      _repo.toast = 'Jika email terdaftar, tautan reset akan dikirim.';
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
      await _authRepository.resetPassword(token: draft('resetToken'), newPassword: draft('password'));
      await _authRepository.clearToken();
      _currentUser = null;
      _currentSession = null;
      _repo.toast = 'Kata sandi diperbarui. Silakan masuk.';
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
      _repo.toast = 'Kata sandi berhasil diubah.';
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
      _repo.toast = 'Kode OTP dikirim ke emailmu.';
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
      _currentUser = await _authRepository.verifyEmailOtp(email: draft('email').trim(), code: draft('otp').trim());
      _repo.toast = 'Email berhasil diverifikasi.';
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
    if (devBypassAuth) { // DEV ONLY — hapus saat final
      _currentUser = null;
      _currentSession = null;
      _sessions = const [];
      notifyListeners();
      return;
    }
    try {
      await _authRepository.logout(allSessions: allSessions);
    } catch (_) {}
    _currentUser = null;
    _currentSession = null;
    _sessions = const [];
    notifyListeners();
  }

  void addPantryItem() {
    if (!validate(['name', 'amount', 'unit'])) return;
    final parsed = _parseAmount(draft('amount'));
    if (parsed == null || parsed <= 0) {
      _errors['amount'] = 'Masukkan angka yang valid.';
      notifyListeners();
      return;
    }
    final normalized = normalizeName(draft('name'));
    final unit = draft('unit').replaceAll('?', '').trim();
    final purchased = draft('purchaseDate').isEmpty ? '21 Des 2026' : draft('purchaseDate');
    final isPersonal = draft('personal') == 'true';
    final existingIdx = _repo.pantry.indexWhere((p) => p.name.toLowerCase() == normalized.toLowerCase());
    if (existingIdx != -1) {
      final old = _repo.pantry[existingIdx];
      _repo.pantry[existingIdx] = old.copyWith(
        amount: old.amount + parsed,
        unit: unit,
        status: old.isOutOfStock ? 'Aman' : old.status,
        purchasedAt: purchased,
      );
    } else {
      _repo.pantry.add(
        PantryItem(
          name: normalized,
          amount: parsed,
          unit: unit,
          status: 'Aman',
          purchasedAt: purchased,
          shelfLifeDays: _shelfLifeByName[normalized] ?? 7,
          personal: isPersonal,
        ),
      );
    }
    _repo.toast = 'Stok tersimpan · $normalized ${_fmtNum(parsed)} $unit';
    notifyListeners();
  }

  bool addPersonalPantryItem({required String name, required String rawAmount}) {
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
    final normalized = normalizeName(name);
    _repo.pantry.add(
      PantryItem(
        name: normalized,
        amount: parts.amount,
        unit: parts.unit,
        status: 'Aman',
        purchasedAt: '22 Des 2026',
        shelfLifeDays: 90,
        personal: true,
      ),
    );
    _repo.toast = 'Stok tersimpan · $normalized ${_fmtNum(parts.amount)} ${parts.unit}';
    notifyListeners();
    return true;
  }

  bool updatePantryItem(
    String name, {
    String? amountText,
    String? unitText,
    String? purchaseDate,
    String? exactExpiry,
  }) {
    final index = _repo.pantry.indexWhere((p) => p.name == name);
    if (index == -1) return false;
    final old = _repo.pantry[index];
    final rawAmount = amountText ?? draft('editAmount');
    final rawUnit = (unitText ?? draft('editUnit')).replaceAll('?', '').trim();
    final effectiveUnit = rawUnit.isEmpty ? old.unit : rawUnit;
    final parsed = _parseAmount(rawAmount.isEmpty ? _fmtNum(old.amount) : rawAmount);
    _errors.clear();
    if (parsed == null || parsed < 0) {
      _errors['editAmount'] = 'Masukkan angka yang valid.';
      notifyListeners();
      return false;
    }
    final cleanedExpiry = (exactExpiry ?? draft('editExactExpiry')).trim();
    _repo.pantry[index] = old.copyWith(
      amount: parsed,
      unit: effectiveUnit,
      status: parsed <= 0 ? 'Habis' : old.status,
      purchasedAt: (purchaseDate ?? draft('editPurchaseDate')).trim().isEmpty
          ? old.purchasedAt
          : (purchaseDate ?? draft('editPurchaseDate')).trim(),
      exactExpiry: cleanedExpiry == '—' ? '' : cleanedExpiry,
    );
    _repo.toast = 'Perubahan disimpan · $name ${_fmtNum(parsed)} $effectiveUnit';
    notifyListeners();
    return true;
  }

  void deletePantryItem(String name) {
    _repo.pantry.removeWhere((p) => p.name == name);
    _repo.toast = 'Bahan dihapus';
    if (_repo.selectedIngredientName == name && _repo.pantry.isNotEmpty) {
      _repo.selectedIngredientName = _repo.pantry.first.name;
    }
    notifyListeners();
  }

  bool isMealCooked(String? entryId) {
    if (entryId == null) return false;
    final plan = _repo.plan;
    if (plan != null) {
      for (final day in plan.days) {
        for (final meal in day.meals) {
          if (meal.id == entryId && meal.cooked) return true;
        }
      }
    }
    return _repo.cookedLogs.any((l) => l.mealPlanEntryId == entryId && !l.undone);
  }

  bool markCooked({Recipe? recipeOverride, int? portionsOverride, String? mealEntryId}) {
    final targetEntryId = mealEntryId ?? _repo.selectedMealEntryId;
    if (targetEntryId != null && isMealCooked(targetEntryId)) {
      return false;
    }
    final recipe = recipeOverride ?? selectedRecipe;
    final usedPortions = portionsOverride ?? _repo.portions;
    final scale = usedPortions / (recipe.servings <= 0 ? 2 : recipe.servings);

    final deltas = <StockDelta>[];
    for (final ing in recipe.ingredients) {
      final norm = normalizeName(ing.name);
      final idx = _repo.pantry.indexWhere((p) => normalizeName(p.name).toLowerCase() == norm.toLowerCase());
      if (idx == -1) continue;
      final item = _repo.pantry[idx];
      final needed = _parseLeadingNumber(ing.amount) * scale;
      final deduct = needed > 0 ? needed : 0.0;
      if (deduct <= 0) continue;
      final before = item.amount;
      final after = (before - deduct).clamp(0.0, double.infinity);
      _repo.pantry[idx] = item.copyWith(amount: after, status: after <= 0 ? 'Habis' : item.status);
      deltas.add(StockDelta(name: item.name, amount: before - after, unit: item.unit, before: before, after: after));
    }

    if (deltas.isEmpty) {
      final telurIdx = _repo.pantry.indexWhere((p) => p.name == 'Telur');
      if (telurIdx != -1) {
        final item = _repo.pantry[telurIdx];
        final after = (item.amount - 2).clamp(0.0, double.infinity);
        _repo.pantry[telurIdx] = item.copyWith(amount: after, status: after <= 0 ? 'Habis' : item.status);
        deltas.add(
          StockDelta(name: 'Telur', amount: item.amount - after, unit: item.unit, before: item.amount, after: after),
        );
      }
    }

    final detailText = deltas.take(2).map((d) => '${d.name} ${_fmtNum(d.amount)} ${d.unit}').join(', ');
    _repo.lastCookDeltas = deltas;

    if (targetEntryId != null && _repo.plan != null) {
      final updatedDays = _repo.plan!.days.map((d) {
        final updatedMeals = d.meals.map((m) => m.id == targetEntryId ? m.copyWith(cooked: true) : m).toList();
        return d.copyWith(meals: updatedMeals);
      }).toList();
      _repo.plan = _repo.plan!.copyWith(days: updatedDays);
    }

    final logId = DateTime.now().microsecondsSinceEpoch.toString();
    _repo.cookedLogs.insert(
      0,
      CookedLog(
        id: logId,
        recipeName: recipe.name,
        date: '22 Des 2026',
        detail: detailText.isEmpty ? 'Stok disesuaikan' : detailText,
        mealPlanEntryId: targetEntryId,
        deltas: deltas,
      ),
    );
    _repo.selectedCookLogId = logId;
    _repo.toast = 'Stok sudah dipotong';
    notifyListeners();
    return true;
  }

  void undoCook(String id) {
    for (final log in _repo.cookedLogs) {
      if (log.id == id && !log.undone) {
        log.undone = true;
        if (log.deltas.isNotEmpty) {
          for (final d in log.deltas) {
            final idx = _repo.pantry.indexWhere((p) => p.name == d.name);
            if (idx != -1) {
              final item = _repo.pantry[idx];
              final restored = item.amount + d.amount;
              _repo.pantry[idx] = item.copyWith(
                amount: restored,
                status: item.status == 'Habis' && restored > 0 ? 'Aman' : item.status,
              );
            }
          }
        } else {
          final index = _repo.pantry.indexWhere((p) => p.name == 'Telur');
          if (index != -1) {
            final item = _repo.pantry[index];
            _repo.pantry[index] = item.copyWith(amount: item.amount + 2);
          }
        }
        if (log.mealPlanEntryId != null && _repo.plan != null) {
          final updatedDays = _repo.plan!.days.map((d) {
            final updatedMeals = d.meals
                .map((m) => m.id == log.mealPlanEntryId ? m.copyWith(cooked: false) : m)
                .toList();
            return d.copyWith(meals: updatedMeals);
          }).toList();
          _repo.plan = _repo.plan!.copyWith(days: updatedDays);
        }
        _repo.toast = 'Catatan dibatalkan';
        notifyListeners();
        return;
      }
    }
  }

  void addMealToPlan(String dayLabel, String recipeName, {int? portionsOverride}) {
    final current =
        _repo.plan ??
        const MealPlan(
          name: 'Rencana 5 hari',
          dateRange: '22–26 Des 2026',
          daysBuilt: 0,
          totalDays: 5,
          days: [
            MealDay(day: 'Sen 22', menu: ''),
            MealDay(day: 'Sel 23', menu: ''),
            MealDay(day: 'Rab 24', menu: ''),
            MealDay(day: 'Kam 25', menu: ''),
            MealDay(day: 'Jum 26', menu: ''),
          ],
        );
    final usedPortions = portionsOverride ?? _repo.portions;
    final mealId = 'm_${DateTime.now().microsecondsSinceEpoch}';
    final updatedDays = current.days.map((d) {
      if (d.day != dayLabel) return d;
      final newMeals = [...d.meals, PlannedMeal(id: mealId, recipeName: recipeName, portions: usedPortions)];
      return d.copyWith(meals: newMeals, menu: newMeals.map((m) => m.recipeName).join(' + '));
    }).toList();
    final built = updatedDays.where((d) => d.meals.isNotEmpty).length;
    _repo.plan = current.copyWith(days: updatedDays, daysBuilt: built);
    _repo.activeDay = dayLabel;
    _repo.toast = 'Menu ditambahkan ke $dayLabel';
    notifyListeners();
  }

  void updateMealPortions(String dayLabel, String mealId, int value) {
    final current = _repo.plan;
    if (current == null) return;
    final updatedDays = current.days.map((d) {
      if (d.day != dayLabel) return d;
      return d.copyWith(
        meals: d.meals.map((m) => m.id == mealId ? m.copyWith(portions: value.clamp(1, 10)) : m).toList(),
      );
    }).toList();
    _repo.plan = current.copyWith(days: updatedDays);
    notifyListeners();
  }

  List<DaySimulation> simulatePlan() {
    final plan = _repo.plan;
    if (plan == null) return const [];
    final remaining = <String, double>{for (final p in _repo.pantry) normalizeName(p.name).toLowerCase(): p.amount};
    final units = <String, String>{for (final p in _repo.pantry) normalizeName(p.name).toLowerCase(): p.unit};
    final results = <DaySimulation>[];
    for (var i = 0; i < plan.days.length; i++) {
      final day = plan.days[i];
      final shortages = <String>[];
      final shortageRows = <({String name, String needed, String remaining, String shortage})>[];
      for (final meal in day.meals) {
        final recipe = allSearchableRecipes.where((r) => r.name == meal.recipeName).firstOrNull;
        if (recipe == null) continue;
        final scale = meal.portions / (recipe.servings <= 0 ? 2 : recipe.servings);
        for (final ing in recipe.ingredients) {
          final key = normalizeName(ing.name).toLowerCase();
          if (!remaining.containsKey(key)) continue;
          final need = _parseLeadingNumber(ing.amount) * scale;
          final avail = remaining[key] ?? 0;
          final unit = units[key] ?? '';
          if (avail < need) {
            final lack = need - avail;
            shortages.add('${ing.name} ${_fmtNum(lack)} $unit');
            shortageRows.add((
              name: ing.name,
              needed: '${_fmtNum(need)} $unit',
              remaining: '${_fmtNum(avail)} $unit',
              shortage: '${_fmtNum(lack)} $unit',
            ));
            remaining[key] = 0;
          } else {
            remaining[key] = avail - need;
          }
        }
      }
      results.add(
        DaySimulation(
          label: 'Hari ${i + 1}',
          shortLabel: 'H${i + 1}',
          meals: day.meals.map((m) => m.recipeName).toList(),
          needsRestock: shortages.isNotEmpty,
          shortages: shortages,
          remainingAfter: Map.from(remaining),
          shortageRows: shortageRows,
        ),
      );
    }
    return results;
  }

  String remainingPreviewForRecipe(Recipe recipe, int usedPortions) {
    final scale = usedPortions / (recipe.servings <= 0 ? 2 : recipe.servings);
    final parts = <String>[];
    for (final ing in recipe.ingredients.take(2)) {
      final norm = normalizeName(ing.name);
      final item = _repo.pantry.where((p) => normalizeName(p.name).toLowerCase() == norm.toLowerCase()).firstOrNull;
      if (item == null) continue;
      final need = _parseLeadingNumber(ing.amount) * scale;
      final left = (item.amount - need).clamp(0.0, double.infinity);
      parts.add('${item.name} ${_fmtNum(left)} ${item.unit}');
    }
    return parts.isEmpty ? 'Stok disesuaikan setelah dimasak' : 'Stok setelah masak: ${parts.join(' · ')}';
  }

  void savePlan({String? newName}) {
    final current = _repo.plan;
    if (current != null) {
      _repo.plan = current.copyWith(
        name: (newName != null && newName.trim().isNotEmpty) ? newName.trim() : current.name,
        daysBuilt: current.days.where((d) => d.meals.isNotEmpty).length,
      );
      _repo.toast = 'Draf tersimpan';
    }
    notifyListeners();
  }

  void deletePlan() {
    _repo.plan = null;
    _repo.toast = 'Rencana dihapus';
    notifyListeners();
  }

  void setHorizon(String value) {
    _repo.horizon = int.tryParse(value.replaceAll(RegExp(r'\D'), '')) ?? 5;
    notifyListeners();
  }

  void setActiveDay(String day) {
    _repo.activeDay = day;
    notifyListeners();
  }

  void setPortions(int value) {
    _repo.portions = value.clamp(1, 10);
    notifyListeners();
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
      _repo.profile = UserProfile(name: displayName, email: user.email);
      if (emailChanged) {
        _draft['email'] = user.email;
        _draft['otpPurpose'] = 'email-verification';
        try {
          await _authRepository.requestEmailVerificationOtp(user.email);
          _repo.toast = 'Profil tersimpan. Kode verifikasi dikirim ke email baru.';
        } on AuthFailure catch (failure) {
          _errors['auth'] = failure.message;
          _repo.toast = 'Profil tersimpan. Kirim ulang kode verifikasi dari layar berikutnya.';
        }
      } else {
        _repo.toast = 'Profil berhasil disimpan.';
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

  void setReminder({bool? active, String? time}) {
    if (active != null) _repo.reminder.active = active;
    if (time != null && time.isNotEmpty) _repo.reminder.time = time;
    notifyListeners();
  }

  void setRecipeField(String key, String value) => setDraft(key, value);

  void saveRecipe(String name) {
    final index = _repo.recipes.indexWhere((r) => r.name == name);
    if (index == -1) return;
    if (!validate(['recipeName', 'recipeSteps'])) return;
    final old = _repo.recipes[index];
    final newName = draft('recipeName').trim();
    _repo.recipes[index] = Recipe(
      name: newName,
      available: old.available,
      total: old.total,
      missing: old.missing,
      servings: old.servings,
      photo: old.photo,
      ingredients: old.ingredients,
      steps: draft('recipeSteps')
          .split('\n')
          .map((s) => s.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
          .where((s) => s.isNotEmpty)
          .toList(),
    );
    _repo.selectedRecipeName = newName;
    notifyListeners();
  }

  double? _parseAmount(String raw) {
    final normalized = raw.trim().replaceAll(',', '.').replaceAll('½', '0.5');
    return double.tryParse(normalized);
  }

  double _parseLeadingNumber(String raw) {
    final cleaned = raw.trim().replaceAll('½', '0.5').replaceAll(',', '.');
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(cleaned);
    return match == null ? 0 : (double.tryParse(match.group(1)!) ?? 0);
  }

  ({double amount, String unit}) _splitAmountAndUnit(String raw, {required String fallbackUnit}) {
    final cleaned = raw.trim().replaceAll('½', '0.5').replaceAll(',', '.');
    final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$').firstMatch(cleaned);
    if (match == null) return (amount: 1, unit: fallbackUnit);
    final amt = double.tryParse(match.group(1)!) ?? 1;
    final u = (match.group(2) ?? '').trim();
    return (amount: amt, unit: u.isEmpty ? fallbackUnit : u);
  }

  String _fmtNum(double v) {
    if (v == 0.5) return '½';
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }
}
