import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/tables/user_settings.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [UserSettings], daos: [UserSettingsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'hoot'));

  @override
  int get schemaVersion => 1;
}
