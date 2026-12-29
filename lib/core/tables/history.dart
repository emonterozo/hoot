import 'package:drift/drift.dart';

class History extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get scheduledAt => dateTime()();

  DateTimeColumn get completedAt => dateTime()();

  IntColumn get challengeId => integer()();

  IntColumn get challengeCount => integer().withDefault(const Constant(0))();
}
