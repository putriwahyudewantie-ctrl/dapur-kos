double _number(dynamic value) =>
    value is num ? value.toDouble() : double.parse(value.toString());

int _integer(dynamic value) =>
    value is int ? value : (value is num ? value.toInt() : int.parse(value.toString()));

String _dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

class Ingredient {
  final String id;
  final String name;
  final String baseUnit;
  final bool personal;

  const Ingredient({
    required this.id,
    required this.name,
    required this.baseUnit,
    required this.personal,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as String,
        name: json['name'] as String,
        baseUnit: json['base_unit'] as String,
        personal: json['personal'] as bool? ?? false,
      );
}

class PantryItem {
  final String id;
  final String ingredientId;
  final String name;
  final double quantity;
  final String unit;
  final double quantityBase;
  final String baseUnit;
  final bool personal;
  final String status;

  const PantryItem({
    required this.id,
    required this.ingredientId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.quantityBase,
    required this.baseUnit,
    required this.personal,
    required this.status,
  });

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        ingredientId: json['ingredient_id'] as String,
        name: json['name'] as String,
        quantity: _number(json['quantity']),
        unit: json['unit'] as String,
        quantityBase: _number(json['quantity_base']),
        baseUnit: json['base_unit'] as String,
        personal: json['personal'] as bool? ?? false,
        status: json['status'] as String,
      );

  bool get isOutOfStock => quantityBase <= 0 || status == 'Habis';

  PantryItem copyWith({
    double? quantity,
    String? unit,
    double? quantityBase,
    String? baseUnit,
    String? status,
  }) =>
      PantryItem(
        id: id,
        ingredientId: ingredientId,
        name: name,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        quantityBase: quantityBase ?? this.quantityBase,
        baseUnit: baseUnit ?? this.baseUnit,
        personal: personal,
        status: status ?? this.status,
      );
}

class RecipeSummary {
  final String id;
  final String title;
  final int servings;
  final String? sourceReference;
  final int favoriteCount;
  final bool isFavorite;

  const RecipeSummary({
    required this.id,
    required this.title,
    required this.servings,
    required this.sourceReference,
    required this.favoriteCount,
    required this.isFavorite,
  });

  factory RecipeSummary.fromJson(Map<String, dynamic> json) => RecipeSummary(
        id: json['id'] as String,
        title: json['title'] as String,
        servings: _integer(json['servings']),
        sourceReference: json['source_reference'] as String?,
        favoriteCount: _integer(json['favorite_count']),
        isFavorite: json['is_favorite'] as bool? ?? false,
      );
}

class RecipeImage {
  final String url;
  final String? altText;
  final int position;
  final bool isPrimary;

  const RecipeImage({
    required this.url,
    required this.altText,
    required this.position,
    required this.isPrimary,
  });

  factory RecipeImage.fromJson(Map<String, dynamic> json) => RecipeImage(
        url: json['url'] as String,
        altText: json['alt_text'] as String?,
        position: _integer(json['position']),
        isPrimary: json['is_primary'] as bool? ?? false,
      );
}

class RecipeStep {
  final int position;
  final String instruction;

  const RecipeStep({required this.position, required this.instruction});

  factory RecipeStep.fromJson(Map<String, dynamic> json) => RecipeStep(
        position: _integer(json['position']),
        instruction: json['instruction'] as String,
      );
}

class RecipeIngredient {
  final String ingredientId;
  final String name;
  final double quantity;
  final String unit;
  final double availableQuantity;
  final String availableUnit;
  final bool available;

  const RecipeIngredient({
    required this.ingredientId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.availableQuantity,
    required this.availableUnit,
    required this.available,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) => RecipeIngredient(
        ingredientId: json['ingredient_id'] as String,
        name: json['name'] as String,
        quantity: _number(json['quantity']),
        unit: json['unit'] as String,
        availableQuantity: _number(json['available_quantity']),
        availableUnit: json['available_unit'] as String,
        available: json['available'] as bool? ?? false,
      );
}

class Recipe {
  final String id;
  final String title;
  final int servings;
  final String? sourceReference;
  final int favoriteCount;
  final bool isFavorite;
  final double score;
  final int availableIngredients;
  final int totalIngredients;
  final List<String> missingIngredients;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final List<RecipeImage> images;

  const Recipe({
    required this.id,
    required this.title,
    required this.servings,
    required this.sourceReference,
    required this.favoriteCount,
    required this.isFavorite,
    required this.score,
    required this.availableIngredients,
    required this.totalIngredients,
    required this.missingIngredients,
    required this.ingredients,
    required this.steps,
    required this.images,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json['id'] as String,
        title: json['title'] as String,
        servings: _integer(json['servings']),
        sourceReference: json['source_reference'] as String?,
        favoriteCount: _integer(json['favorite_count']),
        isFavorite: json['is_favorite'] as bool? ?? false,
        score: _number(json['score']),
        availableIngredients: _integer(json['available_ingredients']),
        totalIngredients: _integer(json['total_ingredients']),
        missingIngredients: (json['missing_ingredients'] as List<dynamic>)
            .map((item) => item as String)
            .toList(),
        ingredients: (json['ingredients'] as List<dynamic>)
            .map((item) => RecipeIngredient.fromJson(item as Map<String, dynamic>))
            .toList(),
        steps: (json['steps'] as List<dynamic>)
            .map((item) => RecipeStep.fromJson(item as Map<String, dynamic>))
            .toList(),
        images: (json['images'] as List<dynamic>)
            .map((item) => RecipeImage.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  String? get primaryImageUrl =>
      images.where((image) => image.isPrimary).firstOrNull?.url ?? images.firstOrNull?.url;

  Recipe copyWith({bool? isFavorite, int? favoriteCount}) => Recipe(
        id: id,
        title: title,
        servings: servings,
        sourceReference: sourceReference,
        favoriteCount: favoriteCount ?? this.favoriteCount,
        isFavorite: isFavorite ?? this.isFavorite,
        score: score,
        availableIngredients: availableIngredients,
        totalIngredients: totalIngredients,
        missingIngredients: missingIngredients,
        ingredients: ingredients,
        steps: steps,
        images: images,
      );
}

class MealPlanEntry {
  final String id;
  final DateTime entryDate;
  final String recipeId;
  final int servings;

  const MealPlanEntry({
    required this.id,
    required this.entryDate,
    required this.recipeId,
    required this.servings,
  });

  factory MealPlanEntry.fromJson(Map<String, dynamic> json) => MealPlanEntry(
        id: json['id'] as String,
        entryDate: DateTime.parse(json['entry_date'] as String),
        recipeId: json['recipe_id'] as String,
        servings: _integer(json['servings']),
      );

  Map<String, dynamic> toJson() => {
        'entry_date': _dateOnly(entryDate),
        'recipe_id': recipeId,
        'servings': servings,
      };
}

class Shortage {
  final String ingredientId;
  final String name;
  final double needed;
  final double available;
  final double shortage;
  final String unit;

  const Shortage({
    required this.ingredientId,
    required this.name,
    required this.needed,
    required this.available,
    required this.shortage,
    required this.unit,
  });

  factory Shortage.fromJson(Map<String, dynamic> json) => Shortage(
        ingredientId: json['ingredient_id'] as String,
        name: json['name'] as String,
        needed: _number(json['needed']),
        available: _number(json['available']),
        shortage: _number(json['shortage']),
        unit: json['unit'] as String,
      );
}

class PlanDay {
  final DateTime entryDate;
  final List<String> recipeIds;
  final bool needsRestock;
  final List<Shortage> shortages;

  const PlanDay({
    required this.entryDate,
    required this.recipeIds,
    required this.needsRestock,
    required this.shortages,
  });

  factory PlanDay.fromJson(Map<String, dynamic> json) => PlanDay(
        entryDate: DateTime.parse(json['entry_date'] as String),
        recipeIds: (json['recipe_ids'] as List<dynamic>).map((item) => item as String).toList(),
        needsRestock: json['needs_restock'] as bool? ?? false,
        shortages: (json['shortages'] as List<dynamic>)
            .map((item) => Shortage.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class MealPlan {
  final String id;
  final String? name;
  final DateTime startDate;
  final int horizonDays;
  final List<MealPlanEntry> entries;
  final List<PlanDay> simulation;

  const MealPlan({
    required this.id,
    required this.name,
    required this.startDate,
    required this.horizonDays,
    required this.entries,
    required this.simulation,
  });

  factory MealPlan.fromJson(Map<String, dynamic> json) => MealPlan(
        id: json['id'] as String,
        name: json['name'] as String?,
        startDate: DateTime.parse(json['start_date'] as String),
        horizonDays: _integer(json['horizon_days']),
        entries: (json['entries'] as List<dynamic>)
            .map((item) => MealPlanEntry.fromJson(item as Map<String, dynamic>))
            .toList(),
        simulation: (json['simulation'] as List<dynamic>)
            .map((item) => PlanDay.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class CookedLogItem {
  final String? ingredientId;
  final String name;
  final double amount;
  final String unit;
  final double amountBase;
  final String baseUnit;

  const CookedLogItem({
    required this.ingredientId,
    required this.name,
    required this.amount,
    required this.unit,
    required this.amountBase,
    required this.baseUnit,
  });

  factory CookedLogItem.fromJson(Map<String, dynamic> json) => CookedLogItem(
        ingredientId: json['ingredient_id'] as String?,
        name: json['name'] as String,
        amount: _number(json['amount']),
        unit: json['unit'] as String,
        amountBase: _number(json['amount_base']),
        baseUnit: json['base_unit'] as String,
      );
}

class CookedLog {
  final String id;
  final String? recipeId;
  final String? mealPlanEntryId;
  final int servings;
  final DateTime cookedAt;
  final DateTime? undoneAt;
  final List<CookedLogItem> items;

  const CookedLog({
    required this.id,
    required this.recipeId,
    required this.mealPlanEntryId,
    required this.servings,
    required this.cookedAt,
    required this.undoneAt,
    required this.items,
  });

  factory CookedLog.fromJson(Map<String, dynamic> json) => CookedLog(
        id: json['id'] as String,
        recipeId: json['recipe_id'] as String?,
        mealPlanEntryId: json['meal_plan_entry_id'] as String?,
        servings: _integer(json['servings']),
        cookedAt: DateTime.parse(json['cooked_at'] as String),
        undoneAt: json['undone_at'] == null ? null : DateTime.parse(json['undone_at'] as String),
        items: (json['items'] as List<dynamic>)
            .map((item) => CookedLogItem.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  bool get undone => undoneAt != null;
}

class Profile {
  final String id;
  final String? name;
  final String email;
  final bool emailVerified;

  const Profile({
    required this.id,
    required this.name,
    required this.email,
    required this.emailVerified,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json['id'] as String,
        name: json['name'] as String?,
        email: json['email'] as String,
        emailVerified: json['email_verified'] as bool? ?? false,
      );
}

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

  const MealPlanSaveRequest({
    required super.startDate,
    required super.horizonDays,
    required super.entries,
    this.name,
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        if (name != null && name!.trim().isNotEmpty) 'name': name!.trim(),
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
