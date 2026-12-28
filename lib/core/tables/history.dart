import 'package:drift/drift.dart';

class History extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  DateTimeColumn get scheduledAt => dateTime()();

  DateTimeColumn get completedAt => dateTime()();

  IntColumn get challengeId => integer()();

  IntColumn get challengeCount => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}
