import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/alarm.dart';

part 'alarm_dao.g.dart';

@DriftAccessor(tables: [Alarm])
class AlarmDao extends DatabaseAccessor<AppDatabase> with _$AlarmDaoMixin {
  AlarmDao(super.db);

  Stream<List<AlarmData>> watchAlarms({int? limit}) {
    final query = select(alarm)
      ..orderBy([(t) => OrderingTerm.asc(t.timeOfDay), (t) => OrderingTerm.asc(t.id)]);
    if (limit != null) query.limit(limit);
    return query.watch();
  }

  Future<int> addAlarm(AlarmCompanion entry) => into(alarm).insert(entry);

  Future<void> updateAlarm(int id, AlarmCompanion changes) async {
    await (update(alarm)..where((t) => t.id.equals(id))).write(changes);
  }

  Future<void> setIsEnabled(int id, bool value) =>
      updateAlarm(id, AlarmCompanion(isEnabled: Value(value)));

  Future<void> deleteAlarm(int id) async {
    await (delete(alarm)..where((t) => t.id.equals(id))).go();
  }

  Future<AlarmData?> getAlarm(int id) =>
      (select(alarm)..where((t) => t.id.equals(id))).getSingleOrNull();
}
