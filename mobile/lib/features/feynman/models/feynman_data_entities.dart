import '../../../core/database/offline_first_repository.dart';

class NotionMediaEntity implements SyncableEntity {
  const NotionMediaEntity({
    required this.id,
    this.userId,
    required this.notionId,
    required this.type,
    this.remotePath,
    this.localPath,
    this.durationSec,
    this.version = 1,
    this.syncStatus = 'pending',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final int? userId;
  final String notionId;
  final String type;
  final String? remotePath;
  final String? localPath;
  final int? durationSec;
  @override
  final int version;
  @override
  final String syncStatus;
  @override
  final String createdAt;
  @override
  final String updatedAt;
  @override
  final String? deletedAt;

  @override
  Map<String, dynamic> toDbMap() => {
    'id': id,
    'user_id': userId,
    'notion_id': notionId,
    'type': type,
    'chemin': remotePath,
    'local_path': localPath,
    'duree_sec': durationSec,
    'version': version,
    'sync_status': syncStatus,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'deleted_at': deletedAt,
  };

  @override
  Map<String, dynamic> toSyncPayload() => {
    'notion_id': notionId,
    'type': type,
    if (durationSec != null) 'duree_sec': durationSec,
  };

  factory NotionMediaEntity.fromDbMap(Map<String, dynamic> map) =>
      NotionMediaEntity(
        id: map['id'] as String,
        userId: map['user_id'] as int?,
        notionId: map['notion_id'] as String,
        type: map['type'] as String,
        remotePath: map['chemin'] as String?,
        localPath: map['local_path'] as String?,
        durationSec: map['duree_sec'] as int?,
        version: (map['version'] as int?) ?? 1,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String,
        deletedAt: map['deleted_at'] as String?,
      );
}

class AiVerificationEntity implements SyncableEntity {
  const AiVerificationEntity({
    required this.id,
    required this.notionId,
    required this.audioId,
    this.photoId,
    required this.score,
    required this.pointsValides,
    required this.pointsManquants,
    required this.tableauAnalyse,
    this.version = 1,
    this.syncStatus = 'synced',
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  final String id;
  final String notionId;
  final String audioId;
  final String? photoId;
  final int score;
  final List<String> pointsValides;
  final List<String> pointsManquants;
  final bool tableauAnalyse;
  @override
  final int version;
  @override
  final String syncStatus;
  @override
  final String createdAt;
  @override
  final String updatedAt;
  @override
  String? get deletedAt => null;

  @override
  Map<String, dynamic> toDbMap() => {
    'id': id,
    'notion_id': notionId,
    'audio_id': audioId,
    'photo_id': photoId,
    'score': score,
    'points_valides': pointsValides.join('\u001f'),
    'points_manquants': pointsManquants.join('\u001f'),
    'tableau_analyse': tableauAnalyse ? 1 : 0,
    'version': version,
    'sync_status': syncStatus,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  @override
  Map<String, dynamic> toSyncPayload() => {
    'notion_id': notionId,
    'audio_id': audioId,
    if (photoId != null) 'photo_id': photoId,
    'score': score,
    'points_valides': pointsValides,
    'points_manquants': pointsManquants,
    'tableau_analyse': tableauAnalyse,
  };

  factory AiVerificationEntity.fromDbMap(Map<String, dynamic> map) {
    List<String> parseList(dynamic value) {
      if (value is List) return value.map((e) => e.toString()).toList();
      final text = value?.toString();
      if (text == null || text.isEmpty) return const [];
      return text.split('\u001f').where((e) => e.isNotEmpty).toList();
    }

    return AiVerificationEntity(
      id: map['id'] as String,
      notionId: map['notion_id'] as String,
      audioId: map['audio_id'] as String,
      photoId: map['photo_id'] as String?,
      score: (map['score'] as int?) ?? 0,
      pointsValides: parseList(map['points_valides']),
      pointsManquants: parseList(map['points_manquants']),
      tableauAnalyse: (map['tableau_analyse'] as int? ?? 0) == 1,
      version: (map['version'] as int?) ?? 1,
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class ReviewLogEntity implements SyncableEntity {
  const ReviewLogEntity({
    required this.id,
    required this.notionId,
    required this.reviewedAt,
    this.version = 1,
    this.syncStatus = 'pending',
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  final String id;
  final String notionId;
  final String reviewedAt;
  @override
  final int version;
  @override
  final String syncStatus;
  @override
  final String createdAt;
  @override
  final String updatedAt;
  @override
  String? get deletedAt => null;

  @override
  Map<String, dynamic> toDbMap() => {
    'id': id,
    'notion_id': notionId,
    'reviewed_at': reviewedAt,
    'version': version,
    'sync_status': syncStatus,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  @override
  Map<String, dynamic> toSyncPayload() => {
    'notion_id': notionId,
    'reviewed_at': reviewedAt,
  };

  factory ReviewLogEntity.fromDbMap(Map<String, dynamic> map) =>
      ReviewLogEntity(
        id: map['id'] as String,
        notionId: map['notion_id'] as String,
        reviewedAt: map['reviewed_at'] as String,
        version: (map['version'] as int?) ?? 1,
        syncStatus: (map['sync_status'] as String?) ?? 'pending',
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String,
      );
}
