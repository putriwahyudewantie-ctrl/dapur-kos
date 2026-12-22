import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repository.dart';

/// ViewModel tunggal. View tidak pernah mengubah repository langsung.
class AppViewModel extends ChangeNotifier {
  final AppRepository _repo = AppRepository();

  /// Draft form aktif — dipakai semua field yang bisa diedit.
  /// Nilai awal mengikuti data contoh FigCraft (field sudah terisi).
  final Map<String, String> _draft = {
    'name': 'Nadia',
    'chip': 'Semua',
  };
  final Map<String, String> _errors = {};

  List<PantryItem> get pantry => List.unmodifiable(_repo.pantry);
  List<Recipe> get recipes => List.unmodifiable(_repo.recipes);
  List<CookedLog> get cookedLogs => List.unmodifiable(_repo.cookedLogs);
  MealPlan? get plan => _repo.plan;
  UserProfile get profile => _repo.profile;
  ReminderSettings get reminder => _repo.reminder;
  bool get loggedIn => _repo.loggedIn;
  String get toast => _repo.toast;
  int get horizon => _repo.horizon;
  String get activeDay => _repo.activeDay;
  int get portions => _repo.portions;
  String get outOfStockLabel => '${outOfStock.length} bahan sudah habis';

  /// Nama pendek/alias dikenali sebagai nama baku di katalog.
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
    'nasi': 'Nasi',
    'terigu': 'Terigu',
    'tepung terigu': 'Terigu',
    'pisang': 'Pisang',
    'madu': 'Madu',
    'susu': 'Susu',
  };

  String normalizeName(String raw) {
    final key = raw.trim().toLowerCase();
    return _aliases[key] ?? raw.trim();
  }

  Set<String> get favoriteRecipes => Set.unmodifiable(_repo.favoriteRecipes);

  bool isFavorite(String name) => _repo.favoriteRecipes.contains(name);

  int favoriteCount(String name) => _repo.globalFavoriteCounts[name] ?? 0;

  /// Resep unggulan = jumlah favorit global terbanyak (tie-break: urutan katalog).
  Recipe get featuredRecipe => _repo.recipes.reduce(
        (best, r) => favoriteCount(r.name) > favoriteCount(best.name) ? r : best,
      );

  bool isKnownEmail(String email) => _repo.knownEmails.contains(email.trim().toLowerCase());

  void toggleFavorite(String name) {
    if (!_repo.favoriteRecipes.remove(name)) {
      _repo.favoriteRecipes.add(name);
      _repo.globalFavoriteCounts[name] = favoriteCount(name) + 1;
    } else {
      _repo.globalFavoriteCounts[name] = favoriteCount(name) > 0 ? favoriteCount(name) - 1 : 0;
    }
    notifyListeners();
  }

  List<PantryItem> get outOfStock => pantry.where((p) => p.isOutOfStock).toList();

  String draft(String key) => _draft[key] ?? '';
  String error(String key) => _errors[key] ?? '';
  String? errorOrNull(String key) => _errors[key];

  void setDraft(String key, String value) {
    _draft[key] = value;
    _errors.remove(key);
    notifyListeners();
  }

  void seedDraft(Map<String, String> values) {
    for (final entry in values.entries) {
      _draft.putIfAbsent(entry.key, () => entry.value);
    }
    notifyListeners();
  }

  void clearDraft() {
    _draft.clear();
    _errors.clear();
    notifyListeners();
  }

  /// Peringatan untuk kolom yang belum diisi.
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

  void login() {
    if (!validate(['email', 'password'])) return;
    _repo.loggedIn = true;
    _repo.toast = '';
    notifyListeners();
  }

  void register() {
    if (!validate(['email', 'password', 'confirm'])) return;
    if (draft('password') != draft('confirm')) {
      _errors['confirm'] = 'Kata sandi tidak sama.';
      notifyListeners();
      return;
    }
    _repo.knownEmails.add(draft('email').trim().toLowerCase());
    _repo.loggedIn = true;
    notifyListeners();
  }

  void requestPasswordReset() {
    if (!validate(['email'])) return;
    _repo.toast = 'Tautan reset dikirim ke emailmu.';
    notifyListeners();
  }

  void logout() {
    _repo.loggedIn = false;
    notifyListeners();
  }

  void addPantryItem() {
    if (!validate(['name', 'amount', 'unit'])) return;
    _repo.pantry.add(
      PantryItem(
        name: normalizeName(draft('name')),
        amount: double.tryParse(draft('amount')) ?? 1,
        unit: draft('unit'),
        status: 'Aman',
        purchasedAt: draft('purchaseDate').isEmpty ? '21 Des 2026' : draft('purchaseDate'),
        personal: draft('personal') == 'true',
      ),
    );
    _repo.toast = 'Stok tersimpan';
    notifyListeners();
  }

  void updatePantryItem(String name) {
    final index = _repo.pantry.indexWhere((p) => p.name == name);
    if (index == -1) return;
    if (!validate(['name', 'amount', 'unit'])) return;
    final old = _repo.pantry[index];
    _repo.pantry[index] = PantryItem(
      name: normalizeName(draft('name')),
      amount: double.tryParse(draft('amount')) ?? old.amount,
      unit: draft('unit'),
      status: old.status,
      purchasedAt: draft('purchaseDate').isEmpty ? old.purchasedAt : draft('purchaseDate'),
      exactExpiry: draft('exactExpiry'),
      personal: old.personal,
    );
    _repo.toast = 'Perubahan disimpan';
    notifyListeners();
  }

  void deletePantryItem(String name) {
    _repo.pantry.removeWhere((p) => p.name == name);
    _repo.toast = 'Bahan dihapus';
    notifyListeners();
  }

  /// Pemotongan stok hanya lewat pencatatan masak, sekali per catatan.
  void markCooked() {
    final index = _repo.pantry.indexWhere((p) => p.name == 'Telur');
    if (index != -1) {
      final item = _repo.pantry[index];
      _repo.pantry[index] = item.copyWith(amount: (item.amount - 2).clamp(0, double.infinity));
    }
    final kangkung = _repo.pantry.indexWhere((p) => p.name == 'Kangkung');
    if (kangkung != -1) {
      final item = _repo.pantry[kangkung];
      _repo.pantry[kangkung] = item.copyWith(amount: (item.amount - 0.5).clamp(0, double.infinity));
    }
    _repo.cookedLogs.insert(
      0,
      CookedLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        recipeName: 'Telur Dadar Sayur',
        date: '22 Des 2026',
        detail: 'Telur 2 butir, Kangkung ½ iket',
      ),
    );
    _repo.toast = 'Stok sudah dipotong';
    notifyListeners();
  }

  /// Pengembalian stok sekali; undo ulang ditolak.
  void undoCook(String id) {
    for (final log in _repo.cookedLogs) {
      if (log.id == id && !log.undone) {
        log.undone = true;
        final index = _repo.pantry.indexWhere((p) => p.name == 'Telur');
        if (index != -1) {
          final item = _repo.pantry[index];
          _repo.pantry[index] = item.copyWith(amount: item.amount + 2);
        }
        _repo.toast = 'Catatan dibatalkan';
        notifyListeners();
        return;
      }
    }
  }

  void savePlan() {
    final current = _repo.plan;
    if (current != null) {
      _repo.plan = current.copyWith(daysBuilt: current.totalDays);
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
    _repo.portions = value;
    notifyListeners();
  }

  void updateProfile() {
    if (!validate(['name', 'email'])) return;
    _repo.profile = UserProfile(name: draft('name'), email: draft('email'));
    _repo.toast = 'Profil diperbarui';
    notifyListeners();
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
    _repo.recipes[index] = Recipe(
      name: draft('recipeName'),
      available: old.available,
      total: old.total,
      missing: old.missing,
      servings: old.servings,
      ingredients: old.ingredients,
      steps: draft('recipeSteps').split('\n'),
    );
    notifyListeners();
  }
}
