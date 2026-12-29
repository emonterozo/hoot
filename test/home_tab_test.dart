import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/history_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/main/home_tab.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:hoot/widgets/history_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows a loading indicator until the history arrives', (tester) async {
    final history = StreamController<List<HistoryData>>();
    addTearDown(history.close);
    await _pumpHomeTab(tester, history: history.stream);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Latest history'), findsNothing);

    history.add([]);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Latest history'), findsOneWidget);
  });

  testWidgets('greets the user by name', (tester) async {
    await _pumpHomeTab(tester, name: 'Hoot');
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'^Good (morning|afternoon|evening),$')), findsOneWidget);
    expect(find.text('Hoot!'), findsOneWidget);
  });

  testWidgets('greets without a name when none is saved', (tester) async {
    await _pumpHomeTab(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'^Good\n(morning|afternoon|evening)!$')), findsOneWidget);
  });

  testWidgets('shows the empty state when there is no history', (tester) async {
    await _pumpHomeTab(tester);
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('No wake-ups yet'), findsOneWidget);
    expect(find.byType(HistoryCard), findsNothing);
    expect(find.text('See All'), findsNothing);
  });

  testWidgets('shows the details of a wake-up', (tester) async {
    await _pumpHomeTab(
      tester,
      history: Stream.value([
        _record(
          scheduledAt: DateTime(2026, 1, 5, 6, 30),
          took: const Duration(minutes: 3, seconds: 12),
          challengeId: 3,
          challengeCount: 20,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mon, Jan 5'), findsOneWidget);
    expect(find.text('6:30 AM · Shake phone'), findsOneWidget);
    expect(find.text('3m 12s'), findsOneWidget);
    expect(find.text('On time'), findsOneWidget);
    expect(find.text('See All'), findsOneWidget);
    expect(find.byType(EmptyState), findsNothing);
  });

  testWidgets('labels each wake-up by how long it took', (tester) async {
    await _pumpHomeTab(
      tester,
      history: Stream.value([
        _record(took: const Duration(minutes: 5)),
        _record(took: const Duration(minutes: 5, seconds: 1)),
        _record(took: const Duration(minutes: 30)),
      ]),
    );
    await tester.pumpAndSettle();

    final cards = tester.widgetList<HistoryCard>(find.byType(HistoryCard));
    expect(cards.map((card) => card.status), [
      HistoryStatus.onTime,
      HistoryStatus.slow,
      HistoryStatus.dismissed,
    ]);
  });

  testWidgets('shows only the first five wake-ups', (tester) async {
    await _pumpHomeTab(
      tester,
      history: Stream.value([
        for (var day = 7; day >= 1; day--) _record(scheduledAt: DateTime(2026, 1, day, 6, 30)),
      ]),
    );
    await tester.pumpAndSettle();

    final cards = tester.widgetList<HistoryCard>(find.byType(HistoryCard));
    expect(cards.map((card) => card.date), [
      'Wed, Jan 7',
      'Tue, Jan 6',
      'Mon, Jan 5',
      'Sun, Jan 4',
      'Sat, Jan 3',
    ]);
  });

  testWidgets('calls onSeeAll when See All is tapped', (tester) async {
    var taps = 0;
    await _pumpHomeTab(tester, history: Stream.value([_record()]), onSeeAll: () => taps++);
    await tester.pumpAndSettle();

    await tester.tap(find.text('See All'));

    expect(taps, 1);
  });

  testWidgets('passes the history to the weekly graph', (tester) async {
    await _pumpHomeTab(
      tester,
      history: Stream.value([
        _record(
          scheduledAt: DateUtils.dateOnly(DateTime.now()),
          took: const Duration(minutes: 3, seconds: 12),
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('3m 12s avg'), findsOneWidget);
  });
}

Future<void> _pumpHomeTab(
  WidgetTester tester, {
  String name = '',
  Stream<List<HistoryData>>? history,
  VoidCallback? onSeeAll,
}) async {
  // Phone width, and tall enough for the list to build every card.
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 1600);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    Provider<AppDatabase>.value(
      value: _TestAppDatabase(
        _TestUserSettingsDao(
          UserSetting(
            id: 1,
            name: name,
            onboardingCompleted: true,
            enableSound: true,
            enableChallenge: true,
          ),
        ),
        _TestHistoryDao(history ?? Stream.value([])),
      ),
      child: MaterialApp(
        home: Scaffold(body: HomeTab(onSeeAll: onSeeAll ?? () {})),
      ),
    ),
  );
}

HistoryData _record({
  DateTime? scheduledAt,
  Duration took = const Duration(minutes: 2),
  int challengeId = 1,
  int challengeCount = 1,
}) {
  final start = scheduledAt ?? DateTime(2026, 1, 5, 6, 30);
  return HistoryData(
    id: 1,
    scheduledAt: start,
    completedAt: start.add(took),
    challengeId: challengeId,
    challengeCount: challengeCount,
  );
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.userSettingsDao, this.historyDao);

  @override
  final UserSettingsDao userSettingsDao;

  @override
  final HistoryDao historyDao;
}

class _TestUserSettingsDao extends Fake implements UserSettingsDao {
  _TestUserSettingsDao(this.settings);

  final UserSetting settings;

  @override
  Stream<UserSetting?> watchSettings() => Stream.value(settings);
}

class _TestHistoryDao extends Fake implements HistoryDao {
  _TestHistoryDao(this.records);

  final Stream<List<HistoryData>> records;

  @override
  Stream<List<HistoryData>> watchHistory({int? limit}) => records;
}
