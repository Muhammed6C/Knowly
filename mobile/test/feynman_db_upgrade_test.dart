import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/db_constants.dart';
import 'package:mobile/core/database/database_helper.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test(
      'Fresh v2 database includes mastery, indice, notion_medias, ai_verifications, and review_logs',
      () async {
    final helper = DatabaseHelper.forTest(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    final db = await helper.database;

    final notionCols =
        (await db.rawQuery('PRAGMA table_info(notions)')).map((c) => c['name']);
    expect(notionCols, contains('mastery'));

    final flashcardCols =
        (await db.rawQuery('PRAGMA table_info(flashcards)'))
            .map((c) => c['name']);
    expect(flashcardCols, contains('indice'));

    final mediaCols =
        (await db.rawQuery('PRAGMA table_info(notion_medias)'))
            .map((c) => c['name']);
    expect(
      mediaCols,
      containsAll(['id', 'user_id', 'notion_id', 'type', 'chemin', 'local_path', 'duree_sec', 'sync_status']),
    );

    final aiCols =
        (await db.rawQuery('PRAGMA table_info(ai_verifications)'))
            .map((c) => c['name']);
    expect(
      aiCols,
      containsAll(['id', 'user_id', 'notion_id', 'audio_id', 'photo_id', 'score', 'points_valides', 'points_manquants', 'tableau_analyse', 'sync_status']),
    );

    final reviewCols =
        (await db.rawQuery('PRAGMA table_info(review_logs)'))
            .map((c) => c['name']);
    expect(
      reviewCols,
      containsAll(['id', 'user_id', 'notion_id', 'reviewed_at', 'sync_status']),
    );

    await helper.close();
  });

  test('Upgrading v1 database to v2 adds Feynman columns and tables', () async {
    final tmpDir = Directory.systemTemp.createTempSync('knowly_feynman_v2_');
    final dbPath = p.join(tmpDir.path, 'test_v1.db');

    try {
      final v1Db = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE matieres (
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
              CREATE TABLE notions (
                id TEXT PRIMARY KEY,
                user_id INTEGER,
                matiere_id TEXT NOT NULL,
                dossier_id TEXT,
                title TEXT NOT NULL,
                content TEXT,
                feynman_explanation TEXT,
                mastery_level INTEGER NOT NULL DEFAULT 0,
                version INTEGER NOT NULL DEFAULT 1,
                sync_status TEXT NOT NULL DEFAULT 'pending',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                deleted_at TEXT
              )
            ''');
            await db.execute('''
              CREATE TABLE flashcards (
                id TEXT PRIMARY KEY,
                user_id INTEGER,
                notion_id TEXT NOT NULL,
                question TEXT NOT NULL,
                answer TEXT NOT NULL,
                ease_factor REAL NOT NULL DEFAULT 2.5,
                interval_days INTEGER NOT NULL DEFAULT 0,
                repetitions INTEGER NOT NULL DEFAULT 0,
                next_review_at TEXT,
                version INTEGER NOT NULL DEFAULT 1,
                sync_status TEXT NOT NULL DEFAULT 'pending',
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL,
                deleted_at TEXT
              )
            ''');
          },
        ),
      );

      await v1Db.insert('matieres', {
        'id': 'm-1',
        'user_id': 1,
        'name': 'Algèbre',
        'created_at': '2027-01-01T00:00:00Z',
        'updated_at': '2027-01-01T00:00:00Z',
      });
      await v1Db.insert('notions', {
        'id': 'n-1',
        'user_id': 1,
        'matiere_id': 'm-1',
        'title': 'Valeurs propres',
        'created_at': '2027-01-01T00:00:00Z',
        'updated_at': '2027-01-01T00:00:00Z',
      });
      await v1Db.insert('flashcards', {
        'id': 'f-1',
        'user_id': 1,
        'notion_id': 'n-1',
        'question': 'Q?',
        'answer': 'R',
        'created_at': '2027-01-01T00:00:00Z',
        'updated_at': '2027-01-01T00:00:00Z',
      });
      await v1Db.close();

      expect(DbConstants.databaseVersion, 2);

      final upgradedHelper = DatabaseHelper.forTest(
        factory: databaseFactoryFfi,
        path: dbPath,
      );
      final upgradedDb = await upgradedHelper.database;

      final notions = await upgradedDb.query('notions', where: 'id = ?', whereArgs: ['n-1']);
      expect(notions.first['mastery'], 0);

      final flashcards = await upgradedDb.query('flashcards', where: 'id = ?', whereArgs: ['f-1']);
      expect(flashcards.first['indice'], isNull);

      final tables = await upgradedDb.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN ('notion_medias', 'ai_verifications', 'review_logs')",
      );
      expect(tables.length, 3);

      await upgradedHelper.close();
    } finally {
      tmpDir.deleteSync(recursive: true);
    }
  });
}
