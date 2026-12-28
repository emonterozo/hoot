import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/screens/main/alarm_tab.dart';
import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/add_button.dart';
import 'package:hoot/widgets/alarm_card.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows a loading indicator until the alarms arrive', (tester) async {
    final alarms = StreamController<List<AlarmData>>();
    addTearDown(alarms.close);
    await _pumpAlarmTab(tester, _TestAlarmDao([], stream: alarms.stream));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(EmptyState), findsNothing);

    alarms.add([]);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(EmptyState), findsOneWidget);
  });

  testWidgets('shows the empty state when there are no alarms', (tester) async {
    await _pumpAlarmTab(tester, _TestAlarmDao([]));
    await tester.pumpAndSettle();

    expect(find.text('No alarms yet'), findsOneWidget);
    expect(find.byType(AlarmCard), findsNothing);
    expect(find.byType(AddButton), findsOneWidget);
    expect(_header(tester).subtitle, "No alarms on. HOOT's napping.");
    expect(_header(tester).owl, HootArt.owlAsleep);
  });

  testWidgets('shows the details of an alarm', (tester) async {
    await _pumpAlarmTab(
      tester,
      _TestAlarmDao([
        _alarm(name: 'Work', timeOfDay: 6 * 60 + 30, challengeId: 3, repeatDays: [1, 2, 3, 4, 5]),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('6:30 AM'), findsOneWidget);
    expect(find.text('Weekdays · Work'), findsOneWidget);
    expect(find.text('Shake phone'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.byType(EmptyState), findsNothing);
    expect(find.byType(AddButton), findsOneWidget);
  });

  testWidgets('shows a random alarm without naming a challenge', (tester) async {
    await _pumpAlarmTab(tester, _TestAlarmDao([_alarm(isRandom: true)]));
    await tester.pumpAndSettle();

    expect(find.text('Random challenge'), findsOneWidget);
    expect(find.text('Solve math'), findsNothing);
  });

  testWidgets('counts down to the next ring when an alarm is on', (tester) async {
    // Hours away from now, so the countdown can't run out during the test.
    final timeOfDay = (DateTime.now().hour + 12) % 24 * 60;
    await _pumpAlarmTab(tester, _TestAlarmDao([_alarm(timeOfDay: timeOfDay)]));
    await tester.pumpAndSettle();

    expect(_header(tester).subtitle, startsWith('Next rings in '));
    expect(_header(tester).owl, HootArt.owlOneEyeOpen);
  });

  testWidgets('naps when every alarm is off', (tester) async {
    await _pumpAlarmTab(tester, _TestAlarmDao([_alarm(isEnabled: false)]));
    await tester.pumpAndSettle();

    expect(find.byType(AlarmCard), findsOneWidget);
    expect(_header(tester).subtitle, "No alarms on. HOOT's napping.");
    expect(_header(tester).owl, HootArt.owlAsleep);
  });

  testWidgets('saves and reschedules the alarm whose switch was tapped', (tester) async {
    final dao = _TestAlarmDao([_alarm(id: 1), _alarm(id: 2, isEnabled: false)]);
    final scheduler = _TestAlarmScheduler(dao);
    await _pumpAlarmTab(tester, dao, scheduler: scheduler);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.tap(find.byType(Switch).last);
    await tester.pump();

    expect(dao.saved, [(1, false), (2, true)]);
    // The scheduler reads the alarm back, so each save must come first.
    expect(scheduler.synced, [(1, false), (2, true)]);
  });

  testWidgets('loads a page at each scroll end until none are left', (tester) async {
    final dao = _TestAlarmDao([for (var i = 1; i <= 45; i++) _alarm(id: i, name: 'Alarm $i')]);
    await _pumpAlarmTab(tester, dao);
    await tester.pumpAndSettle();
    expect(dao.limits, [20]);

    final position = tester.state<ScrollableState>(find.byType(Scrollable)).position;
    for (final limits in [
      [20, 40],
      [20, 40, 60],
      [20, 40, 60],
    ]) {
      final offset = position.maxScrollExtent;
      position.jumpTo(offset);
      await tester.pumpAndSettle();

      expect(dao.limits, limits);
      // The list keeps its place, give or take the estimated extent.
      expect(position.pixels, closeTo(offset, position.viewportDimension));
    }

    expect(find.text('Every day · Alarm 45'), findsOneWidget);
  });
}

TabHeader _header(WidgetTester tester) => tester.widget(find.byType(TabHeader));

Future<void> _pumpAlarmTab(
  WidgetTester tester,
  _TestAlarmDao dao, {
  AlarmScheduler? scheduler,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: _TestAppDatabase(dao)),
        Provider<AlarmScheduler>.value(value: scheduler ?? _TestAlarmScheduler(dao)),
      ],
      child: const MaterialApp(home: Scaffold(body: AlarmTab())),
    ),
  );
}

AlarmData _alarm({
  int id = 1,
  String name = '',
  int timeOfDay = 6 * 60,
  bool isEnabled = true,
  bool isRandom = false,
  int challengeId = 1,
  List<int> repeatDays = const [1, 2, 3, 4, 5, 6, 7],
}) => AlarmData(
  id: id,
  name: name,
  timeOfDay: timeOfDay,
  isEnabled: isEnabled,
  isRandom: isRandom,
  challengeId: challengeId,
  challengeCount: 1,
  repeatDays: repeatDays,
);

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.alarmDao);

  @override
  final AlarmDao alarmDao;
}

class _TestAlarmDao extends Fake implements AlarmDao {
  _TestAlarmDao(this.records, {this.stream});

  final List<AlarmData> records;

  /// Replaces [records] when a test controls when the alarms arrive.
  final Stream<List<AlarmData>>? stream;

  final limits = <int?>[];
  final saved = <(int, bool)>[];

  @override
  Stream<List<AlarmData>> watchAlarms({int? limit}) {
    limits.add(limit);
    return stream ?? Stream.value(records.take(limit ?? records.length).toList());
  }

  @override
  Future<void> setIsEnabled(int id, bool value) async => saved.add((id, value));
}

class _TestAlarmScheduler extends Fake implements AlarmScheduler {
  _TestAlarmScheduler(this.dao);

  final _TestAlarmDao dao;

  /// The saved switch of each alarm at the moment it was synced.
  final synced = <(int, bool)>[];

  @override
  Future<bool> sync(int alarmId) async {
    synced.add(dao.saved.lastWhere((saved) => saved.$1 == alarmId));
    return true;
  }
}
