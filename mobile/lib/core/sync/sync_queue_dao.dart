import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../constants/db_constants.dart';
import '../database/database_helper.dart';
import 'sync_operation.dart';

class SyncQueueDao {
  SyncQueueDao({
    DatabaseHelper? databaseHelper,
    Uuid? uuid,
  })  : _dbHelper = databaseHelper ?? DatabaseHelper.instance,
        _uuid = uuid ?? const Uuid();

  final DatabaseHelper _dbHelper;
  final Uuid _uuid;

  /// Enqueues an operation inside an existing SQLite transaction, coalescing
  /// with any existing pending operation on the same entity.
  Future<void> enqueue(
    DatabaseExecutor db, {
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, dynamic> payload,
    int? baseVersion,
  }) async {
    final existingRows = await db.query(
      DbConstants.tableSyncQueue,
      where: 'entity_type = ? AND entity_id = ? AND status = ?',
      whereArgs: [entityType, entityId, 'pending'],
      orderBy: 'created_at DESC',
      limit: 1,
    );

    if (existingRows.isNotEmpty) {
      final existing = SyncOperation.fromDbMap(existingRows.first);

      if (existing.operation == 'create' && operation == 'update') {
        final merged = {...existing.payload, ...payload};
        await db.update(
          DbConstants.tableSyncQueue,
          {'payload': jsonEncode(merged)},
          where: 'id = ?',
          whereArgs: [existing.id],
        );
        return;
      }

      if (existing.operation == 'create' && operation == 'delete') {
        await db.delete(
          DbConstants.tableSyncQueue,
          where: 'id = ?',
          whereArgs: [existing.id],
        );
        return;
      }

      if (existing.operation == 'update' && operation == 'update') {
        final merged = {...existing.payload, ...payload};
        await db.update(
          DbConstants.tableSyncQueue,
          {'payload': jsonEncode(merged)},
          where: 'id = ?',
          whereArgs: [existing.id],
        );
        return;
      }

      if (existing.operation == 'update' && operation == 'delete') {
        await db.update(
          DbConstants.tableSyncQueue,
          {
            'operation': 'delete',
            'payload': jsonEncode(<String, dynamic>{}),
          },
          where: 'id = ?',
          whereArgs: [existing.id],
        );
        return;
      }
    }

    final op = SyncOperation(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      payload: payload,
      baseVersion: baseVersion,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );

    await db.insert(DbConstants.tableSyncQueue, op.toDbMap());
  }

  Future<List<SyncOperation>> getDueOperations({DateTime? now}) async {
    final db = await _dbHelper.database;
    final currentIso = (now ?? DateTime.now().toUtc()).toIso8601String();

    final rows = await db.query(
      DbConstants.tableSyncQueue,
      where:
          "(status = 'pending' OR status = 'failed') AND retry_count < max_retries AND (next_retry_at IS NULL OR next_retry_at <= ?)",
      whereArgs: [currentIso],
      orderBy: 'created_at ASC',
    );

    return rows.map(SyncOperation.fromDbMap).toList();
  }

  Future<bool> hasPendingOperation(
    DatabaseExecutor db,
    String entityType,
    String entityId,
  ) async {
    final rows = await db.query(
      DbConstants.tableSyncQueue,
      columns: ['id'],
      where: 'entity_type = ? AND entity_id = ? AND status IN (?, ?)',
      whereArgs: [entityType, entityId, 'pending', 'failed'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> markApplied(String operationId) async {
    final db = await _dbHelper.database;
    await db.delete(
      DbConstants.tableSyncQueue,
      where: 'id = ?',
      whereArgs: [operationId],
    );
  }

  Future<void> markFailed(String operationId, String error) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableSyncQueue,
      where: 'id = ?',
      whereArgs: [operationId],
      limit: 1,
    );
    if (rows.isEmpty) return;

    final current = SyncOperation.fromDbMap(rows.first);
    final nextRetryCount = current.retryCount + 1;
    final backoffSeconds = min(pow(2, nextRetryCount).toInt() * 5, 3600);
    final nextRetryAt = DateTime.now()
        .toUtc()
        .add(Duration(seconds: backoffSeconds))
        .toIso8601String();

    await db.update(
      DbConstants.tableSyncQueue,
      {
        'status': 'failed',
        'retry_count': nextRetryCount,
        'next_retry_at': nextRetryAt,
        'last_error': error,
      },
      where: 'id = ?',
      whereArgs: [operationId],
    );
  }

  Future<void> requeueWithVersion(String operationId, int newBaseVersion) async {
    final db = await _dbHelper.database;
    await db.update(
      DbConstants.tableSyncQueue,
      {
        'status': 'pending',
        'base_version': newBaseVersion,
        'next_retry_at': null,
      },
      where: 'id = ?',
      whereArgs: [operationId],
    );
  }

  Future<void> markConflict(String operationId, String error) async {
    final db = await _dbHelper.database;
    await db.update(
      DbConstants.tableSyncQueue,
      {
        'status': 'conflict',
        'last_error': error,
      },
      where: 'id = ?',
      whereArgs: [operationId],
    );
  }

  Future<int> getPendingCount() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      "SELECT COUNT(*) as cnt FROM ${DbConstants.tableSyncQueue} WHERE status IN ('pending', 'failed')",
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<String?> getLastPulledAt() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableSyncMetadata,
      where: 'key = ?',
      whereArgs: ['last_pulled_at'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setLastPulledAt(String isoTime) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbConstants.tableSyncMetadata,
      {'key': 'last_pulled_at', 'value': isoTime},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
