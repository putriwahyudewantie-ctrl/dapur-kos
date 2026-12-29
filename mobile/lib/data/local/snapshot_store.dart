import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'local_database.dart';

abstract class SnapshotKind {
  static const ingredients = 'ingredients';
  static const recipes = 'recipes';
  static const pantry = 'pantry';
  static const plans = 'plans';
  static const cookedLogs = 'cooked_logs';
  static const favorites = 'favorites';
  static const featured = 'featured';
}

class SnapshotStore {
  final LocalDatabase _db;

  SnapshotStore(this._db);

  Future<List<dynamic>?> catalogList(String kind) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableCatalog,
      where: 'kind = ?',
      whereArgs: [kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload_json'] as String);
    return decoded is List<dynamic> ? decoded : null;
  }

  Future<Map<String, dynamic>?> catalogMap(String kind) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableCatalog,
      where: 'kind = ?',
      whereArgs: [kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload_json'] as String);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Future<List<dynamic>?> userList(String userId, String kind) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableUserSnapshot,
      where: 'user_id = ? AND kind = ?',
      whereArgs: [userId, kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload_json'] as String);
    return decoded is List<dynamic> ? decoded : null;
  }

  Future<Map<String, dynamic>?> userMap(String userId, String kind) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableUserSnapshot,
      where: 'user_id = ? AND kind = ?',
      whereArgs: [userId, kind],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final decoded = jsonDecode(rows.first['payload_json'] as String);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Future<void> writeCatalog(
    String kind,
    Object payload, {
    DatabaseExecutor? executor,
  }) async {
    final target = executor ?? await _db.open();
    await target.insert(
      LocalDatabase.tableCatalog,
      {
        'kind': kind,
        'payload_json': jsonEncode(payload),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> writeCatalogBatch(Map<String, Object> payloads) async {
    await _db.transaction((txn) async {
      for (final entry in payloads.entries) {
        await writeCatalog(entry.key, entry.value, executor: txn);
      }
    });
  }

  Future<void> writeUser(
    String userId,
    String kind,
    Object payload, {
    DatabaseExecutor? executor,
  }) async {
    final target = executor ?? await _db.open();
    await target.insert(
      LocalDatabase.tableUserSnapshot,
      {
        'user_id': userId,
        'kind': kind,
        'payload_json': jsonEncode(payload),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> writeUserBatch(String userId, Map<String, Object> payloads) async {
    await _db.transaction((txn) async {
      for (final entry in payloads.entries) {
        await writeUser(userId, entry.key, entry.value, executor: txn);
      }
    });
  }

  Future<void> clearUser(String userId) async {
    final db = await _db.open();
    await db.delete(
      LocalDatabase.tableUserSnapshot,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<String?> meta(String key) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableMeta,
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setMeta(String key, String value) async {
    final db = await _db.open();
    await db.insert(
      LocalDatabase.tableMeta,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearMeta(String key) async {
    final db = await _db.open();
    await db.delete(
      LocalDatabase.tableMeta,
      where: 'key = ?',
      whereArgs: [key],
    );
  }

  Future<DateTime?> lastSyncedAt() async {
    final raw = await meta('last_synced_at');
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> setLastSyncedAt(DateTime value) =>
      setMeta('last_synced_at', value.toUtc().toIso8601String());
}
