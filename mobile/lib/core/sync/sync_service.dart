import 'dart:async';

import 'package:sqflite/sqflite.dart';

import '../constants/api_constants.dart';
import '../constants/db_constants.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';
import '../network/connectivity_service.dart';
import 'conflict_resolver.dart';
import 'sync_operation.dart';
import 'sync_queue_dao.dart';

class SyncResult {
  const SyncResult({
    required this.isOffline,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.conflictCount = 0,
    this.failedCount = 0,
    this.error,
  });

  const SyncResult.offline() : this(isOffline: true);

  final bool isOffline;
  final int pushedCount;
  final int pulledCount;
  final int conflictCount;
  final int failedCount;
  final String? error;

  bool get hasErrors => failedCount > 0 || error != null;
}

class SyncService {
  SyncService({
    DatabaseHelper? databaseHelper,
    SyncQueueDao? queueDao,
    required ApiClient apiClient,
    required ConnectivityService connectivityService,
    ConflictResolver? conflictResolver,
  }) : _dbHelper = databaseHelper ?? DatabaseHelper.instance,
       _queueDao =
           queueDao ??
           SyncQueueDao(
             databaseHelper: databaseHelper ?? DatabaseHelper.instance,
           ),
       _apiClient = apiClient,
       _connectivity = connectivityService,
       _conflictResolver = conflictResolver ?? const ConflictResolver();

  static const Map<String, String> entityTableMap = {
    'matiere': DbConstants.tableMatieres,
    'dossier': DbConstants.tableDossiers,
    'notion': DbConstants.tableNotions,
    'flashcard': DbConstants.tableFlashcards,
    'focus_session': DbConstants.tableFocusSessions,
    'notion_media': DbConstants.tableNotionMedias,
    'ai_verification': DbConstants.tableAiVerifications,
    'review_log': DbConstants.tableReviewLogs,
  };

  final DatabaseHelper _dbHelper;
  final SyncQueueDao _queueDao;
  final ApiClient _apiClient;
  final ConnectivityService _connectivity;
  final ConflictResolver _conflictResolver;

  StreamSubscription<bool>? _connectivitySub;
  bool _isSyncing = false;

  void startAutoSync() {
    _connectivitySub?.cancel();
    _connectivitySub = _connectivity.onConnectivityChanged.listen((connected) {
      if (connected) {
        synchronize();
      }
    });
  }

  void dispose() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
  }

  Future<SyncResult> synchronize() async {
    if (_isSyncing) {
      return const SyncResult(isOffline: false);
    }

    if (!await _connectivity.isConnected) {
      return const SyncResult.offline();
    }

    _isSyncing = true;
    var pushedCount = 0;
    var pulledCount = 0;
    var conflictCount = 0;
    var failedCount = 0;

    try {
      final pushStats = await _pushPendingOperations();
      pushedCount = pushStats.pushed;
      conflictCount = pushStats.conflicts;
      failedCount = pushStats.failed;

      pulledCount = await _pullRemoteChanges();

      return SyncResult(
        isOffline: false,
        pushedCount: pushedCount,
        pulledCount: pulledCount,
        conflictCount: conflictCount,
        failedCount: failedCount,
      );
    } catch (e) {
      return SyncResult(
        isOffline: false,
        pushedCount: pushedCount,
        pulledCount: pulledCount,
        conflictCount: conflictCount,
        failedCount: failedCount,
        error: e.toString(),
      );
    } finally {
      _isSyncing = false;
    }
  }

  Future<({int pushed, int conflicts, int failed})>
  _pushPendingOperations() async {
    final dueOps = await _queueDao.getDueOperations();
    if (dueOps.isEmpty) {
      return (pushed: 0, conflicts: 0, failed: 0);
    }

    final opById = {for (final op in dueOps) op.id: op};
    var pushed = 0;
    var conflicts = 0;
    var failed = 0;

    try {
      final response = await _apiClient.post(
        ApiConstants.syncPush,
        body: {'operations': dueOps.map((op) => op.toApiJson()).toList()},
      );

      final results = (response['results'] as List<dynamic>? ?? []);
      for (final raw in results) {
        final result = raw as Map<String, dynamic>;
        final opId = result['id'] as String?;
        final status = result['status'] as String?;
        if (opId == null || !opById.containsKey(opId)) continue;
        final op = opById[opId]!;

        if (status == 'applied') {
          final record = result['record'] as Map<String, dynamic>?;
          if (record != null) {
            await _upsertLocalRecord(op.entityType, record);
          }
          await _queueDao.markApplied(opId);
          pushed++;
        } else if (status == 'conflict') {
          conflicts++;
          await _handleConflict(op, result);
        } else {
          failed++;
          final message = (result['message'] as String?) ?? 'Sync error';
          await _queueDao.markFailed(opId, message);
        }
      }
    } catch (e) {
      for (final op in dueOps) {
        failed++;
        await _queueDao.markFailed(op.id, e.toString());
      }
    }

    return (pushed: pushed, conflicts: conflicts, failed: failed);
  }

  Future<void> _handleConflict(
    SyncOperation op,
    Map<String, dynamic> result,
  ) async {
    final serverRecord = result['server_record'] as Map<String, dynamic>?;
    if (serverRecord == null) {
      await _queueDao.markConflict(op.id, 'Conflict without server_record');
      return;
    }

    final db = await _dbHelper.database;
    final table = entityTableMap[op.entityType];
    Map<String, dynamic>? localRecord;
    if (table != null) {
      final rows = await db.query(
        table,
        where: 'id = ?',
        whereArgs: [op.entityId],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        localRecord = rows.first;
      }
    }

    final outcome = _conflictResolver.resolve(
      localRecord: localRecord,
      serverRecord: serverRecord,
    );

    if (outcome == ConflictOutcome.keepServer) {
      await _upsertLocalRecord(op.entityType, serverRecord);
      await _queueDao.markApplied(op.id);
    } else {
      final serverVersion = (serverRecord['version'] as int?) ?? 1;
      await _queueDao.requeueWithVersion(op.id, serverVersion);
    }
  }

  Future<int> _pullRemoteChanges() async {
    final since = await _queueDao.getLastPulledAt();
    final response = await _apiClient.get(
      ApiConstants.syncPull,
      queryParameters: since != null ? {'since': since} : null,
    );

    final changes = response['changes'] as Map<String, dynamic>? ?? {};
    var pulledCount = 0;

    final db = await _dbHelper.database;
    for (final entry in changes.entries) {
      final entityType = entry.key;
      if (!entityTableMap.containsKey(entityType)) continue;

      final records = entry.value as List<dynamic>? ?? [];
      for (final raw in records) {
        final record = raw as Map<String, dynamic>;
        final entityId = record['id'] as String?;
        if (entityId == null) continue;

        // Never overwrite unsynced local changes waiting in the queue
        if (await _queueDao.hasPendingOperation(db, entityType, entityId)) {
          continue;
        }

        await _upsertLocalRecord(entityType, record);
        pulledCount++;
      }
    }

    final serverTime = response['server_time'] as String?;
    if (serverTime != null) {
      await _queueDao.setLastPulledAt(serverTime);
    }

    return pulledCount;
  }

  Future<void> _upsertLocalRecord(
    String entityType,
    Map<String, dynamic> serverRecord,
  ) async {
    final table = entityTableMap[entityType];
    if (table == null) return;

    final db = await _dbHelper.database;
    final sanitized = Map<String, dynamic>.from(serverRecord)
      ..['sync_status'] = 'synced';

    if (entityType == 'ai_verification') {
      sanitized['points_valides'] = _encodeStringList(
        sanitized['points_valides'],
      );
      sanitized['points_manquants'] = _encodeStringList(
        sanitized['points_manquants'],
      );
      if (sanitized['tableau_analyse'] is bool) {
        sanitized['tableau_analyse'] = sanitized['tableau_analyse'] == true
            ? 1
            : 0;
      }
    }

    // Remove any extra keys not in SQLite table if needed; keep standard columns
    await db.insert(
      table,
      sanitized,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  String _encodeStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).join('\u001f');
    }
    return value?.toString() ?? '';
  }
}
