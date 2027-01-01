import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/db_constants.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/sync/sync_queue_dao.dart';
import '../models/feynman_ui_state.dart';
import '../models/feynman_data_entities.dart';

class FeynmanRepository {
  FeynmanRepository({DatabaseHelper? databaseHelper, SyncQueueDao? queueDao})
    : _dbHelper = databaseHelper ?? DatabaseHelper.instance,
      _queueDao =
          queueDao ??
          SyncQueueDao(
            databaseHelper: databaseHelper ?? DatabaseHelper.instance,
          );

  final DatabaseHelper _dbHelper;
  final SyncQueueDao _queueDao;

  Future<FeynmanUiState?> load(String notionId) async {
    final db = await _dbHelper.database;
    final notions = await db.query(
      DbConstants.tableNotions,
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [notionId],
      limit: 1,
    );
    if (notions.isEmpty) return null;

    final notion = notions.first;
    final matiereRows = await db.query(
      DbConstants.tableMatieres,
      where: 'id = ?',
      whereArgs: [notion['matiere_id']],
      limit: 1,
    );

    final media = await db.query(
      DbConstants.tableNotionMedias,
      where: 'notion_id = ? AND deleted_at IS NULL',
      whereArgs: [notionId],
      orderBy: 'created_at DESC',
    );
    final photo = media.where((row) => row['type'] == 'photo').firstOrNull;
    final audio = media.where((row) => row['type'] == 'audio').firstOrNull;

    final verifications = await db.query(
      DbConstants.tableAiVerifications,
      where: 'notion_id = ? AND deleted_at IS NULL',
      whereArgs: [notionId],
      orderBy: 'created_at DESC',
      limit: 1,
    );

    final flashcards = await db.query(
      DbConstants.tableFlashcards,
      where: 'notion_id = ? AND deleted_at IS NULL',
      whereArgs: [notionId],
      orderBy: 'created_at ASC',
    );

    final verification = verifications.firstOrNull;
    final score = verification == null
        ? null
        : (verification['score'] as int? ??
              int.tryParse(verification['score'].toString()));

    final needsReverification =
        verification != null &&
        audio != null &&
        (audio['created_at'] as String).compareTo(
              verification['created_at'] as String,
            ) >
            0;

    final validPoints = _parsePoints(verification?['points_valides']);
    final missingPoints = _parsePoints(verification?['points_manquants']);
    final card = flashcards.isEmpty ? null : flashcards.first;

    return FeynmanUiState(
      matiereName: matiereRows.isEmpty
          ? ''
          : matiereRows.first['name'] as String,
      notionTitle: notion['title'] as String,
      hasPhoto: photo != null,
      tableauAnalyse: verification?['tableau_analyse'] == 1,
      isOffline: false,
      hasAudio: audio != null,
      audioElapsedSec: 0,
      audioDurationSec:
          (audio?['duree_sec'] as int?) ??
          int.tryParse(audio?['duree_sec']?.toString() ?? '') ??
          0,
      score: score,
      pointsValides: validPoints,
      pointsManquants: missingPoints,
      flashcardIndex: 1,
      flashcardTotal: flashcards.length,
      flashcardQuestion: card?['question'] as String? ?? '',
      flashcardAnswer: card?['answer'] as String? ?? '',
      flashcardHint: card?['indice'] as String?,
      flashcardNeedsReview: false,
      audioId: audio?['id'] as String?,
      photoId: photo?['id'] as String?,
      needsReverification: needsReverification,
    );
  }

  List<String> _parsePoints(dynamic value) {
    if (value == null) return const [];
    if (value is String) {
      if (value.startsWith('[')) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is List) {
            return decoded.map((item) => item.toString()).toList();
          }
        } catch (_) {}
      }
      if (value.contains('\u001f')) {
        return value.split('\u001f').where((item) => item.isNotEmpty).toList();
      }
      if (value.isNotEmpty) return [value];
    }
    return const [];
  }

  Future<void> savePendingMedia({
    required String notionId,
    required String mediaId,
    required String type,
    required String localPath,
    int? durationSec,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.insert(DbConstants.tableNotionMedias, {
      'id': mediaId,
      'notion_id': notionId,
      'type': type,
      'local_path': localPath,
      'duree_sec': durationSec,
      'version': 1,
      'sync_status': 'pending',
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<NotionMediaEntity>> getPendingMedia() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DbConstants.tableNotionMedias,
      where: "sync_status = 'pending' AND local_path IS NOT NULL AND deleted_at IS NULL",
      orderBy: 'created_at ASC',
    );
    return rows.map(NotionMediaEntity.fromDbMap).toList();
  }

  Future<void> markMediaUploaded({
    required String notionId,
    required String mediaId,
    required String type,
    int? durationSec,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc().toIso8601String();
    await db.transaction((txn) async {
      await txn.update(
        DbConstants.tableNotionMedias,
        {'duree_sec': durationSec, 'sync_status': 'synced', 'updated_at': now},
        where: 'id = ?',
        whereArgs: [mediaId],
      );
      await _queueDao.enqueue(
        txn,
        entityType: 'notion_media',
        entityId: mediaId,
        operation: 'create',
        payload: {
          'notion_id': notionId,
          'type': type,
          ...durationSec == null
              ? const <String, dynamic>{}
              : {'duree_sec': durationSec},
        },
      );
    });
  }

  Future<void> saveVerification({
    required String notionId,
    required String verificationId,
    required String audioId,
    String? photoId,
    required int score,
    required List<String> pointsValides,
    required List<String> pointsManquants,
    required bool tableauAnalyse,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc().toIso8601String();

    await db.transaction((txn) async {
      await txn.insert(DbConstants.tableAiVerifications, {
        'id': verificationId,
        'notion_id': notionId,
        'audio_id': audioId,
        'photo_id': photoId,
        'score': score,
        'points_valides': pointsValides.join('\u001f'),
        'points_manquants': pointsManquants.join('\u001f'),
        'tableau_analyse': tableauAnalyse ? 1 : 0,
        'version': 1,
        'sync_status': 'pending',
        'created_at': now,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.update(
        DbConstants.tableNotions,
        {
          'mastery': score,
          'mastery_level': score,
          'sync_status': 'pending',
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: [notionId],
      );
      await _queueDao.enqueue(
        txn,
        entityType: 'ai_verification',
        entityId: verificationId,
        operation: 'create',
        payload: {
          'notion_id': notionId,
          'audio_id': audioId,
          ...photoId == null
              ? const <String, dynamic>{}
              : {'photo_id': photoId},
          'score': score,
          'points_valides': pointsValides,
          'points_manquants': pointsManquants,
          'tableau_analyse': tableauAnalyse,
        },
      );
    });
  }

  Future<void> saveReview({required String notionId}) async {
    final db = await _dbHelper.database;
    final now = DateTime.now().toUtc().toIso8601String();
    final reviewId = const Uuid().v4();

    await db.transaction((txn) async {
      await txn.insert(DbConstants.tableReviewLogs, {
        'id': reviewId,
        'notion_id': notionId,
        'reviewed_at': now,
        'version': 1,
        'sync_status': 'pending',
        'created_at': now,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await _queueDao.enqueue(
        txn,
        entityType: 'review_log',
        entityId: reviewId,
        operation: 'create',
        payload: {'notion_id': notionId, 'reviewed_at': now},
      );
    });
  }
}
