import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/db_constants.dart';

class DatabaseHelper {
  DatabaseHelper._internal({
    DatabaseFactory? factory,
    String? customPath,
  })  : _factory = factory,
        _customPath = customPath;

  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Creates an isolated instance for unit/integration tests (e.g. sqflite_common_ffi).
  factory DatabaseHelper.forTest({
    required DatabaseFactory factory,
    String path = inMemoryDatabasePath,
  }) {
    return DatabaseHelper._internal(factory: factory, customPath: path);
  }

  final DatabaseFactory? _factory;
  final String? _customPath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final factory = _factory ?? databaseFactory;
    final dbPath = _customPath ??
        p.join(await factory.getDatabasesPath(), DbConstants.databaseName);

    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: DbConstants.databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableMatieres} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        name TEXT NOT NULL,
        color TEXT,
        icon TEXT,
        description TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableDossiers} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        matiere_id TEXT NOT NULL,
        parent_id TEXT,
        name TEXT NOT NULL,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (matiere_id) REFERENCES ${DbConstants.tableMatieres}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableNotions} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        matiere_id TEXT NOT NULL,
        dossier_id TEXT,
        title TEXT NOT NULL,
        content TEXT,
        feynman_explanation TEXT,
        mastery_level INTEGER NOT NULL DEFAULT 0,
        mastery INTEGER NOT NULL DEFAULT 0,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (matiere_id) REFERENCES ${DbConstants.tableMatieres}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableFlashcards} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        notion_id TEXT NOT NULL,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        indice TEXT,
        ease_factor REAL NOT NULL DEFAULT 2.5,
        interval_days INTEGER NOT NULL DEFAULT 0,
        repetitions INTEGER NOT NULL DEFAULT 0,
        next_review_at TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (notion_id) REFERENCES ${DbConstants.tableNotions}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableFocusSessions} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        notion_id TEXT,
        duration_minutes INTEGER NOT NULL,
        mode TEXT NOT NULL DEFAULT 'pomodoro',
        status TEXT NOT NULL DEFAULT 'completed',
        started_at TEXT NOT NULL,
        ended_at TEXT,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSyncQueue} (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        payload TEXT NOT NULL,
        base_version INTEGER,
        retry_count INTEGER NOT NULL DEFAULT 0,
        max_retries INTEGER NOT NULL DEFAULT 5,
        next_retry_at TEXT,
        last_error TEXT,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_sync_queue_status_retry
      ON ${DbConstants.tableSyncQueue}(status, next_retry_at)
    ''');

    await db.execute('''
      CREATE INDEX idx_sync_queue_entity
      ON ${DbConstants.tableSyncQueue}(entity_type, entity_id)
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableSyncMetadata} (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await _createFeynmanTables(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE ${DbConstants.tableNotions} ADD COLUMN mastery INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE ${DbConstants.tableFlashcards} ADD COLUMN indice TEXT',
      );
      await _createFeynmanTables(db);
    }
  }

  Future<void> _createFeynmanTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableNotionMedias} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        notion_id TEXT NOT NULL,
        type TEXT NOT NULL,
        chemin TEXT,
        local_path TEXT,
        duree_sec INTEGER,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (notion_id) REFERENCES ${DbConstants.tableNotions}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableAiVerifications} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        notion_id TEXT NOT NULL,
        audio_id TEXT,
        photo_id TEXT,
        score INTEGER NOT NULL,
        points_valides TEXT NOT NULL,
        points_manquants TEXT NOT NULL,
        tableau_analyse INTEGER NOT NULL DEFAULT 0,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (notion_id) REFERENCES ${DbConstants.tableNotions}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbConstants.tableReviewLogs} (
        id TEXT PRIMARY KEY,
        user_id INTEGER,
        notion_id TEXT NOT NULL,
        reviewed_at TEXT NOT NULL,
        version INTEGER NOT NULL DEFAULT 1,
        sync_status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        deleted_at TEXT,
        FOREIGN KEY (notion_id) REFERENCES ${DbConstants.tableNotions}(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_notion_medias_notion
      ON ${DbConstants.tableNotionMedias}(notion_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_ai_verifications_notion
      ON ${DbConstants.tableAiVerifications}(notion_id)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_review_logs_user_reviewed
      ON ${DbConstants.tableReviewLogs}(user_id, reviewed_at)
    ''');
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
