import 'package:drift/drift.dart';
import 'package:hoot/core/utils/utils.dart';

class Alarm extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get name => text().withDefault(const Constant(''))();

  DateTimeColumn get scheduledAt => dateTime()();

  BoolColumn get enable => boolean().withDefault(const Constant(false))();

  IntColumn get challengeId => integer()();

  IntColumn get challengeCount => integer().withDefault(const Constant(1))();

  TextColumn get repeatDays =>
      text().map(const StringListConverter()).withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {id};
}
