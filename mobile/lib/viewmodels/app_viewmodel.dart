import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../data/repository.dart';

/// ViewModel tunggal untuk seluruh alur. View hanya membaca state dan
/// memanggil aksi; tidak pernah mengubah repository langsung.
class AppViewModel extends ChangeNotifier {
  final AppRepository _repo = AppRepository();

  List<PantryItem> get pantry => List.unmodifiable(_repo.pantry);
  List<Recipe> get recipes => List.unmodifiable(_repo.recipes);
  List<CookedLog> get cookedLogs => List.unmodifiable(_repo.cookedLogs);
  MealPlan? get plan => _repo.plan;
  UserProfile get profile => _repo.profile;
  ReminderSettings get reminder => _repo.reminder;
  bool get loggedIn => _repo.loggedIn;

  List<PantryItem> get outOfStock => pantry.where((p) => p.isOutOfStock).toList();

  void login() {
    _repo.loggedIn = true;
    notifyListeners();
  }

  void logout() {
    _repo.loggedIn = false;
    notifyListeners();
  }

  void addPantryItem(String name, double amount, String unit) {
    _repo.pantry.add(PantryItem(name: name, amount: amount, unit: unit, status: 'Aman'));
    notifyListeners();
  }

  void deletePantryItem(String name) {
    _repo.pantry.removeWhere((p) => p.name == name);
    notifyListeners();
  }

  void markCooked() {
    final result = _repo.pantry.indexWhere((p) => p.name == 'Telur');
    if (result != -1) {
      final item = _repo.pantry[result];
      _repo.pantry[result] = item.copyWith(amount: item.amount - 2);
    }
    notifyListeners();
  }

  void undoCook(String id) {
    for (final log in _repo.cookedLogs) {
      if (log.id == id && !log.undone) {
        log.undone = true;
        notifyListeners();
        return;
      }
    }
  }

  void savePlan() {
    final current = _repo.plan;
    if (current != null) {
      _repo.plan = current.copyWith(daysBuilt: current.totalDays);
      notifyListeners();
    }
  }

  void deletePlan() {
    _repo.plan = null;
    notifyListeners();
  }

  void updateProfile({String? name, String? email}) {
    _repo.profile = _repo.profile.copyWith(name: name, email: email);
    notifyListeners();
  }

  void setReminder({bool? active, String? time}) {
    if (active != null) _repo.reminder.active = active;
    if (time != null) _repo.reminder.time = time;
    notifyListeners();
  }
}
