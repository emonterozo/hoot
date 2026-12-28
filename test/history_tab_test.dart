import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/history_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/main/history_tab.dart';
import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:hoot/widgets/history_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows the empty state when there is no history', (tester) async {
    await _pumpHistoryTab(tester, count: 0);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byType(HistoryCard), findsNothing);
    expect(_headerOwl(tester), HootArt.owlAsleep);
  });

  testWidgets('loads only the first page until the user scrolls', (tester) async {
    final dao = await _pumpHistoryTab(tester, count: 45);

    expect(find.byType(HistoryCard), findsWidgets);
    expect(dao.limits, [20]);
    expect(_headerOwl(tester), HootArt.owlOneEyeOpen);
  });

  testWidgets('loads a page at each scroll end until none are left', (tester) async {
    final dao = await _pumpHistoryTab(tester, count: 45);
    final position = tester.state<ScrollableState>(find.byType(Scrollable)).position;

    for (final limits in [
      [20, 40],
      [20, 40, 60],
      [20, 40, 60],
    ]) {
      final offset = position.maxScrollExtent;
      position.jumpTo(offset);
      await tester.pump();
      // The list keeps its place while the next page loads.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pumpAndSettle();
      // Row heights vary, so the end is an estimate and the list can settle back a little.
      expect(position.pixels, closeTo(offset, position.viewportDimension));
      expect(dao.limits, limits);
    }

    // The oldest of the 45 records is the last card.
    expect(find.textContaining('Solve math 45 problems'), findsOneWidget);
  });
}

HootArt _headerOwl(WidgetTester tester) => tester.widget<TabHeader>(find.byType(TabHeader)).owl;

Future<_TestHistoryDao> _pumpHistoryTab(WidgetTester tester, {required int count}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);

  final dao = _TestHistoryDao([
    for (var i = 1; i <= count; i++)
      HistoryData(
        id: i,
        scheduledAt: DateTime(2026, 6, 30 - i, 6, 30),
        completedAt: DateTime(2026, 6, 30 - i, 6, 32),
        challengeId: 1,
        challengeCount: i,
      ),
  ]);
  await tester.pumpWidget(
    Provider<AppDatabase>.value(
      value: _TestAppDatabase(dao),
      child: const MaterialApp(home: Scaffold(body: HistoryTab())),
    ),
  );
  await tester.pumpAndSettle();
  return dao;
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.historyDao);

  @override
  final HistoryDao historyDao;
}

class _TestHistoryDao extends Fake implements HistoryDao {
  _TestHistoryDao(this.records);

  final List<HistoryData> records;
  final limits = <int?>[];

  @override
  Stream<List<HistoryData>> watchHistory({int? limit}) {
    limits.add(limit);
    return Stream.value(records.take(limit ?? records.length).toList());
  }
}
