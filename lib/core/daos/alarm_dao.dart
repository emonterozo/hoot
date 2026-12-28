import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/alarm.dart';

part 'alarm_dao.g.dart';

@DriftAccessor(tables: [Alarm])
class AlarmDao extends DatabaseAccessor<AppDatabase> with _$AlarmDaoMixin {
  AlarmDao(super.db);

  Stream<List<AlarmData>> watchAlarms() {
    return (select(alarm)..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)])).watch();
  }

  Future<int> addAlarm(AlarmCompanion entry) => into(alarm).insert(entry);

  Future<void> setEnable(int id, bool value) => _update(id, AlarmCompanion(enable: Value(value)));

  Future<void> updateAlarm(int id, AlarmCompanion changes) => _update(id, changes);

  Future<void> deleteAlarm(int id) async {
    await (delete(alarm)..where((t) => t.id.equals(id))).go();
  }

  Future<void> _update(int id, AlarmCompanion changes) async {
    await (update(alarm)..where((t) => t.id.equals(id))).write(changes);
  }

  Future<AlarmData?> getAlarm(int id) {
    return (select(alarm)..where((t) => t.id.equals(id))).getSingleOrNull();
  }
}
