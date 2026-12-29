import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';

import 'local_database.dart';
import 'snapshot_store.dart';

String _uuidV4() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class OutboxEntry {
  final int? seq;
  final String clientRequestId;
  final String userId;
  final String method;
  final String path;
  final Map<String, dynamic>? payload;
  final DateTime createdAt;
  final int attempts;
  final String status;
  final String? lastError;

  const OutboxEntry({
    this.seq,
    required this.clientRequestId,
    required this.userId,
    required this.method,
    required this.path,
    this.payload,
    required this.createdAt,
    this.attempts = 0,
    this.status = 'pending',
    this.lastError,
  });

  factory OutboxEntry.create({
    required String userId,
    required String method,
    required String path,
    Map<String, dynamic>? payload,
    String? clientRequestId,
  }) =>
      OutboxEntry(
        clientRequestId: clientRequestId ?? _uuidV4(),
        userId: userId,
        method: method,
        path: path,
        payload: payload,
        createdAt: DateTime.now().toUtc(),
      );

  factory OutboxEntry.fromRow(Map<String, Object?> row) => OutboxEntry(
        seq: row['seq'] as int?,
        clientRequestId: row['client_request_id'] as String,
        userId: row['user_id'] as String,
        method: row['method'] as String,
        path: row['path'] as String,
        payload: row['payload_json'] == null
            ? null
            : jsonDecode(row['payload_json'] as String) as Map<String, dynamic>,
        createdAt: DateTime.parse(row['created_at'] as String).toLocal(),
        attempts: row['attempts'] as int? ?? 0,
        status: row['status'] as String? ?? 'pending',
        lastError: row['last_error'] as String?,
      );

  Map<String, Object?> toRow() => {
        'client_request_id': clientRequestId,
        'user_id': userId,
        'method': method,
        'path': path,
        'payload_json': payload == null ? null : jsonEncode(payload),
        'created_at': createdAt.toUtc().toIso8601String(),
        'attempts': attempts,
        'status': status,
        'last_error': lastError,
      };
}

class OutboxStore {
  final LocalDatabase _db;
  final SnapshotStore _snapshotStore;

  OutboxStore(this._db, {SnapshotStore? snapshotStore})
      : _snapshotStore = snapshotStore ?? SnapshotStore(_db);

  Future<OutboxEntry> enqueue(
    OutboxEntry entry, {
    DatabaseExecutor? executor,
  }) async {
    final target = executor ?? await _db.open();
    final seq = await target.insert(
      LocalDatabase.tableOutbox,
      entry.toRow(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return OutboxEntry(
      seq: seq,
      clientRequestId: entry.clientRequestId,
      userId: entry.userId,
      method: entry.method,
      path: entry.path,
      payload: entry.payload,
      createdAt: entry.createdAt,
      attempts: entry.attempts,
      status: entry.status,
      lastError: entry.lastError,
    );
  }

  Future<OutboxEntry> commitWithSnapshot({
    required String userId,
    required Map<String, Object> snapshotWrites,
    required OutboxEntry operation,
  }) =>
      _db.transaction((txn) async {
        for (final write in snapshotWrites.entries) {
          await _snapshotStore.writeUser(
            userId,
            write.key,
            write.value,
            executor: txn,
          );
        }
        return enqueue(operation, executor: txn);
      });

  Future<List<OutboxEntry>> pending(String userId) async {
    final db = await _db.open();
    final rows = await db.query(
      LocalDatabase.tableOutbox,
      where: 'user_id = ? AND status = ?',
      whereArgs: [userId, 'pending'],
      orderBy: 'seq ASC',
    );
    return rows.map(OutboxEntry.fromRow).toList();
  }

  Future<int> countPending(String userId) async {
    final db = await _db.open();
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM outbox WHERE user_id = ? AND status = ?',
      [userId, 'pending'],
    );
    return result.isEmpty ? 0 : result.first['total'] as int? ?? 0;
  }

  Future<void> markDone(int seq) async {
    final db = await _db.open();
    await db.update(
      LocalDatabase.tableOutbox,
      {'status': 'done', 'last_error': null},
      where: 'seq = ?',
      whereArgs: [seq],
    );
  }

  Future<void> markFailed(int seq, String error, {bool bumpAttempts = true}) async {
    final db = await _db.open();
    final existing = await db.query(
      LocalDatabase.tableOutbox,
      where: 'seq = ?',
      whereArgs: [seq],
      limit: 1,
    );
    if (existing.isEmpty) return;
    final attempts = existing.first['attempts'] as int? ?? 0;
    await db.update(
      LocalDatabase.tableOutbox,
      {
        'status': 'pending',
        'last_error': error,
        if (bumpAttempts) 'attempts': attempts + 1,
      },
      where: 'seq = ?',
      whereArgs: [seq],
    );
  }

  Future<void> replaceTempIds(String userId, String tempId, String serverId) async {
    final db = await _db.open();
    await db.transaction((txn) async {
      await txn.rawUpdate(
        'UPDATE outbox SET path = replace(path, ?, ?), '
        'payload_json = replace(payload_json, ?, ?) '
        'WHERE user_id = ? AND status = ?',
        [tempId, serverId, tempId, serverId, userId, 'pending'],
      );
      await txn.rawUpdate(
        'UPDATE user_snapshot SET payload_json = replace(payload_json, ?, ?) '
        'WHERE user_id = ?',
        [tempId, serverId, userId],
      );
    });
  }

  Future<void> clearUser(String userId) async {
    final db = await _db.open();
    await db.delete(
      LocalDatabase.tableOutbox,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
