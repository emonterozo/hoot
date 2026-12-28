import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/history.dart';

part 'history_dao.g.dart';

@DriftAccessor(tables: [History])
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.db);

  Stream<List<HistoryData>> watchHistory() {
    return (select(history)..orderBy([(t) => OrderingTerm.desc(t.scheduledAt)])).watch();
  }

  Future<int> addHistory(HistoryCompanion entry) => into(history).insert(entry);

  Future<HistoryData?> getHistory(int id) {
    return (select(history)..where((t) => t.id.equals(id))).getSingleOrNull();
  }
}
