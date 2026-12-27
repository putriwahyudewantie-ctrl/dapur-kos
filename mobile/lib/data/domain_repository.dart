import 'api_client.dart';
import 'models.dart';

abstract class DomainRepository {
  Future<List<Ingredient>> ingredients({String? q});
  Future<List<PantryItem>> pantry();
  Future<PantryItem> addPantry(PantryCreate body);
  Future<PantryItem> updatePantry(String itemId, PantryUpdate body);
  Future<void> deletePantry(String itemId);

  Future<RecipeSummary> featuredRecipe();
  Future<List<Recipe>> recipes();
  Future<List<Recipe>> recommendations();
  Future<List<RecipeSummary>> favoriteRecipes();
  Future<Recipe> recipe(String recipeId);
  Future<RecipeSummary> setFavorite(String recipeId, {required bool favorite});

  Future<List<PlanDay>> previewPlan(MealPlanPreviewRequest body);
  Future<List<MealPlan>> plans();
  Future<MealPlan> savePlan(MealPlanSaveRequest body, {String? planId});
  Future<void> deletePlan(String planId);

  Future<List<CookedLog>> cookedLogs();
  Future<CookedLog> markCooked(CookedLogCreate body);
  Future<CookedLog> undoCook(String logId);

  Future<Profile> profile();
}

class HttpDomainRepository implements DomainRepository {
  final ApiClient _api;

  HttpDomainRepository(this._api);

  @override
  Future<List<Ingredient>> ingredients({String? q}) async {
    final rows = await _api.getList('/ingredients', queryParameters: q == null || q.isEmpty ? null : {'q': q});
    return rows.map((row) => Ingredient.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<PantryItem>> pantry() async {
    const pageSize = 200;
    var offset = 0;
    final result = <PantryItem>[];
    while (true) {
      final rows = await _api.getList('/pantry', queryParameters: {'offset': offset, 'limit': pageSize});
      result.addAll(rows.map((row) => PantryItem.fromJson(row as Map<String, dynamic>)));
      if (rows.length < pageSize) break;
      offset += pageSize;
    }
    return result;
  }

  @override
  Future<PantryItem> addPantry(PantryCreate body) async =>
      PantryItem.fromJson(await _api.post('/pantry', data: body.toJson()));

  @override
  Future<PantryItem> updatePantry(String itemId, PantryUpdate body) async =>
      PantryItem.fromJson(await _api.patch('/pantry/$itemId', data: body.toJson()));

  @override
  Future<void> deletePantry(String itemId) => _api.delete('/pantry/$itemId');

  @override
  Future<RecipeSummary> featuredRecipe() async =>
      RecipeSummary.fromJson(await _api.getMap('/recipes/featured'));

  @override
  Future<List<Recipe>> recipes() async {
    const pageSize = 100;
    var offset = 0;
    final result = <Recipe>[];
    while (true) {
      final rows = await _api.getList('/recipes', queryParameters: {'offset': offset, 'limit': pageSize});
      result.addAll(rows.map((row) => Recipe.fromJson(row as Map<String, dynamic>)));
      if (rows.length < pageSize) break;
      offset += pageSize;
    }
    return result;
  }

  @override
  Future<List<Recipe>> recommendations() async {
    final rows = await _api.getList('/recipes/recommendations', queryParameters: {'limit': 100});
    return rows.map((row) => Recipe.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<RecipeSummary>> favoriteRecipes() async {
    final rows = await _api.getList('/recipes/favorites');
    return rows.map((row) => RecipeSummary.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<Recipe> recipe(String recipeId) async =>
      Recipe.fromJson(await _api.getMap('/recipes/$recipeId'));

  @override
  Future<RecipeSummary> setFavorite(String recipeId, {required bool favorite}) async =>
      RecipeSummary.fromJson(await _api.request(() async {
        final response = favorite
            ? await _api.dio.put('/recipes/$recipeId/favorite')
            : await _api.dio.delete('/recipes/$recipeId/favorite');
        return response.data as Map<String, dynamic>;
      }));

  @override
  Future<List<PlanDay>> previewPlan(MealPlanPreviewRequest body) async {
    final rows = await _api.postList('/meal-plans/preview', data: body.toJson());
    return rows.map((row) => PlanDay.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<MealPlan>> plans() async {
    final rows = await _api.getList('/meal-plans');
    return rows.map((row) => MealPlan.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<MealPlan> savePlan(MealPlanSaveRequest body, {String? planId}) async {
    final data = planId == null
        ? await _api.post('/meal-plans', data: body.toJson())
        : await _api.put('/meal-plans/$planId', data: body.toJson());
    return MealPlan.fromJson(data);
  }

  @override
  Future<void> deletePlan(String planId) => _api.delete('/meal-plans/$planId');

  @override
  Future<List<CookedLog>> cookedLogs() async {
    final rows = await _api.getList('/cooked-logs');
    return rows.map((row) => CookedLog.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<CookedLog> markCooked(CookedLogCreate body) async =>
      CookedLog.fromJson(await _api.post('/cooked-logs', data: body.toJson()));

  @override
  Future<CookedLog> undoCook(String logId) async =>
      CookedLog.fromJson(await _api.post('/cooked-logs/$logId/undo'));

  @override
  Future<Profile> profile() async => Profile.fromJson(await _api.getMap('/users/me'));
}
