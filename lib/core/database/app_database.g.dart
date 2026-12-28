// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserSettingsTable extends UserSettings with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _onboardingCompletedMeta = const VerificationMeta(
    'onboardingCompleted',
  );
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _enableSoundMeta = const VerificationMeta('enableSound');
  @override
  late final GeneratedColumn<bool> enableSound = GeneratedColumn<bool>(
    'enable_sound',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("enable_sound" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _enableChallengeMeta = const VerificationMeta('enableChallenge');
  @override
  late final GeneratedColumn<bool> enableChallenge = GeneratedColumn<bool>(
    'enable_challenge',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("enable_challenge" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    onboardingCompleted,
    enableSound,
    enableChallenge,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('enable_sound')) {
      context.handle(
        _enableSoundMeta,
        enableSound.isAcceptableOrUnknown(data['enable_sound']!, _enableSoundMeta),
      );
    }
    if (data.containsKey('enable_challenge')) {
      context.handle(
        _enableChallengeMeta,
        enableChallenge.isAcceptableOrUnknown(data['enable_challenge']!, _enableChallengeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      enableSound: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_sound'],
      )!,
      enableChallenge: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_challenge'],
      )!,
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final int id;
  final String name;
  final bool onboardingCompleted;
  final bool enableSound;
  final bool enableChallenge;
  const UserSetting({
    required this.id,
    required this.name,
    required this.onboardingCompleted,
    required this.enableSound,
    required this.enableChallenge,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['enable_sound'] = Variable<bool>(enableSound);
    map['enable_challenge'] = Variable<bool>(enableChallenge);
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      name: Value(name),
      onboardingCompleted: Value(onboardingCompleted),
      enableSound: Value(enableSound),
      enableChallenge: Value(enableChallenge),
    );
  }

  factory UserSetting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      onboardingCompleted: serializer.fromJson<bool>(json['onboardingCompleted']),
      enableSound: serializer.fromJson<bool>(json['enableSound']),
      enableChallenge: serializer.fromJson<bool>(json['enableChallenge']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'enableSound': serializer.toJson<bool>(enableSound),
      'enableChallenge': serializer.toJson<bool>(enableChallenge),
    };
  }

  UserSetting copyWith({
    int? id,
    String? name,
    bool? onboardingCompleted,
    bool? enableSound,
    bool? enableChallenge,
  }) => UserSetting(
    id: id ?? this.id,
    name: name ?? this.name,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    enableSound: enableSound ?? this.enableSound,
    enableChallenge: enableChallenge ?? this.enableChallenge,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      enableSound: data.enableSound.present ? data.enableSound.value : this.enableSound,
      enableChallenge: data.enableChallenge.present
          ? data.enableChallenge.value
          : this.enableChallenge,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('enableSound: $enableSound, ')
          ..write('enableChallenge: $enableChallenge')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, onboardingCompleted, enableSound, enableChallenge);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.id == this.id &&
          other.name == this.name &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.enableSound == this.enableSound &&
          other.enableChallenge == this.enableChallenge);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> onboardingCompleted;
  final Value<bool> enableSound;
  final Value<bool> enableChallenge;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.enableSound = const Value.absent(),
    this.enableChallenge = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.enableSound = const Value.absent(),
    this.enableChallenge = const Value.absent(),
  });
  static Insertable<UserSetting> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? onboardingCompleted,
    Expression<bool>? enableSound,
    Expression<bool>? enableChallenge,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (onboardingCompleted != null) 'onboarding_completed': onboardingCompleted,
      if (enableSound != null) 'enable_sound': enableSound,
      if (enableChallenge != null) 'enable_challenge': enableChallenge,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? onboardingCompleted,
    Value<bool>? enableSound,
    Value<bool>? enableChallenge,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      enableSound: enableSound ?? this.enableSound,
      enableChallenge: enableChallenge ?? this.enableChallenge,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (enableSound.present) {
      map['enable_sound'] = Variable<bool>(enableSound.value);
    }
    if (enableChallenge.present) {
      map['enable_challenge'] = Variable<bool>(enableChallenge.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('enableSound: $enableSound, ')
          ..write('enableChallenge: $enableChallenge')
          ..write(')'))
        .toString();
  }
}

class $AlarmTable extends Alarm with TableInfo<$AlarmTable, AlarmData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlarmTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _timeOfDayMeta = const VerificationMeta('timeOfDay');
  @override
  late final GeneratedColumn<int> timeOfDay = GeneratedColumn<int>(
    'time_of_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta('isEnabled');
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_enabled" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isRandomMeta = const VerificationMeta('isRandom');
  @override
  late final GeneratedColumn<bool> isRandom = GeneratedColumn<bool>(
    'is_random',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_random" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _challengeIdMeta = const VerificationMeta('challengeId');
  @override
  late final GeneratedColumn<int> challengeId = GeneratedColumn<int>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeCountMeta = const VerificationMeta('challengeCount');
  @override
  late final GeneratedColumn<int> challengeCount = GeneratedColumn<int>(
    'challenge_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> repeatDays =
      GeneratedColumn<String>(
        'repeat_days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>($AlarmTable.$converterrepeatDays);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    timeOfDay,
    isEnabled,
    isRandom,
    challengeId,
    challengeCount,
    repeatDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alarm';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlarmData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('time_of_day')) {
      context.handle(
        _timeOfDayMeta,
        timeOfDay.isAcceptableOrUnknown(data['time_of_day']!, _timeOfDayMeta),
      );
    } else if (isInserting) {
      context.missing(_timeOfDayMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('is_random')) {
      context.handle(
        _isRandomMeta,
        isRandom.isAcceptableOrUnknown(data['is_random']!, _isRandomMeta),
      );
    }
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(data['challenge_id']!, _challengeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('challenge_count')) {
      context.handle(
        _challengeCountMeta,
        challengeCount.isAcceptableOrUnknown(data['challenge_count']!, _challengeCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlarmData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlarmData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      timeOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_of_day'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      isRandom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_random'],
      )!,
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_id'],
      )!,
      challengeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_count'],
      )!,
      repeatDays: $AlarmTable.$converterrepeatDays.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}repeat_days'],
        )!,
      ),
    );
  }

  @override
  $AlarmTable createAlias(String alias) {
    return $AlarmTable(attachedDatabase, alias);
  }

  static TypeConverter<List<int>, String> $converterrepeatDays = const IntListConverter();
}

class AlarmData extends DataClass implements Insertable<AlarmData> {
  final int id;
  final String name;
  final int timeOfDay;
  final bool isEnabled;
  final bool isRandom;
  final int challengeId;
  final int challengeCount;
  final List<int> repeatDays;
  const AlarmData({
    required this.id,
    required this.name,
    required this.timeOfDay,
    required this.isEnabled,
    required this.isRandom,
    required this.challengeId,
    required this.challengeCount,
    required this.repeatDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['time_of_day'] = Variable<int>(timeOfDay);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['is_random'] = Variable<bool>(isRandom);
    map['challenge_id'] = Variable<int>(challengeId);
    map['challenge_count'] = Variable<int>(challengeCount);
    {
      map['repeat_days'] = Variable<String>($AlarmTable.$converterrepeatDays.toSql(repeatDays));
    }
    return map;
  }

  AlarmCompanion toCompanion(bool nullToAbsent) {
    return AlarmCompanion(
      id: Value(id),
      name: Value(name),
      timeOfDay: Value(timeOfDay),
      isEnabled: Value(isEnabled),
      isRandom: Value(isRandom),
      challengeId: Value(challengeId),
      challengeCount: Value(challengeCount),
      repeatDays: Value(repeatDays),
    );
  }

  factory AlarmData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlarmData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      timeOfDay: serializer.fromJson<int>(json['timeOfDay']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      isRandom: serializer.fromJson<bool>(json['isRandom']),
      challengeId: serializer.fromJson<int>(json['challengeId']),
      challengeCount: serializer.fromJson<int>(json['challengeCount']),
      repeatDays: serializer.fromJson<List<int>>(json['repeatDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'timeOfDay': serializer.toJson<int>(timeOfDay),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'isRandom': serializer.toJson<bool>(isRandom),
      'challengeId': serializer.toJson<int>(challengeId),
      'challengeCount': serializer.toJson<int>(challengeCount),
      'repeatDays': serializer.toJson<List<int>>(repeatDays),
    };
  }

  AlarmData copyWith({
    int? id,
    String? name,
    int? timeOfDay,
    bool? isEnabled,
    bool? isRandom,
    int? challengeId,
    int? challengeCount,
    List<int>? repeatDays,
  }) => AlarmData(
    id: id ?? this.id,
    name: name ?? this.name,
    timeOfDay: timeOfDay ?? this.timeOfDay,
    isEnabled: isEnabled ?? this.isEnabled,
    isRandom: isRandom ?? this.isRandom,
    challengeId: challengeId ?? this.challengeId,
    challengeCount: challengeCount ?? this.challengeCount,
    repeatDays: repeatDays ?? this.repeatDays,
  );
  AlarmData copyWithCompanion(AlarmCompanion data) {
    return AlarmData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      timeOfDay: data.timeOfDay.present ? data.timeOfDay.value : this.timeOfDay,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      isRandom: data.isRandom.present ? data.isRandom.value : this.isRandom,
      challengeId: data.challengeId.present ? data.challengeId.value : this.challengeId,
      challengeCount: data.challengeCount.present ? data.challengeCount.value : this.challengeCount,
      repeatDays: data.repeatDays.present ? data.repeatDays.value : this.repeatDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlarmData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isRandom: $isRandom, ')
          ..write('challengeId: $challengeId, ')
          ..write('challengeCount: $challengeCount, ')
          ..write('repeatDays: $repeatDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    timeOfDay,
    isEnabled,
    isRandom,
    challengeId,
    challengeCount,
    repeatDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlarmData &&
          other.id == this.id &&
          other.name == this.name &&
          other.timeOfDay == this.timeOfDay &&
          other.isEnabled == this.isEnabled &&
          other.isRandom == this.isRandom &&
          other.challengeId == this.challengeId &&
          other.challengeCount == this.challengeCount &&
          other.repeatDays == this.repeatDays);
}

class AlarmCompanion extends UpdateCompanion<AlarmData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> timeOfDay;
  final Value<bool> isEnabled;
  final Value<bool> isRandom;
  final Value<int> challengeId;
  final Value<int> challengeCount;
  final Value<List<int>> repeatDays;
  const AlarmCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.timeOfDay = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isRandom = const Value.absent(),
    this.challengeId = const Value.absent(),
    this.challengeCount = const Value.absent(),
    this.repeatDays = const Value.absent(),
  });
  AlarmCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    required int timeOfDay,
    this.isEnabled = const Value.absent(),
    this.isRandom = const Value.absent(),
    required int challengeId,
    this.challengeCount = const Value.absent(),
    required List<int> repeatDays,
  }) : timeOfDay = Value(timeOfDay),
       challengeId = Value(challengeId),
       repeatDays = Value(repeatDays);
  static Insertable<AlarmData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? timeOfDay,
    Expression<bool>? isEnabled,
    Expression<bool>? isRandom,
    Expression<int>? challengeId,
    Expression<int>? challengeCount,
    Expression<String>? repeatDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (timeOfDay != null) 'time_of_day': timeOfDay,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (isRandom != null) 'is_random': isRandom,
      if (challengeId != null) 'challenge_id': challengeId,
      if (challengeCount != null) 'challenge_count': challengeCount,
      if (repeatDays != null) 'repeat_days': repeatDays,
    });
  }

  AlarmCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? timeOfDay,
    Value<bool>? isEnabled,
    Value<bool>? isRandom,
    Value<int>? challengeId,
    Value<int>? challengeCount,
    Value<List<int>>? repeatDays,
  }) {
    return AlarmCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      isEnabled: isEnabled ?? this.isEnabled,
      isRandom: isRandom ?? this.isRandom,
      challengeId: challengeId ?? this.challengeId,
      challengeCount: challengeCount ?? this.challengeCount,
      repeatDays: repeatDays ?? this.repeatDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (timeOfDay.present) {
      map['time_of_day'] = Variable<int>(timeOfDay.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (isRandom.present) {
      map['is_random'] = Variable<bool>(isRandom.value);
    }
    if (challengeId.present) {
      map['challenge_id'] = Variable<int>(challengeId.value);
    }
    if (challengeCount.present) {
      map['challenge_count'] = Variable<int>(challengeCount.value);
    }
    if (repeatDays.present) {
      map['repeat_days'] = Variable<String>(
        $AlarmTable.$converterrepeatDays.toSql(repeatDays.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlarmCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('timeOfDay: $timeOfDay, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isRandom: $isRandom, ')
          ..write('challengeId: $challengeId, ')
          ..write('challengeCount: $challengeCount, ')
          ..write('repeatDays: $repeatDays')
          ..write(')'))
        .toString();
  }
}

class $HistoryTable extends History with TableInfo<$HistoryTable, HistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _scheduledAtMeta = const VerificationMeta('scheduledAt');
  @override
  late final GeneratedColumn<DateTime> scheduledAt = GeneratedColumn<DateTime>(
    'scheduled_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeIdMeta = const VerificationMeta('challengeId');
  @override
  late final GeneratedColumn<int> challengeId = GeneratedColumn<int>(
    'challenge_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challengeCountMeta = const VerificationMeta('challengeCount');
  @override
  late final GeneratedColumn<int> challengeCount = GeneratedColumn<int>(
    'challenge_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, scheduledAt, completedAt, challengeId, challengeCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scheduled_at')) {
      context.handle(
        _scheduledAtMeta,
        scheduledAt.isAcceptableOrUnknown(data['scheduled_at']!, _scheduledAtMeta),
      );
    } else if (isInserting) {
      context.missing(_scheduledAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(data['completed_at']!, _completedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('challenge_id')) {
      context.handle(
        _challengeIdMeta,
        challengeId.isAcceptableOrUnknown(data['challenge_id']!, _challengeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challengeIdMeta);
    }
    if (data.containsKey('challenge_count')) {
      context.handle(
        _challengeCountMeta,
        challengeCount.isAcceptableOrUnknown(data['challenge_count']!, _challengeCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      scheduledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      challengeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_id'],
      )!,
      challengeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challenge_count'],
      )!,
    );
  }

  @override
  $HistoryTable createAlias(String alias) {
    return $HistoryTable(attachedDatabase, alias);
  }
}

class HistoryData extends DataClass implements Insertable<HistoryData> {
  final int id;
  final DateTime scheduledAt;
  final DateTime completedAt;
  final int challengeId;
  final int challengeCount;
  const HistoryData({
    required this.id,
    required this.scheduledAt,
    required this.completedAt,
    required this.challengeId,
    required this.challengeCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scheduled_at'] = Variable<DateTime>(scheduledAt);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['challenge_id'] = Variable<int>(challengeId);
    map['challenge_count'] = Variable<int>(challengeCount);
    return map;
  }

  HistoryCompanion toCompanion(bool nullToAbsent) {
    return HistoryCompanion(
      id: Value(id),
      scheduledAt: Value(scheduledAt),
      completedAt: Value(completedAt),
      challengeId: Value(challengeId),
      challengeCount: Value(challengeCount),
    );
  }

  factory HistoryData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryData(
      id: serializer.fromJson<int>(json['id']),
      scheduledAt: serializer.fromJson<DateTime>(json['scheduledAt']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      challengeId: serializer.fromJson<int>(json['challengeId']),
      challengeCount: serializer.fromJson<int>(json['challengeCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scheduledAt': serializer.toJson<DateTime>(scheduledAt),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'challengeId': serializer.toJson<int>(challengeId),
      'challengeCount': serializer.toJson<int>(challengeCount),
    };
  }

  HistoryData copyWith({
    int? id,
    DateTime? scheduledAt,
    DateTime? completedAt,
    int? challengeId,
    int? challengeCount,
  }) => HistoryData(
    id: id ?? this.id,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    completedAt: completedAt ?? this.completedAt,
    challengeId: challengeId ?? this.challengeId,
    challengeCount: challengeCount ?? this.challengeCount,
  );
  HistoryData copyWithCompanion(HistoryCompanion data) {
    return HistoryData(
      id: data.id.present ? data.id.value : this.id,
      scheduledAt: data.scheduledAt.present ? data.scheduledAt.value : this.scheduledAt,
      completedAt: data.completedAt.present ? data.completedAt.value : this.completedAt,
      challengeId: data.challengeId.present ? data.challengeId.value : this.challengeId,
      challengeCount: data.challengeCount.present ? data.challengeCount.value : this.challengeCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryData(')
          ..write('id: $id, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('challengeId: $challengeId, ')
          ..write('challengeCount: $challengeCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scheduledAt, completedAt, challengeId, challengeCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryData &&
          other.id == this.id &&
          other.scheduledAt == this.scheduledAt &&
          other.completedAt == this.completedAt &&
          other.challengeId == this.challengeId &&
          other.challengeCount == this.challengeCount);
}

class HistoryCompanion extends UpdateCompanion<HistoryData> {
  final Value<int> id;
  final Value<DateTime> scheduledAt;
  final Value<DateTime> completedAt;
  final Value<int> challengeId;
  final Value<int> challengeCount;
  const HistoryCompanion({
    this.id = const Value.absent(),
    this.scheduledAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.challengeId = const Value.absent(),
    this.challengeCount = const Value.absent(),
  });
  HistoryCompanion.insert({
    this.id = const Value.absent(),
    required DateTime scheduledAt,
    required DateTime completedAt,
    required int challengeId,
    this.challengeCount = const Value.absent(),
  }) : scheduledAt = Value(scheduledAt),
       completedAt = Value(completedAt),
       challengeId = Value(challengeId);
  static Insertable<HistoryData> custom({
    Expression<int>? id,
    Expression<DateTime>? scheduledAt,
    Expression<DateTime>? completedAt,
    Expression<int>? challengeId,
    Expression<int>? challengeCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduledAt != null) 'scheduled_at': scheduledAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (challengeId != null) 'challenge_id': challengeId,
      if (challengeCount != null) 'challenge_count': challengeCount,
    });
  }

  HistoryCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? scheduledAt,
    Value<DateTime>? completedAt,
    Value<int>? challengeId,
    Value<int>? challengeCount,
  }) {
    return HistoryCompanion(
      id: id ?? this.id,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      completedAt: completedAt ?? this.completedAt,
      challengeId: challengeId ?? this.challengeId,
      challengeCount: challengeCount ?? this.challengeCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scheduledAt.present) {
      map['scheduled_at'] = Variable<DateTime>(scheduledAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (challengeId.present) {
      map['challenge_id'] = Variable<int>(challengeId.value);
    }
    if (challengeCount.present) {
      map['challenge_count'] = Variable<int>(challengeCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCompanion(')
          ..write('id: $id, ')
          ..write('scheduledAt: $scheduledAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('challengeId: $challengeId, ')
          ..write('challengeCount: $challengeCount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  late final $AlarmTable alarm = $AlarmTable(this);
  late final $HistoryTable history = $HistoryTable(this);
  late final UserSettingsDao userSettingsDao = UserSettingsDao(this as AppDatabase);
  late final AlarmDao alarmDao = AlarmDao(this as AppDatabase);
  late final HistoryDao historyDao = HistoryDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [userSettings, alarm, history];
}

typedef $$UserSettingsTableCreateCompanionBuilder = UserSettingsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> onboardingCompleted,
  Value<bool> enableSound,
  Value<bool> enableChallenge,
});
typedef $$UserSettingsTableUpdateCompanionBuilder = UserSettingsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> onboardingCompleted,
  Value<bool> enableSound,
  Value<bool> enableChallenge,
});

class $$UserSettingsTableFilterComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableSound =>
      $composableBuilder(column: $table.enableSound, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get enableChallenge => $composableBuilder(
    column: $table.enableChallenge,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableSound =>
      $composableBuilder(column: $table.enableSound, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enableChallenge => $composableBuilder(
    column: $table.enableChallenge,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted =>
      $composableBuilder(column: $table.onboardingCompleted, builder: (column) => column);

  GeneratedColumn<bool> get enableSound =>
      $composableBuilder(column: $table.enableSound, builder: (column) => column);

  GeneratedColumn<bool> get enableChallenge =>
      $composableBuilder(column: $table.enableChallenge, builder: (column) => column);
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (UserSetting, BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>),
          UserSetting,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<bool> enableSound = const Value.absent(),
                Value<bool> enableChallenge = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                name: name,
                onboardingCompleted: onboardingCompleted,
                enableSound: enableSound,
                enableChallenge: enableChallenge,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<bool> enableSound = const Value.absent(),
                Value<bool> enableChallenge = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                id: id,
                name: name,
                onboardingCompleted: onboardingCompleted,
                enableSound: enableSound,
                enableChallenge: enableChallenge,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserSettingsTable, UserSetting>(table),
                  BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (UserSetting, BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>),
      UserSetting,
      PrefetchHooks Function()
    >;
typedef $$AlarmTableCreateCompanionBuilder = AlarmCompanion Function({
  Value<int> id,
  Value<String> name,
  required int timeOfDay,
  Value<bool> isEnabled,
  Value<bool> isRandom,
  required int challengeId,
  Value<int> challengeCount,
  required List<int> repeatDays,
});
typedef $$AlarmTableUpdateCompanionBuilder = AlarmCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> timeOfDay,
  Value<bool> isEnabled,
  Value<bool> isRandom,
  Value<int> challengeId,
  Value<int> challengeCount,
  Value<List<int>> repeatDays,
});

class $$AlarmTableFilterComposer extends Composer<_$AppDatabase, $AlarmTable> {
  $$AlarmTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRandom =>
      $composableBuilder(column: $table.isRandom, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get challengeCount =>
      $composableBuilder(column: $table.challengeCount, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<int>, List<int>, String> get repeatDays => $composableBuilder(
    column: $table.repeatDays,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$AlarmTableOrderingComposer extends Composer<_$AppDatabase, $AlarmTable> {
  $$AlarmTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRandom =>
      $composableBuilder(column: $table.isRandom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get challengeCount => $composableBuilder(
    column: $table.challengeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatDays =>
      $composableBuilder(column: $table.repeatDays, builder: (column) => ColumnOrderings(column));
}

class $$AlarmTableAnnotationComposer extends Composer<_$AppDatabase, $AlarmTable> {
  $$AlarmTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get timeOfDay =>
      $composableBuilder(column: $table.timeOfDay, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isRandom =>
      $composableBuilder(column: $table.isRandom, builder: (column) => column);

  GeneratedColumn<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => column);

  GeneratedColumn<int> get challengeCount =>
      $composableBuilder(column: $table.challengeCount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<int>, String> get repeatDays =>
      $composableBuilder(column: $table.repeatDays, builder: (column) => column);
}

class $$AlarmTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlarmTable,
          AlarmData,
          $$AlarmTableFilterComposer,
          $$AlarmTableOrderingComposer,
          $$AlarmTableAnnotationComposer,
          $$AlarmTableCreateCompanionBuilder,
          $$AlarmTableUpdateCompanionBuilder,
          (AlarmData, BaseReferences<_$AppDatabase, $AlarmTable, AlarmData>),
          AlarmData,
          PrefetchHooks Function()
        > {
  $$AlarmTableTableManager(_$AppDatabase db, $AlarmTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AlarmTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AlarmTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AlarmTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> timeOfDay = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isRandom = const Value.absent(),
                Value<int> challengeId = const Value.absent(),
                Value<int> challengeCount = const Value.absent(),
                Value<List<int>> repeatDays = const Value.absent(),
              }) => AlarmCompanion(
                id: id,
                name: name,
                timeOfDay: timeOfDay,
                isEnabled: isEnabled,
                isRandom: isRandom,
                challengeId: challengeId,
                challengeCount: challengeCount,
                repeatDays: repeatDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                required int timeOfDay,
                Value<bool> isEnabled = const Value.absent(),
                Value<bool> isRandom = const Value.absent(),
                required int challengeId,
                Value<int> challengeCount = const Value.absent(),
                required List<int> repeatDays,
              }) => AlarmCompanion.insert(
                id: id,
                name: name,
                timeOfDay: timeOfDay,
                isEnabled: isEnabled,
                isRandom: isRandom,
                challengeId: challengeId,
                challengeCount: challengeCount,
                repeatDays: repeatDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlarmTable, AlarmData>(table),
                  BaseReferences<_$AppDatabase, $AlarmTable, AlarmData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlarmTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlarmTable,
      AlarmData,
      $$AlarmTableFilterComposer,
      $$AlarmTableOrderingComposer,
      $$AlarmTableAnnotationComposer,
      $$AlarmTableCreateCompanionBuilder,
      $$AlarmTableUpdateCompanionBuilder,
      (AlarmData, BaseReferences<_$AppDatabase, $AlarmTable, AlarmData>),
      AlarmData,
      PrefetchHooks Function()
    >;
typedef $$HistoryTableCreateCompanionBuilder = HistoryCompanion Function({
  Value<int> id,
  required DateTime scheduledAt,
  required DateTime completedAt,
  required int challengeId,
  Value<int> challengeCount,
});
typedef $$HistoryTableUpdateCompanionBuilder = HistoryCompanion Function({
  Value<int> id,
  Value<DateTime> scheduledAt,
  Value<DateTime> completedAt,
  Value<int> challengeId,
  Value<int> challengeCount,
});

class $$HistoryTableFilterComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get scheduledAt =>
      $composableBuilder(column: $table.scheduledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get challengeCount =>
      $composableBuilder(column: $table.challengeCount, builder: (column) => ColumnFilters(column));
}

class $$HistoryTableOrderingComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get scheduledAt =>
      $composableBuilder(column: $table.scheduledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get challengeCount => $composableBuilder(
    column: $table.challengeCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryTableAnnotationComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledAt =>
      $composableBuilder(column: $table.scheduledAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt =>
      $composableBuilder(column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<int> get challengeId =>
      $composableBuilder(column: $table.challengeId, builder: (column) => column);

  GeneratedColumn<int> get challengeCount =>
      $composableBuilder(column: $table.challengeCount, builder: (column) => column);
}

class $$HistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryTable,
          HistoryData,
          $$HistoryTableFilterComposer,
          $$HistoryTableOrderingComposer,
          $$HistoryTableAnnotationComposer,
          $$HistoryTableCreateCompanionBuilder,
          $$HistoryTableUpdateCompanionBuilder,
          (HistoryData, BaseReferences<_$AppDatabase, $HistoryTable, HistoryData>),
          HistoryData,
          PrefetchHooks Function()
        > {
  $$HistoryTableTableManager(_$AppDatabase db, $HistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> scheduledAt = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> challengeId = const Value.absent(),
                Value<int> challengeCount = const Value.absent(),
              }) => HistoryCompanion(
                id: id,
                scheduledAt: scheduledAt,
                completedAt: completedAt,
                challengeId: challengeId,
                challengeCount: challengeCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime scheduledAt,
                required DateTime completedAt,
                required int challengeId,
                Value<int> challengeCount = const Value.absent(),
              }) => HistoryCompanion.insert(
                id: id,
                scheduledAt: scheduledAt,
                completedAt: completedAt,
                challengeId: challengeId,
                challengeCount: challengeCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryTable, HistoryData>(table),
                  BaseReferences<_$AppDatabase, $HistoryTable, HistoryData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryTable,
      HistoryData,
      $$HistoryTableFilterComposer,
      $$HistoryTableOrderingComposer,
      $$HistoryTableAnnotationComposer,
      $$HistoryTableCreateCompanionBuilder,
      $$HistoryTableUpdateCompanionBuilder,
      (HistoryData, BaseReferences<_$AppDatabase, $HistoryTable, HistoryData>),
      HistoryData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
  $$AlarmTableTableManager get alarm => $$AlarmTableTableManager(_db, _db.alarm);
  $$HistoryTableTableManager get history => $$HistoryTableTableManager(_db, _db.history);
}
