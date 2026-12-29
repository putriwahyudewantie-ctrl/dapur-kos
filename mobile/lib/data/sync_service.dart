import 'dart:async';

import 'package:dio/dio.dart';

import 'api_client.dart';
import 'local/outbox_store.dart';
import 'local/snapshot_store.dart';

class SyncService {
  final ApiClient _api;
  final OutboxStore _outbox;
  final SnapshotStore _snapshots;
  bool _flushing = false;
  bool _rerun = false;
  Future<void>? _inFlight;

  SyncService(this._api, this._outbox, this._snapshots);

  Future<void> flush(
    String userId, {
    void Function()? onUnauthorized,
  }) async {
    if (_flushing) {
      _rerun = true;
      return _inFlight ?? Future.value();
    }
    _flushing = true;
    _rerun = false;
    final task = _flushLocked(userId, onUnauthorized: onUnauthorized);
    _inFlight = task;
    try {
      await task;
    } finally {
      _flushing = false;
      _inFlight = null;
      if (_rerun) {
        _rerun = false;
        unawaited(flush(userId, onUnauthorized: onUnauthorized));
      }
    }
  }

  Future<void> _flushLocked(
    String userId, {
    void Function()? onUnauthorized,
  }) async {
    final entries = await _outbox.pending(userId);
    if (entries.isEmpty) return;
    var applied = false;
    for (final entry in entries) {
      try {
        final response = await _send(entry);
        applied = true;
        await _outbox.markDone(entry.seq!);
        final serverId = response is Map ? response['id'] : null;
        if (serverId is String && serverId.isNotEmpty) {
          await _outbox.replaceTempIds(userId, entry.clientRequestId, serverId);
        }
      } on DioException catch (error) {
        if (error.response?.statusCode == 401) {
          onUnauthorized?.call();
          return;
        }
        await _outbox.markFailed(entry.seq!, _api.failure(error).message);
        break;
      } catch (error) {
        await _outbox.markFailed(entry.seq!, _api.failure(error).message);
        break;
      }
    }
    if (applied) {
      await _pullUserSnapshot(userId);
    }
  }

  Future<dynamic> _send(OutboxEntry entry) async {
    final response = await _api.dio.request<dynamic>(
      entry.path,
      data: entry.payload,
      options: Options(
        method: entry.method,
        headers: {'X-Client-Request-Id': entry.clientRequestId},
      ),
    );
    return response.data;
  }

  Future<void> _pullUserSnapshot(String userId) async {
    try {
      final results = await Future.wait<dynamic>([
        _fetchPantry(),
        _api.getList('/meal-plans'),
        _api.getList('/cooked-logs'),
        _api.getList('/recipes/favorites'),
        _api.getMap('/recipes/featured'),
      ]);
      await _snapshots.writeUserBatch(userId, {
        SnapshotKind.pantry: results[0],
        SnapshotKind.plans: results[1],
        SnapshotKind.cookedLogs: results[2],
        SnapshotKind.favorites: results[3],
        SnapshotKind.featured: results[4],
      });
      await _snapshots.setLastSyncedAt(DateTime.now().toUtc());
    } catch (_) {}
  }

  Future<List<dynamic>> _fetchPantry() async {
    const pageSize = 200;
    var offset = 0;
    final result = <dynamic>[];
    while (true) {
      final rows = await _api.getList(
        '/pantry',
        queryParameters: {'offset': offset, 'limit': pageSize},
      );
      result.addAll(rows);
      if (rows.length < pageSize) break;
      offset += pageSize;
    }
    return result;
  }
}
