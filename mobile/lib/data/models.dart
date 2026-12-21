// Model — data contoh mengikuti design/flow.md §6–§7 dan FigCraft.

class PantryItem {
  final String name;
  final double amount;
  final String unit;
  final String status;
  final String purchasedAt;
  final String exactExpiry;
  final bool personal;

  const PantryItem({
    required this.name,
    required this.amount,
    required this.unit,
    required this.status,
    this.purchasedAt = '21 Des 2026',
    this.exactExpiry = '',
    this.personal = false,
  });

  String get amountLabel {
    if (amount == amount.roundToDouble()) return '${amount.round()} $unit';
    return '$amount $unit';
  }

  bool get isOutOfStock => amount <= 0 || status == 'Habis';

  PantryItem copyWith({double? amount, String? status, String? purchasedAt, String? exactExpiry}) => PantryItem(
        name: name,
        amount: amount ?? this.amount,
        unit: unit,
        status: status ?? this.status,
        purchasedAt: purchasedAt ?? this.purchasedAt,
        exactExpiry: exactExpiry ?? this.exactExpiry,
        personal: personal,
      );
}

class RecipeIngredient {
  final String name;
  final String amount;
  const RecipeIngredient(this.name, this.amount);
}

class Recipe {
  final String name;
  final int available;
  final int total;
  final String missing;
  final int servings;
  final String photo;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;

  const Recipe({
    required this.name,
    required this.available,
    required this.total,
    required this.missing,
    this.servings = 2,
    this.photo = 'assets/images/telur_dadar.png',
    this.ingredients = const [],
    this.steps = const [],
  });

  String get scoreLabel => missing.isEmpty ? '$available dari $total' : '$available dari $total · kurang $missing';
}

class MealDay {
  final String day;
  final String menu;
  final int portions;
  final bool needsRestock;

  const MealDay({required this.day, required this.menu, this.portions = 2, this.needsRestock = false});

  MealDay copyWith({String? menu, int? portions, bool? needsRestock}) => MealDay(
        day: day,
        menu: menu ?? this.menu,
        portions: portions ?? this.portions,
        needsRestock: needsRestock ?? this.needsRestock,
      );
}

class MealPlan {
  final String name;
  final String dateRange;
  final int daysBuilt;
  final int totalDays;
  final List<MealDay> days;

  const MealPlan({
    required this.name,
    required this.dateRange,
    required this.daysBuilt,
    required this.totalDays,
    required this.days,
  });

  bool get needsRestock => days.any((d) => d.needsRestock);

  MealPlan copyWith({int? daysBuilt, List<MealDay>? days, String? name}) => MealPlan(
        name: name ?? this.name,
        dateRange: dateRange,
        daysBuilt: daysBuilt ?? this.daysBuilt,
        totalDays: totalDays,
        days: days ?? this.days,
      );
}

class CookedLog {
  final String id;
  final String recipeName;
  final String date;
  final String detail;
  bool undone;

  CookedLog({
    required this.id,
    required this.recipeName,
    required this.date,
    required this.detail,
    this.undone = false,
  });
}

class UserProfile {
  final String name;
  final String email;

  const UserProfile({required this.name, required this.email});

  UserProfile copyWith({String? name, String? email}) =>
      UserProfile(name: name ?? this.name, email: email ?? this.email);
}

class ReminderSettings {
  bool active;
  String time;

  ReminderSettings({required this.active, required this.time});
}
