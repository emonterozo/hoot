import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/daos/history_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/tables/alarm.dart';
import 'package:hoot/core/tables/history.dart';
import 'package:hoot/core/tables/user_settings.dart';
import 'package:hoot/core/utils/utils.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [UserSettings, Alarm, History],
  daos: [UserSettingsDao, AlarmDao, HistoryDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'hoot'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(alarm);
        await m.createTable(history);
      }
    },
  );
}
