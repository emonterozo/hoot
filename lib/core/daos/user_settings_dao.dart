import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/user_settings.dart';

part 'user_settings_dao.g.dart';

@DriftAccessor(tables: [UserSettings])
class UserSettingsDao extends DatabaseAccessor<AppDatabase> with _$UserSettingsDaoMixin {
  UserSettingsDao(super.db);

  static const _rowId = 1;

  Stream<UserSetting?> watchSettings() {
    return (select(userSettings)..where((t) => t.id.equals(_rowId))).watchSingleOrNull();
  }

  Future<void> setName(String name) => _save(UserSettingsCompanion(name: Value(name)));

  Future<void> setOnboardingCompleted(bool value) =>
      _save(UserSettingsCompanion(onboardingCompleted: Value(value)));

  Future<void> setEnableVibration(bool value) =>
      _save(UserSettingsCompanion(enableVibration: Value(value)));

  // Creates the row on first save, then updates only the given columns.
  Future<void> _save(UserSettingsCompanion changes) async {
    await into(userSettings).insertOnConflictUpdate(changes.copyWith(id: const Value(_rowId)));
  }

  Future<UserSetting?> getSettings() {
    return (select(userSettings)..where((t) => t.id.equals(_rowId))).getSingleOrNull();
  }
}
