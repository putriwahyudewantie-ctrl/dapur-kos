class StockDelta {
  final String name;
  final double amount;
  final String unit;
  final double before;
  final double after;

  const StockDelta({
    required this.name,
    required this.amount,
    required this.unit,
    required this.before,
    required this.after,
  });
}

class PantryItem {
  final String name;
  final double amount;
  final String unit;
  final String status;
  final String purchasedAt;
  final String exactExpiry;
  final int shelfLifeDays;
  final bool personal;

  const PantryItem({
    required this.name,
    required this.amount,
    required this.unit,
    required this.status,
    this.purchasedAt = '21 Des 2026',
    this.exactExpiry = '',
    this.shelfLifeDays = 7,
    this.personal = false,
  });

  String get amountLabel {
    if (amount == amount.roundToDouble()) return '${amount.round()} $unit';
    final formatted = amount == 0.5 ? '½' : amount.toStringAsFixed(1);
    return '$formatted $unit';
  }

  bool get isOutOfStock => amount <= 0 || status == 'Habis';

  bool get isExpiringSoon => !isOutOfStock && status.startsWith('Segera');

  PantryItem copyWith({
    String? name,
    double? amount,
    String? unit,
    String? status,
    String? purchasedAt,
    String? exactExpiry,
    int? shelfLifeDays,
    bool? personal,
  }) =>
      PantryItem(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        unit: unit ?? this.unit,
        status: status ?? this.status,
        purchasedAt: purchasedAt ?? this.purchasedAt,
        exactExpiry: exactExpiry ?? this.exactExpiry,
        shelfLifeDays: shelfLifeDays ?? this.shelfLifeDays,
        personal: personal ?? this.personal,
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
  String get shortScore => '$available/$total';
}

class PlannedMeal {
  final String id;
  final String recipeName;
  final int portions;
  final bool cooked;

  const PlannedMeal({
    required this.id,
    required this.recipeName,
    this.portions = 2,
    this.cooked = false,
  });

  PlannedMeal copyWith({String? recipeName, int? portions, bool? cooked}) => PlannedMeal(
        id: id,
        recipeName: recipeName ?? this.recipeName,
        portions: portions ?? this.portions,
        cooked: cooked ?? this.cooked,
      );
}

class MealDay {
  final String day;
  final String menu;
  final int portions;
  final bool needsRestock;
  final List<PlannedMeal> meals;

  const MealDay({
    required this.day,
    required this.menu,
    this.portions = 2,
    this.needsRestock = false,
    this.meals = const [],
  });

  MealDay copyWith({
    String? menu,
    int? portions,
    bool? needsRestock,
    List<PlannedMeal>? meals,
  }) =>
      MealDay(
        day: day,
        menu: menu ?? this.menu,
        portions: portions ?? this.portions,
        needsRestock: needsRestock ?? this.needsRestock,
        meals: meals ?? this.meals,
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

  MealPlan copyWith({int? daysBuilt, int? totalDays, List<MealDay>? days, String? name, String? dateRange}) => MealPlan(
        name: name ?? this.name,
        dateRange: dateRange ?? this.dateRange,
        daysBuilt: daysBuilt ?? this.daysBuilt,
        totalDays: totalDays ?? this.totalDays,
        days: days ?? this.days,
      );
}

class DaySimulation {
  final String label;
  final String shortLabel;
  final List<String> meals;
  final bool needsRestock;
  final List<String> shortages;
  final Map<String, double> remainingAfter;
  final List<({String name, String needed, String remaining, String shortage})> shortageRows;

  const DaySimulation({
    required this.label,
    required this.shortLabel,
    required this.meals,
    required this.needsRestock,
    required this.shortages,
    required this.remainingAfter,
    required this.shortageRows,
  });
}

class CookedLog {
  final String id;
  final String recipeName;
  final String date;
  final String detail;
  final String? mealPlanEntryId;
  final List<StockDelta> deltas;
  bool undone;

  CookedLog({
    required this.id,
    required this.recipeName,
    required this.date,
    required this.detail,
    this.mealPlanEntryId,
    this.deltas = const [],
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
