// Model — data contoh mengikuti design/flow.md §6–§7.

class PantryItem {
  final String name;
  final double amount;
  final String unit;
  final String status;

  const PantryItem({
    required this.name,
    required this.amount,
    required this.unit,
    required this.status,
  });

  String get amountLabel {
    if (amount == amount.roundToDouble()) {
      return '${amount.round()} $unit';
    }
    return '$amount $unit';
  }

  bool get isOutOfStock => status == 'Habis';

  PantryItem copyWith({double? amount, String? status}) => PantryItem(
        name: name,
        amount: amount ?? this.amount,
        unit: unit,
        status: status ?? this.status,
      );
}

class Recipe {
  final String name;
  final int available;
  final int total;
  final String missing;
  final List<({String name, String amount})> ingredients;

  const Recipe({
    required this.name,
    required this.available,
    required this.total,
    required this.missing,
    required this.ingredients,
  });

  String get scoreLabel => missing.isEmpty ? '$available dari $total' : '$available dari $total · kurang $missing';
}

class MealDay {
  final String day;
  final String menu;
  final bool needsRestock;

  const MealDay({required this.day, required this.menu, this.needsRestock = false});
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

  MealPlan copyWith({int? daysBuilt}) => MealPlan(
        name: name,
        dateRange: dateRange,
        daysBuilt: daysBuilt ?? this.daysBuilt,
        totalDays: totalDays,
        days: days,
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
