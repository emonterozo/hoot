import 'package:alarm/alarm.dart' as phone;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/widgets/alarm_card.dart';
import 'package:hoot/widgets/alarm_form.dart';
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // A Monday.
  final now = DateTime(2026, 1, 5, 6, 30);

  test('rings today, or tomorrow once the time has passed', () {
    expect(nextRingOn(0, 7 * 60, now), DateTime(2026, 1, 5, 7));
    expect(nextRingOn(0, 6 * 60, now), DateTime(2026, 1, 6, 6));
    expect(nextRing([_alarm(timeOfDay: 7 * 60)], now), DateTime(2026, 1, 5, 7));
    expect(nextRing([_alarm(timeOfDay: 6 * 60)], now), DateTime(2026, 1, 6, 6));
  });

  test('still waits for the right day when the alarm repeats', () {
    expect(nextRingOn(1, 7 * 60, now), DateTime(2026, 1, 5, 7));
    expect(nextRingOn(1, 6 * 60, now), DateTime(2026, 1, 12, 6));
    expect(nextRingOn(7, 7 * 60, now), DateTime(2026, 1, 11, 7));
  });

  testWidgets('can be saved from the form', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 1200);
    addTearDown(tester.view.reset);
    AlarmCompanion? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AlarmForm(
            alarm: _alarm(repeatDays: [1]),
            onSave: (entry) => saved = entry,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mon'));
    await tester.pump();
    expect(find.text('Rings once'), findsOneWidget);

    await tester.tap(find.text('Save alarm'));
    expect(saved?.repeatDays.value, isEmpty);
  });

  testWidgets('says Once on its card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AlarmCard(
          timeOfDay: 7 * 60,
          repeatDays: const [],
          name: 'Flight',
          challengeId: 1,
          challenge: 'Solve math',
          isEnabled: true,
          onChanged: (_) {},
        ),
      ),
    );

    expect(find.text('Once · Flight'), findsOneWidget);
  });

  group('scheduler', () {
    var phoneRefuses = false;

    setUp(() {
      final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
      SharedPreferences.setMockInitialValues({});
      phoneRefuses = false;
      for (final method in ['setAlarm', 'stopAlarm']) {
        messenger.setMockMessageHandler(
          'dev.flutter.pigeon.alarm.AlarmApi.$method',
          (_) async => const StandardMessageCodec().encodeMessage(
            phoneRefuses ? ['refused', 'No permission', null] : [null],
          ),
        );
      }
      messenger.setMockMessageHandler(
        'dev.flutter.pigeon.alarm.AlarmApi.isRinging',
        (_) async => const StandardMessageCodec().encodeMessage([false]),
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/permissions/methods'),
        (call) async => call.method == 'requestPermissions'
            ? {for (final permission in call.arguments as List) permission: 1}
            : 1,
      );
    });

    Future<List<int>> phoneIds() async => [for (final a in await phone.Alarm.getAlarms()) a.id];

    test('sets one phone alarm, and switches off once beaten', () async {
      final dao = _TestAlarmDao([_alarm()]);
      final scheduler = AlarmScheduler(dao, _TestUserSettingsDao());

      await scheduler.sync(1);
      expect(await phoneIds(), [10]);
      expect(dao.alarms[1]!.isEnabled, isTrue);

      await scheduler.complete(1);
      expect(await phoneIds(), isEmpty);
      expect(dao.alarms[1]!.isEnabled, isFalse);
    });

    test('switches off when the phone refuses it', () async {
      phoneRefuses = true;
      final dao = _TestAlarmDao([
        _alarm(),
        _alarm(id: 2, repeatDays: [1]),
      ]);
      final scheduler = AlarmScheduler(dao, _TestUserSettingsDao());

      expect(await scheduler.sync(1), isFalse);
      expect(await scheduler.sync(2), isFalse);

      expect(dao.alarms[1]!.isEnabled, isFalse);
      expect(dao.alarms[2]!.isEnabled, isTrue);
    });

    test('plays the chosen sound, and switches the alarms already set', () async {
      final settings = _TestUserSettingsDao();
      final scheduler = AlarmScheduler(_TestAlarmDao([_alarm()]), settings);

      await scheduler.sync(1);
      final before = (await phone.Alarm.getAlarms()).single;
      expect(before.assetAudioPath, isNotNull);
      // Fails if the sound isn't bundled with the app.
      await rootBundle.load(before.assetAudioPath!);

      settings.enableSound = false;
      await scheduler.updateSound();
      final after = (await phone.Alarm.getAlarms()).single;
      expect(after.assetAudioPath, isNull);
      expect(after.dateTime, before.dateTime);
    });

    test('keeps a repeating alarm on after it is beaten', () async {
      final dao = _TestAlarmDao([
        _alarm(repeatDays: [1, 3]),
      ]);

      await AlarmScheduler(dao, _TestUserSettingsDao()).complete(1);

      expect(await phoneIds(), unorderedEquals([11, 13]));
      expect(dao.alarms[1]!.isEnabled, isTrue);
    });

    test('on launch, keeps a waiting alarm and switches off one that has rung', () async {
      final dao = _TestAlarmDao([_alarm(), _alarm(id: 2)]);
      final scheduler = AlarmScheduler(dao, _TestUserSettingsDao());
      await scheduler.sync(1);

      await scheduler.syncAll();

      expect(await phoneIds(), [10]);
      expect(dao.alarms[1]!.isEnabled, isTrue);
      expect(dao.alarms[2]!.isEnabled, isFalse);
    });
  });
}

AlarmData _alarm({int id = 1, int timeOfDay = 7 * 60, List<int> repeatDays = const []}) =>
    AlarmData(
      id: id,
      name: '',
      timeOfDay: timeOfDay,
      isEnabled: true,
      isRandom: false,
      challengeId: 1,
      challengeCount: 3,
      repeatDays: repeatDays,
    );

class _TestUserSettingsDao extends Fake implements UserSettingsDao {
  var enableSound = true;

  @override
  Future<UserSetting?> getSettings() async => UserSetting(
    id: 1,
    name: '',
    onboardingCompleted: true,
    enableSound: enableSound,
    enableChallenge: true,
  );
}

class _TestAlarmDao extends Fake implements AlarmDao {
  _TestAlarmDao(List<AlarmData> alarms) : alarms = {for (final a in alarms) a.id: a};

  final Map<int, AlarmData> alarms;

  @override
  Future<AlarmData?> getAlarm(int id) async => alarms[id];

  @override
  Stream<List<AlarmData>> watchAlarms({int? limit}) => Stream.value(alarms.values.toList());

  @override
  Future<void> setIsEnabled(int id, bool value) async =>
      alarms[id] = alarms[id]!.copyWith(isEnabled: value);
}
