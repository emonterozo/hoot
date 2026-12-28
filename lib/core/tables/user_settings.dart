import 'package:drift/drift.dart';

class UserSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get name => text().withDefault(const Constant(''))();

  BoolColumn get onboardingCompleted => boolean().withDefault(const Constant(false))();

  BoolColumn get enableSound => boolean().withDefault(const Constant(true))();

  BoolColumn get enableChallenge => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}
