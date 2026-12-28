import 'dart:convert';

import 'package:drift/drift.dart';

class Alarm extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withDefault(const Constant(''))();

  IntColumn get timeOfDay => integer()();

  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  BoolColumn get isRandom => boolean().withDefault(const Constant(false))();

  IntColumn get challengeId => integer()();

  IntColumn get challengeCount => integer().withDefault(const Constant(1))();

  // 1 is Monday and 7 is Sunday. Empty for an alarm that rings once.
  TextColumn get repeatDays => text().map(const IntListConverter())();
}

class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) => (jsonDecode(fromDb) as List).cast<int>();

  @override
  String toSql(List<int> value) => jsonEncode(value);
}
