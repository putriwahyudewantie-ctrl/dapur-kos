import 'responses.dart';

String _dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

class PantryCreate {
  final String name;
  final double quantity;
  final String unit;
  final bool personal;

  const PantryCreate({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.personal,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'personal': personal,
      };
}

class PantryUpdate {
  final double? quantity;
  final String? unit;

  const PantryUpdate({this.quantity, this.unit});

  Map<String, dynamic> toJson() => {
        if (quantity != null) 'quantity': quantity,
        if (unit != null) 'unit': unit,
      };
}

class MealPlanPreviewRequest {
  final DateTime startDate;
  final int horizonDays;
  final List<MealPlanEntry> entries;

  const MealPlanPreviewRequest({
    required this.startDate,
    required this.horizonDays,
    required this.entries,
  });

  Map<String, dynamic> toJson() => {
        'start_date': _dateOnly(startDate),
        'horizon_days': horizonDays,
        'entries': entries.map((entry) => entry.toJson()).toList(),
      };
}

class MealPlanSaveRequest extends MealPlanPreviewRequest {
  final String? name;
  final String status;

  const MealPlanSaveRequest({
    required super.startDate,
    required super.horizonDays,
    required super.entries,
    this.name,
    this.status = 'active',
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
        'status': status,
      };
}

class CookedLogCreate {
  final String recipeId;
  final String? mealPlanEntryId;
  final int servings;

  const CookedLogCreate({
    required this.recipeId,
    required this.mealPlanEntryId,
    required this.servings,
  });

  Map<String, dynamic> toJson() => {
        'recipe_id': recipeId,
        if (mealPlanEntryId != null) 'meal_plan_entry_id': mealPlanEntryId,
        'servings': servings,
      };
}
