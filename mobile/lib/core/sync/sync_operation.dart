import 'dart:convert';

class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payload,
    this.baseVersion,
    this.retryCount = 0,
    this.maxRetries = 5,
    this.nextRetryAt,
    this.lastError,
    this.status = 'pending',
    required this.createdAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String operation; // 'create' | 'update' | 'delete'
  final Map<String, dynamic> payload;
  final int? baseVersion;
  final int retryCount;
  final int maxRetries;
  final String? nextRetryAt;
  final String? lastError;
  final String status; // 'pending' | 'failed' | 'conflict'
  final String createdAt;

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'entity_type': entityType,
        'entity_id': entityId,
        'operation': operation,
        'payload': jsonEncode(payload),
        'base_version': baseVersion,
        'retry_count': retryCount,
        'max_retries': maxRetries,
        'next_retry_at': nextRetryAt,
        'last_error': lastError,
        'status': status,
        'created_at': createdAt,
      };

  Map<String, dynamic> toApiJson() => {
        'id': id,
        'entity_type': entityType,
        'entity_id': entityId,
        'operation': operation,
        'payload': payload,
        if (baseVersion != null) 'base_version': baseVersion,
      };

  factory SyncOperation.fromDbMap(Map<String, dynamic> map) {
    return SyncOperation(
      id: map['id'] as String,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      operation: map['operation'] as String,
      payload: map['payload'] != null
          ? jsonDecode(map['payload'] as String) as Map<String, dynamic>
          : <String, dynamic>{},
      baseVersion: map['base_version'] as int?,
      retryCount: (map['retry_count'] as int?) ?? 0,
      maxRetries: (map['max_retries'] as int?) ?? 5,
      nextRetryAt: map['next_retry_at'] as String?,
      lastError: map['last_error'] as String?,
      status: (map['status'] as String?) ?? 'pending',
      createdAt: map['created_at'] as String,
    );
  }
}
