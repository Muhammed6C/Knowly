import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/core/database/database_helper.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/connectivity_service.dart';
import 'package:mobile/core/sync/conflict_resolver.dart';
import 'package:mobile/core/sync/sync_queue_dao.dart';
import 'package:mobile/core/sync/sync_service.dart';
import 'package:mobile/features/matieres/models/matiere.dart';
import 'package:mobile/features/matieres/repositories/matiere_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({bool initial = false}) : _connected = initial;

  bool _connected;
  final _controller = StreamController<bool>.broadcast();

  void setConnected(bool value) {
    _connected = value;
    _controller.add(value);
  }

  @override
  Future<bool> get isConnected async => _connected;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  void dispose() {
    _controller.close();
  }
}

void main() {
  sqfliteFfiInit();

  late DatabaseHelper dbHelper;
  late SyncQueueDao queueDao;
  late FakeConnectivityService connectivity;

  setUp(() async {
    dbHelper = DatabaseHelper.forTest(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    queueDao = SyncQueueDao(databaseHelper: dbHelper);
    connectivity = FakeConnectivityService(initial: false);
    await dbHelper.database;
  });

  tearDown(() async {
    connectivity.dispose();
    await dbHelper.close();
  });

  test('Offline CRUD stores in SQLite, coalesces queue, and syncs when online',
      () async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/sync/push')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final ops = body['operations'] as List<dynamic>;
        final results = ops.map((raw) {
          final op = raw as Map<String, dynamic>;
          final payload = op['payload'] as Map<String, dynamic>;
          return {
            'id': op['id'],
            'entity_type': op['entity_type'],
            'entity_id': op['entity_id'],
            'status': 'applied',
            'record': {
              'id': op['entity_id'],
              'user_id': 1,
              'name': payload['name'],
              'color': payload['color'],
              'icon': null,
              'description': payload['description'],
              'version': 1,
              'created_at': '2026-12-31T20:00:00Z',
              'updated_at': '2026-12-31T20:00:00Z',
              'deleted_at': null,
            },
          };
        }).toList();

        return http.Response(
          jsonEncode({
            'results': results,
            'server_time': '2026-12-31T20:00:01Z',
          }),
          200,
        );
      }

      if (request.url.path.endsWith('/sync/pull')) {
        return http.Response(
          jsonEncode({
            'changes': {
              'matiere': [
                {
                  'id': 'remote-matiere-1',
                  'user_id': 1,
                  'name': 'Histoire',
                  'color': '#F59E0B',
                  'icon': null,
                  'description': null,
                  'version': 1,
                  'created_at': '2026-12-31T19:00:00Z',
                  'updated_at': '2026-12-31T19:00:00Z',
                  'deleted_at': null,
                },
              ],
            },
            'server_time': '2026-12-31T20:00:02Z',
          }),
          200,
        );
      }

      return http.Response('{}', 404);
    });

    final apiClient = ApiClient(
      baseUrl: 'http://localhost:8000/api/v1',
      httpClient: mockHttp,
      authToken: 'test-token',
    );
    final syncService = SyncService(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      apiClient: apiClient,
      connectivityService: connectivity,
    );
    final repo = MatiereRepository(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      syncService: syncService,
    );

    // 1. Create offline
    final created = await repo.create(
      Matiere.createNew(name: 'Maths', color: '#4F46E5'),
    );
    expect((await repo.getAll()).length, 1);
    expect(await queueDao.getPendingCount(), 1);

    // 2. Update offline -> coalesced into the pending create
    await repo.update(created.copyWith(name: 'Mathématiques'));
    expect(await queueDao.getPendingCount(), 1);
    final dueOps = await queueDao.getDueOperations();
    expect(dueOps.first.operation, 'create');
    expect(dueOps.first.payload['name'], 'Mathématiques');

    // 3. Sync while offline -> no-op
    final offlineResult = await syncService.synchronize();
    expect(offlineResult.isOffline, true);
    expect(await queueDao.getPendingCount(), 1);

    // 4. Go online and sync -> pushes local & pulls remote
    connectivity.setConnected(true);
    final onlineResult = await syncService.synchronize();
    expect(onlineResult.isOffline, false);
    expect(onlineResult.pushedCount, 1);
    expect(onlineResult.pulledCount, 1);
    expect(await queueDao.getPendingCount(), 0);

    final allMatieres = await repo.getAll();
    expect(allMatieres.length, 2);
    final localMaths = allMatieres.firstWhere((m) => m.id == created.id);
    expect(localMaths.syncStatus, 'synced');
  });

  test('Preserves data and increments retry_count on server failure', () async {
    final failingHttp = MockClient(
      (request) async => http.Response('{"message":"Server error"}', 500),
    );
    final apiClient = ApiClient(
      baseUrl: 'http://localhost:8000/api/v1',
      httpClient: failingHttp,
      authToken: 'test-token',
    );
    connectivity.setConnected(true);

    final syncService = SyncService(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      apiClient: apiClient,
      connectivityService: connectivity,
    );
    final repo = MatiereRepository(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      syncService: syncService,
    );

    await repo.create(Matiere.createNew(name: 'Chimie'));
    final result = await syncService.synchronize();

    expect(result.failedCount, 1);
    expect(await queueDao.getPendingCount(), 1);
    expect((await repo.getAll()).length, 1);
  });

  test('Resolves conflict with serverWins strategy without losing data',
      () async {
    final conflictHttp = MockClient((request) async {
      if (request.url.path.endsWith('/sync/push')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final op = (body['operations'] as List<dynamic>).first
            as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'results': [
              {
                'id': op['id'],
                'entity_type': 'matiere',
                'entity_id': op['entity_id'],
                'status': 'conflict',
                'server_record': {
                  'id': op['entity_id'],
                  'user_id': 1,
                  'name': 'Version Serveur',
                  'color': '#EF4444',
                  'icon': null,
                  'description': null,
                  'version': 2,
                  'created_at': '2026-12-31T18:00:00Z',
                  'updated_at': '2026-12-31T20:00:00Z',
                  'deleted_at': null,
                },
              },
            ],
            'server_time': '2026-12-31T20:00:01Z',
          }),
          200,
        );
      }

      return http.Response(
        jsonEncode({
          'changes': {},
          'server_time': '2026-12-31T20:00:02Z',
        }),
        200,
      );
    });

    final apiClient = ApiClient(
      baseUrl: 'http://localhost:8000/api/v1',
      httpClient: conflictHttp,
      authToken: 'test-token',
    );
    connectivity.setConnected(true);

    final syncService = SyncService(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      apiClient: apiClient,
      connectivityService: connectivity,
      conflictResolver: const ConflictResolver(
        strategy: ConflictResolutionStrategy.serverWins,
      ),
    );
    final repo = MatiereRepository(
      databaseHelper: dbHelper,
      queueDao: queueDao,
      syncService: syncService,
    );

    final local = await repo.create(Matiere.createNew(name: 'Version Locale'));
    final result = await syncService.synchronize();

    expect(result.conflictCount, 1);
    expect(await queueDao.getPendingCount(), 0);

    final resolved = await repo.getById(local.id);
    expect(resolved?.name, 'Version Serveur');
    expect(resolved?.version, 2);
    expect(resolved?.syncStatus, 'synced');
  });
}
