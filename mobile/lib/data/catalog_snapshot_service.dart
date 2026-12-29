import '../data/api_client.dart';
import '../data/models.dart';
import 'local/snapshot_store.dart';

class CatalogSnapshotService {
  final ApiClient _api;
  final SnapshotStore _snapshotStore;

  CatalogSnapshotService(this._api, this._snapshotStore);

  Future<bool> refresh() async {
    try {
      final ingredients = (await _api.getList('/ingredients'))
          .where((row) => row is Map && row['personal'] != true)
          .toList();
      for (final row in ingredients) {
        Ingredient.fromJson(row as Map<String, dynamic>);
      }
      final recipes = await _fetchRecipes();
      for (final row in recipes) {
        Recipe.fromJson(row as Map<String, dynamic>);
      }
      await _snapshotStore.writeCatalogBatch({
        SnapshotKind.ingredients: ingredients,
        SnapshotKind.recipes: recipes,
      });
      await _snapshotStore.setLastSyncedAt(DateTime.now().toUtc());
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<dynamic>> _fetchRecipes() async {
    const pageSize = 100;
    var offset = 0;
    final result = <dynamic>[];
    while (true) {
      final rows = await _api.getList(
        '/recipes',
        queryParameters: {'offset': offset, 'limit': pageSize},
      );
      result.addAll(rows);
      if (rows.length < pageSize) break;
      offset += pageSize;
    }
    return result;
  }
}
