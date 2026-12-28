// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alarm_dao.dart';

// ignore_for_file: type=lint
mixin _$AlarmDaoMixin on DatabaseAccessor<AppDatabase> {
  $AlarmTable get alarm => attachedDatabase.alarm;
  AlarmDaoManager get managers => AlarmDaoManager(this);
}

class AlarmDaoManager {
  final _$AlarmDaoMixin _db;
  AlarmDaoManager(this._db);
  $$AlarmTableTableManager get alarm => $$AlarmTableTableManager(_db.attachedDatabase, _db.alarm);
}
