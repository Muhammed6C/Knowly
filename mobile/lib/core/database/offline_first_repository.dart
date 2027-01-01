import 'package:sqflite/sqflite.dart';

import '../sync/sync_queue_dao.dart';
import '../sync/sync_service.dart';
import 'database_helper.dart';

abstract class SyncableEntity {
  String get id;
  int get version;
  String get syncStatus;
  String get createdAt;
  String get updatedAt;
  String? get deletedAt;

  Map<String, dynamic> toDbMap();
  Map<String, dynamic> toSyncPayload();
}

/// Generic offline-first repository.
///
/// Every CRUD operation is persisted first in local SQLite and recorded in
/// `sync_queue` inside the same database transaction.
class OfflineFirstRepository<T extends SyncableEntity> {
  OfflineFirstRepository({
    required this.tableName,
    required this.entityType,
    required this.fromDbMap,
    DatabaseHelper? databaseHelper,
    SyncQueueDao? queueDao,
    SyncService? syncService,
  })  : _dbHelper = databaseHelper ?? DatabaseHelper.instance,
        _queueDao = queueDao ??
            SyncQueueDao(
              databaseHelper: databaseHelper ?? DatabaseHelper.instance,
            ),
        _syncService = syncService;

  final String tableName;
  final String entityType;
  final T Function(Map<String, dynamic> map) fromDbMap;
  final DatabaseHelper _dbHelper;
  final SyncQueueDao _queueDao;
  final SyncService? _syncService;

  Future<List<T>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      tableName,
      where: 'deleted_at IS NULL',
      orderBy: 'updated_at DESC',
    );
    return rows.map(fromDbMap).toList();
  }

  Future<T?> getById(String id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      tableName,
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return fromDbMap(rows.first);
  }

  Future<T> create(T entity, {bool triggerSync = false}) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert(
        tableName,
        entity.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _queueDao.enqueue(
        txn,
        entityType: entityType,
        entityId: entity.id,
        operation: 'create',
        payload: entity.toSyncPayload(),
      );
    });

    if (triggerSync && _syncService != null) {
      await _syncService.synchronize();
    }

    return (await getById(entity.id)) ?? entity;
  }

  Future<T> update(T entity, {bool triggerSync = false}) async {
    final db = await _dbHelper.database;
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final map = Map<String, dynamic>.from(entity.toDbMap())
      ..['sync_status'] = 'pending'
      ..['updated_at'] = nowIso;

    await db.transaction((txn) async {
      await txn.update(
        tableName,
        map,
        where: 'id = ?',
        whereArgs: [entity.id],
      );
      await _queueDao.enqueue(
        txn,
        entityType: entityType,
        entityId: entity.id,
        operation: 'update',
        payload: entity.toSyncPayload(),
        baseVersion: entity.version,
      );
    });

    if (triggerSync && _syncService != null) {
      await _syncService.synchronize();
    }

    return (await getById(entity.id)) ?? entity;
  }

  Future<void> delete(String id, {bool triggerSync = false}) async {
    final db = await _dbHelper.database;
    final existing = await getById(id);
    if (existing == null) return;

    final nowIso = DateTime.now().toUtc().toIso8601String();

    await db.transaction((txn) async {
      await txn.update(
        tableName,
        {
          'deleted_at': nowIso,
          'updated_at': nowIso,
          'sync_status': 'pending',
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      await _queueDao.enqueue(
        txn,
        entityType: entityType,
        entityId: id,
        operation: 'delete',
        payload: const <String, dynamic>{},
        baseVersion: existing.version,
      );
    });

    if (triggerSync && _syncService != null) {
      await _syncService.synchronize();
    }
  }
}
