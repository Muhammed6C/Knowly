import 'package:uuid/uuid.dart';

import '../../../core/database/offline_first_repository.dart';

class Matiere implements SyncableEntity {
  const Matiere({
    required this.id,
    this.userId,
    required this.name,
    this.color,
    this.icon,
    this.description,
    this.version = 1,
    this.syncStatus = 'pending',
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Matiere.createNew({
    String? id,
    int? userId,
    required String name,
    String? color,
    String? icon,
    String? description,
  }) {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    return Matiere(
      id: id ?? const Uuid().v4(),
      userId: userId,
      name: name,
      color: color,
      icon: icon,
      description: description,
      version: 1,
      syncStatus: 'pending',
      createdAt: nowIso,
      updatedAt: nowIso,
    );
  }

  @override
  final String id;
  final int? userId;
  final String name;
  final String? color;
  final String? icon;
  final String? description;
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

  Matiere copyWith({
    String? name,
    String? color,
    String? icon,
    String? description,
    int? version,
    String? syncStatus,
    String? updatedAt,
    String? deletedAt,
  }) {
    return Matiere(
      id: id,
      userId: userId,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      version: version ?? this.version,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, dynamic> toDbMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'color': color,
        'icon': icon,
        'description': description,
        'version': version,
        'sync_status': syncStatus,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted_at': deletedAt,
      };

  @override
  Map<String, dynamic> toSyncPayload() => {
        'name': name,
        if (color != null) 'color': color,
        if (icon != null) 'icon': icon,
        if (description != null) 'description': description,
      };

  factory Matiere.fromDbMap(Map<String, dynamic> map) {
    return Matiere(
      id: map['id'] as String,
      userId: map['user_id'] as int?,
      name: map['name'] as String,
      color: map['color'] as String?,
      icon: map['icon'] as String?,
      description: map['description'] as String?,
      version: (map['version'] as int?) ?? 1,
      syncStatus: (map['sync_status'] as String?) ?? 'synced',
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      deletedAt: map['deleted_at'] as String?,
    );
  }
}
