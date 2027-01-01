import 'package:uuid/uuid.dart';

import '../../../core/database/offline_first_repository.dart';

class FeynmanNotion implements SyncableEntity {
  const FeynmanNotion({
    required this.id,
    this.userId,
    required this.matiereId,
    this.dossierId,
    required this.title,
    this.content,
    this.feynmanExplanation,
    this.masteryLevel = 0,
    this.mastery = 0,
    this.version = 1,
    this.syncStatus = 'synced',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  final int? userId;
  final String matiereId;
  final String? dossierId;
  final String title;
  final String? content;
  final String? feynmanExplanation;
  final int masteryLevel;
  final int mastery;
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

  FeynmanNotion copyWith({
    int? mastery,
    int? version,
    String? syncStatus,
    String? updatedAt,
  }) {
    return FeynmanNotion(
      id: id,
      userId: userId,
      matiereId: matiereId,
      dossierId: dossierId,
      title: title,
      content: content,
      feynmanExplanation: feynmanExplanation,
      masteryLevel: masteryLevel,
      mastery: mastery ?? this.mastery,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt,
    );
  }

  @override
  Map<String, dynamic> toDbMap() => {
    'id': id,
    'user_id': userId,
    'matiere_id': matiereId,
    'dossier_id': dossierId,
    'title': title,
    'content': content,
    'feynman_explanation': feynmanExplanation,
    'mastery_level': masteryLevel,
    'mastery': mastery,
    'version': version,
    'sync_status': syncStatus,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'deleted_at': deletedAt,
  };

  @override
  Map<String, dynamic> toSyncPayload() => {
    'matiere_id': matiereId,
    if (dossierId != null) 'dossier_id': dossierId,
    'title': title,
    if (content != null) 'content': content,
    if (feynmanExplanation != null) 'feynman_explanation': feynmanExplanation,
    'mastery_level': masteryLevel,
    'mastery': mastery,
  };

  factory FeynmanNotion.fromDbMap(Map<String, dynamic> map) => FeynmanNotion(
    id: map['id'] as String,
    userId: map['user_id'] as int?,
    matiereId: map['matiere_id'] as String,
    dossierId: map['dossier_id'] as String?,
    title: map['title'] as String,
    content: map['content'] as String?,
    feynmanExplanation: map['feynman_explanation'] as String?,
    masteryLevel: (map['mastery_level'] as int?) ?? 0,
    mastery: (map['mastery'] as int?) ?? 0,
    version: (map['version'] as int?) ?? 1,
    syncStatus: (map['sync_status'] as String?) ?? 'synced',
    createdAt: map['created_at'] as String,
    updatedAt: map['updated_at'] as String,
    deletedAt: map['deleted_at'] as String?,
  );
}

class FeynmanFlashcard implements SyncableEntity {
  const FeynmanFlashcard({
    required this.id,
    required this.notionId,
    required this.question,
    required this.answer,
    this.hint,
    this.needsReview = false,
    this.version = 1,
    this.syncStatus = 'synced',
    required this.createdAt,
    required this.updatedAt,
  });

  factory FeynmanFlashcard.createNew({
    required String notionId,
    required String question,
    required String answer,
    String? hint,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return FeynmanFlashcard(
      id: const Uuid().v4(),
      notionId: notionId,
      question: question,
      answer: answer,
      hint: hint,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  final String id;
  final String notionId;
  final String question;
  final String answer;
  final String? hint;
  final bool needsReview;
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
    'question': question,
    'answer': answer,
    'indice': hint,
    'version': version,
    'sync_status': syncStatus,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  @override
  Map<String, dynamic> toSyncPayload() => {
    'notion_id': notionId,
    'question': question,
    'answer': answer,
    if (hint != null) 'indice': hint,
  };

  factory FeynmanFlashcard.fromDbMap(Map<String, dynamic> map) =>
      FeynmanFlashcard(
        id: map['id'] as String,
        notionId: map['notion_id'] as String,
        question: map['question'] as String,
        answer: map['answer'] as String,
        hint: map['indice'] as String?,
        needsReview: (map['needs_review'] as int? ?? 0) == 1,
        version: (map['version'] as int?) ?? 1,
        syncStatus: (map['sync_status'] as String?) ?? 'synced',
        createdAt: map['created_at'] as String,
        updatedAt: map['updated_at'] as String,
      );
}
