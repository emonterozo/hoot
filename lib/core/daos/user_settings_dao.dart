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

  Future<void> completeOnboarding() {
    return _save(
      const UserSettingsCompanion(
        onboardingCompleted: Value(true),
        enableSound: Value(true),
        enableChallenge: Value(true),
      ),
    );
  }

  Future<void> setEnableSound(bool value) =>
      _save(UserSettingsCompanion(enableSound: Value(value)));

  Future<void> setEnableChallenge(bool value) =>
      _save(UserSettingsCompanion(enableChallenge: Value(value)));

  Future<void> _save(UserSettingsCompanion changes) async {
    await into(userSettings).insertOnConflictUpdate(changes.copyWith(id: const Value(_rowId)));
  }

  Future<UserSetting?> getSettings() {
    return (select(userSettings)..where((t) => t.id.equals(_rowId))).getSingleOrNull();
  }
}
