import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dapur_kos_mobile/data/api_client.dart';
import 'package:dapur_kos_mobile/data/models.dart';

void main() {
  test('PantryItem.fromJson memetakan nilai asli dan normalisasi', () {
    final item = PantryItem.fromJson({
      'id': 'p-1',
      'ingredient_id': 'ing-1',
      'name': 'Kangkung',
      'quantity': '1',
      'unit': 'iket',
      'quantity_base': '100',
      'base_unit': 'gram',
      'personal': false,
      'status': 'Aman',
    });
    expect(item.id, 'p-1');
    expect(item.ingredientId, 'ing-1');
    expect(item.quantity, 1);
    expect(item.unit, 'iket');
    expect(item.quantityBase, 100);
    expect(item.baseUnit, 'gram');
    expect(item.personal, isFalse);
    expect(item.isOutOfStock, isFalse);
  });

  test('Recipe.fromJson memetakan skor, kekurangan, bahan, langkah, dan gambar', () {
    final recipe = Recipe.fromJson({
      'id': 'r-1',
      'title': 'Telur Dadar Sayur',
      'servings': 2,
      'source_reference': null,
      'favorite_count': 9,
      'is_favorite': true,
      'score': 0.8,
      'available_ingredients': 4,
      'total_ingredients': 5,
      'missing_ingredients': ['Cabe'],
      'ingredients': [
        {
          'ingredient_id': 'ing-cabe',
          'name': 'Cabe',
          'quantity': '2',
          'unit': 'buah',
          'available_quantity': '0',
          'available_unit': 'buah',
          'available': false,
        },
      ],
      'steps': [
        {'position': 1, 'instruction': 'Kocok telur.'},
      ],
      'images': [
        {'url': 'https://example.com/a.png', 'alt_text': 'Depan', 'position': 2, 'is_primary': false},
        {'url': 'https://example.com/b.png', 'alt_text': null, 'position': 1, 'is_primary': true},
      ],
    });
    expect(recipe.title, 'Telur Dadar Sayur');
    expect(recipe.score, 0.8);
    expect(recipe.missingIngredients, ['Cabe']);
    expect(recipe.ingredients.single.available, isFalse);
    expect(recipe.steps.single.instruction, 'Kocok telur.');
    expect(recipe.primaryImageUrl, 'https://example.com/b.png');
    expect(recipe.images.length, 2);
  });

  test('Ingredient.fromJson memetakan available_units dan fallback', () {
    final withUnits = Ingredient.fromJson({
      'id': 'ing-kangkung',
      'name': 'Kangkung',
      'base_unit': 'gram',
      'personal': false,
      'available_units': ['gram', 'iket', 'kilogram'],
    });
    expect(withUnits.unitOptions, ['gram', 'iket', 'kilogram']);

    final fallback = Ingredient.fromJson({
      'id': 'ing-susu',
      'name': 'Susu',
      'base_unit': 'mililiter',
      'personal': false,
    });
    expect(fallback.unitOptions, ['mililiter', 'liter']);
  });

  test('MealPlan.fromJson memetakan entries, status, dan simulasi shortage', () {
    final plan = MealPlan.fromJson({
      'id': 'plan-1',
      'name': 'Rencana 5 hari',
      'start_date': '2026-12-22',
      'horizon_days': 5,
      'status': 'draft',
      'entries': [
        {
          'id': 'entry-1',
          'entry_date': '2026-12-22',
          'recipe_id': 'r-1',
          'servings': 2,
        },
      ],
      'simulation': [
        {
          'entry_date': '2026-12-22',
          'recipe_ids': ['r-1'],
          'needs_restock': true,
          'shortages': [
            {
              'ingredient_id': 'ing-1',
              'name': 'Telur',
              'needed': '2',
              'available': '1',
              'shortage': '1',
              'unit': 'butir',
            },
          ],
        },
      ],
    });
    expect(plan.horizonDays, 5);
    expect(plan.isDraft, isTrue);
    expect(plan.isActive, isFalse);
    expect(plan.entries.single.servings, 2);
    expect(plan.simulation.single.needsRestock, isTrue);
    expect(plan.simulation.single.shortages.single.shortage, 1);
  });

  test('CookedLog.fromJson memetakan item dan status undone', () {
    final active = CookedLog.fromJson({
      'id': 'log-1',
      'recipe_id': 'r-1',
      'meal_plan_entry_id': 'entry-1',
      'servings': 2,
      'cooked_at': '2026-12-27T10:00:00Z',
      'undone_at': null,
      'items': [
        {
          'ingredient_id': 'ing-1',
          'name': 'Telur',
          'amount': '2',
          'unit': 'butir',
          'amount_base': '2',
          'base_unit': 'butir',
        },
      ],
    });
    expect(active.undone, isFalse);
    expect(active.items.single.amountBase, 2);

    final undone = CookedLog.fromJson({
      'id': 'log-1',
      'recipe_id': 'r-1',
      'meal_plan_entry_id': 'entry-1',
      'servings': 2,
      'cooked_at': '2026-12-27T10:00:00Z',
      'undone_at': '2026-12-27T11:00:00Z',
      'items': [],
    });
    expect(undone.undone, isTrue);
  });

  test('ApiClient.failure membaca envelope error dan status', () {
    final api = ApiClient();
    final failure = api.failure(
      DioException(
        requestOptions: RequestOptions(path: '/pantry'),
        response: Response(
          requestOptions: RequestOptions(path: '/pantry'),
          statusCode: 409,
          data: {
            'error': {
              'code': 'insufficient_stock',
              'message': 'Stok tidak mencukupi',
              'details': {'ingredient_id': 'ing-1'},
            },
          },
        ),
      ),
    );
    expect(failure.message, 'Stok tidak mencukupi');
    expect(failure.code, 'insufficient_stock');
    expect(failure.statusCode, 409);
    expect(failure.details?['ingredient_id'], 'ing-1');
  });

  test('Request payload mengikuti kontrak snake_case', () {
    final body = MealPlanSaveRequest(
      startDate: DateTime(2026, 12, 22),
      horizonDays: 3,
      entries: [
        MealPlanEntry(
          id: '',
          entryDate: DateTime(2026, 12, 22),
          recipeId: 'r-1',
          servings: 2,
        ),
      ],
      name: 'Rencana awal',
      status: 'draft',
    ).toJson();
    expect(body['start_date'], '2026-12-22');
    expect(body['horizon_days'], 3);
    expect(body['name'], 'Rencana awal');
    expect(body['status'], 'draft');
    expect(body['entries'].first['recipe_id'], 'r-1');
  });
}
