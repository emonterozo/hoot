import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/widgets/alarm_form.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  group('AlarmForm', () {
    testWidgets('starts a new alarm at 7:00 AM today with the first challenge', (tester) async {
      final saved = await _pumpForm(tester);

      expect(find.text('New alarm'), findsOneWidget);
      expect(find.text('Delete alarm'), findsNothing);

      await tester.tap(find.text('Save alarm'));
      final entry = saved.single;
      expect(entry.name.value, '');
      expect(entry.timeOfDay.value, 7 * 60);
      expect(entry.repeatDays.value, [DateTime.now().weekday]);
      expect(entry.isEnabled.value, isTrue);
      expect(entry.isRandom.value, isFalse);
      expect(entry.challengeId.value, 1);
    });

    testWidgets('fills in the alarm being edited', (tester) async {
      final saved = await _pumpForm(tester, alarm: _alarm(), onDelete: () {});

      expect(find.text('Edit alarm'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Mon, Wed'), findsOneWidget);
      expect(find.text('Delete alarm'), findsOneWidget);

      await tester.tap(find.text('Save alarm'));
      final entry = saved.single;
      expect(entry.name.value, 'Work');
      expect(entry.timeOfDay.value, 18 * 60 + 30);
      expect(entry.repeatDays.value, [1, 3]);
      expect(entry.isRandom.value, isFalse);
      expect(entry.challengeId.value, 3);
    });

    testWidgets('switches an alarm on when it is saved', (tester) async {
      final saved = await _pumpForm(tester, alarm: _alarm().copyWith(isEnabled: false));

      await tester.tap(find.text('Save alarm'));

      expect(saved.single.isEnabled.value, isTrue);
    });

    testWidgets('saves the time picked on the wheels', (tester) async {
      final saved = await _pumpForm(tester);
      final wheels = find.byType(ListWheelScrollView);

      // One row is 48 px, so this moves each wheel from 7:00 AM to 8:01 PM.
      for (var i = 0; i < 3; i++) {
        await tester.drag(wheels.at(i), const Offset(0, -48));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Save alarm'));
      expect(saved.single.timeOfDay.value, 20 * 60 + 1);
    });

    testWidgets('adds and removes days, and saves them in order', (tester) async {
      final saved = await _pumpForm(tester, alarm: _alarm(repeatDays: [3]));
      expect(find.text('Every Wednesday'), findsOneWidget);

      for (final day in ['Fri', 'Mon', 'Wed']) {
        await tester.tap(find.text(day));
      }
      await tester.pump();
      expect(find.text('Mon, Fri'), findsOneWidget);

      await tester.tap(find.text('Save alarm'));
      expect(saved.single.repeatDays.value, [1, 5]);
    });

    for (final (repeatDays, label) in [
      (<int>[], 'Rings once'),
      ([1, 2, 3, 4, 5], 'Every weekday'),
      ([6, 7], 'Every weekend'),
      ([1, 2, 3, 4, 5, 6, 7], 'Every day'),
    ]) {
      testWidgets('describes $repeatDays as "$label"', (tester) async {
        await _pumpForm(tester, alarm: _alarm(repeatDays: repeatDays));

        expect(find.text(label), findsOneWidget);
      });
    }

    testWidgets('saves the chosen challenge and the trimmed name', (tester) async {
      final saved = await _pumpForm(tester);

      await tester.tap(find.text('Take\nsteps'));
      await tester.enterText(find.byType(TextField), '  Gym ');
      await tester.tap(find.text('Save alarm'));

      expect(saved.single.challengeId.value, 4);
      expect(saved.single.name.value, 'Gym');
    });

    testWidgets('ignores challenge taps while Surprise me is on', (tester) async {
      final saved = await _pumpForm(tester, alarm: _alarm());

      await tester.tap(find.text('Surprise me'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take\nsteps'), warnIfMissed: false);
      await tester.tap(find.text('Save alarm'));
      expect(saved.last.isRandom.value, isTrue);

      // The challenge picked before Surprise me comes back.
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save alarm'));
      expect(saved.last.isRandom.value, isFalse);
      expect(saved.last.challengeId.value, 3);
    });

    testWidgets('deletes only after a second tap', (tester) async {
      var deleted = 0;
      await _pumpForm(tester, alarm: _alarm(), onDelete: () => deleted++);

      await tester.tap(find.text('Delete alarm'));
      await tester.pump();
      expect(deleted, 0);

      await tester.tap(find.text('Tap again to delete'));
      await tester.pump();
      expect(deleted, 1);
    });
  });

  group('showAlarmForm', () {
    testWidgets('adds and schedules a new alarm', (tester) async {
      final app = await _openSheet(tester);

      await tester.tap(find.text('Take\nsteps'));
      await tester.tap(find.text('Save alarm'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmForm), findsNothing);
      expect(app.log, ['add', 'sync 7']);
      expect(app.saved!.challengeId.value, 4);
      _expectCountInRange(app.saved!);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('picks a real challenge for Surprise me', (tester) async {
      // The pick is random, so try enough times to catch a bad one.
      for (var i = 0; i < 30; i++) {
        final app = await _openSheet(tester);

        await tester.tap(find.text('Surprise me'));
        await tester.tap(find.text('Save alarm'));
        await tester.pumpAndSettle();

        expect(app.saved!.isRandom.value, isTrue);
        expect(app.saved!.challengeId.value, isIn([1, 2, 3, 4]));
        _expectCountInRange(app.saved!);
      }
    });

    testWidgets('updates and reschedules an edited alarm', (tester) async {
      final app = await _openSheet(tester, alarm: _alarm());

      await tester.enterText(find.byType(TextField), 'Gym');
      await tester.tap(find.text('Save alarm'));
      await tester.pumpAndSettle();

      expect(app.log, ['update 2', 'sync 2']);
      expect(app.saved!.name, const Value('Gym'));
    });

    testWidgets('warns when the alarm may not ring', (tester) async {
      await _openSheet(tester, willRing: false);

      await tester.tap(find.text('Save alarm'));
      await tester.pumpAndSettle();

      expect(find.textContaining('this alarm may not ring'), findsOneWidget);
    });

    testWidgets('deletes an alarm before syncing it', (tester) async {
      final app = await _openSheet(tester, alarm: _alarm());

      await tester.tap(find.text('Delete alarm'));
      await tester.pump();
      await tester.tap(find.text('Tap again to delete'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmForm), findsNothing);
      expect(app.log, ['delete 2', 'sync 2']);
    });

    testWidgets('closes without saving', (tester) async {
      final app = await _openSheet(tester);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      expect(find.byType(AlarmForm), findsNothing);
      expect(app.log, isEmpty);
    });
  });
}

void _expectCountInRange(AlarmCompanion entry) {
  final challenge = challenges[entry.challengeId.value]!;
  expect(entry.challengeCount.value, inInclusiveRange(challenge.min, challenge.max));
}

// Phone width, and tall enough to show the whole form.
void _usePhone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 1200);
  addTearDown(tester.view.reset);
}

// Returns the list that every save is added to.
Future<List<AlarmCompanion>> _pumpForm(
  WidgetTester tester, {
  AlarmData? alarm,
  VoidCallback? onDelete,
}) async {
  _usePhone(tester);
  final saved = <AlarmCompanion>[];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AlarmForm(alarm: alarm, onSave: saved.add, onDelete: onDelete),
      ),
    ),
  );
  return saved;
}

Future<_TestApp> _openSheet(WidgetTester tester, {AlarmData? alarm, bool willRing = true}) async {
  _usePhone(tester);
  final app = _TestApp(willRing);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: _TestAppDatabase(_TestAlarmDao(app))),
        Provider<AlarmScheduler>.value(value: _TestAlarmScheduler(app)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAlarmForm(context, alarm: alarm),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return app;
}

AlarmData _alarm({List<int> repeatDays = const [1, 3]}) => AlarmData(
  id: 2,
  name: 'Work',
  timeOfDay: 18 * 60 + 30,
  isEnabled: true,
  isRandom: false,
  challengeId: 3,
  challengeCount: 10,
  repeatDays: repeatDays,
);

// What the fakes below were asked to do, in order.
class _TestApp {
  _TestApp(this.willRing);

  final bool willRing;
  final log = <String>[];
  AlarmCompanion? saved;
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.alarmDao);

  @override
  final AlarmDao alarmDao;
}

class _TestAlarmDao extends Fake implements AlarmDao {
  _TestAlarmDao(this.app);

  final _TestApp app;

  @override
  Future<int> addAlarm(AlarmCompanion entry) async {
    app.log.add('add');
    app.saved = entry;
    return 7;
  }

  @override
  Future<void> updateAlarm(int id, AlarmCompanion changes) async {
    app.log.add('update $id');
    app.saved = changes;
  }

  @override
  Future<void> deleteAlarm(int id) async => app.log.add('delete $id');
}

class _TestAlarmScheduler extends Fake implements AlarmScheduler {
  _TestAlarmScheduler(this.app);

  final _TestApp app;

  @override
  Future<bool> sync(int alarmId) async {
    app.log.add('sync $alarmId');
    return app.willRing;
  }
}
