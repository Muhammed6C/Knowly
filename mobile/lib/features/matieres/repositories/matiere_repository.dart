import '../../../core/constants/db_constants.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/offline_first_repository.dart';
import '../../../core/sync/sync_queue_dao.dart';
import '../../../core/sync/sync_service.dart';
import '../models/matiere.dart';

class MatiereRepository extends OfflineFirstRepository<Matiere> {
  MatiereRepository({
    DatabaseHelper? databaseHelper,
    SyncQueueDao? queueDao,
    SyncService? syncService,
  }) : super(
          tableName: DbConstants.tableMatieres,
          entityType: 'matiere',
          fromDbMap: Matiere.fromDbMap,
          databaseHelper: databaseHelper,
          queueDao: queueDao,
          syncService: syncService,
        );
}
