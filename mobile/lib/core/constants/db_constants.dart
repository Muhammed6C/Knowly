class DbConstants {
  DbConstants._();

  static const String databaseName = 'knowly_local.db';
  static const int databaseVersion = 2;

  static const String tableMatieres = 'matieres';
  static const String tableDossiers = 'dossiers';
  static const String tableNotions = 'notions';
  static const String tableFlashcards = 'flashcards';
  static const String tableFocusSessions = 'focus_sessions';
  static const String tableNotionMedias = 'notion_medias';
  static const String tableAiVerifications = 'ai_verifications';
  static const String tableReviewLogs = 'review_logs';
  static const String tableSyncQueue = 'sync_queue';
  static const String tableSyncMetadata = 'sync_metadata';
}
