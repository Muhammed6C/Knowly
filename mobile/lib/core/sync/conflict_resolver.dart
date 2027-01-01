enum ConflictResolutionStrategy {
  serverWins,
  clientWins,
  lastWriteWins,
}

enum ConflictOutcome {
  keepServer,
  retryClient,
}

class ConflictResolver {
  const ConflictResolver({
    this.strategy = ConflictResolutionStrategy.serverWins,
  });

  final ConflictResolutionStrategy strategy;

  ConflictOutcome resolve({
    required Map<String, dynamic>? localRecord,
    required Map<String, dynamic> serverRecord,
  }) {
    switch (strategy) {
      case ConflictResolutionStrategy.serverWins:
        return ConflictOutcome.keepServer;
      case ConflictResolutionStrategy.clientWins:
        return ConflictOutcome.retryClient;
      case ConflictResolutionStrategy.lastWriteWins:
        final localUpdated = _parseDate(localRecord?['updated_at'] as String?);
        final serverUpdated = _parseDate(serverRecord['updated_at'] as String?);
        if (localUpdated != null &&
            serverUpdated != null &&
            localUpdated.isAfter(serverUpdated)) {
          return ConflictOutcome.retryClient;
        }
        return ConflictOutcome.keepServer;
    }
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toUtc();
  }
}
