import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/app.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/daos/history_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/intro_flow.dart';
import 'package:hoot/screens/main/home_tab.dart';
import 'package:hoot/screens/splash_welcome.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows onboarding when onboarding is incomplete', (tester) async {
    await tester.pumpWidget(
      Provider<AppDatabase>.value(
        value: _TestAppDatabase(_TestUserSettingsDao(null)),
        child: const MyApp(),
      ),
    );

    await tester.pump();

    expect(find.byType(IntroFlow), findsOneWidget);
  });

  testWidgets('shows the home screen after a completed onboarding splash', (tester) async {
    final settings = UserSetting(
      id: 1,
      name: 'Hoot',
      onboardingCompleted: true,
      enableVibration: false,
    );
    await tester.pumpWidget(
      Provider<AppDatabase>.value(
        value: _TestAppDatabase(_TestUserSettingsDao(settings)),
        child: const MyApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(SplashWelcome), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.byType(HomeTab), findsOneWidget);
    expect(find.textContaining(RegExp('^Good (morning|afternoon|evening),')), findsOneWidget);
    expect(find.text('Hoot!'), findsOneWidget);
  });
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.userSettingsDao);

  @override
  final UserSettingsDao userSettingsDao;

  @override
  final HistoryDao historyDao = _TestHistoryDao();

  @override
  final AlarmDao alarmDao = _TestAlarmDao();
}

class _TestUserSettingsDao extends Fake implements UserSettingsDao {
  _TestUserSettingsDao(this.settings);

  final UserSetting? settings;

  @override
  Future<UserSetting?> getSettings() async => settings;

  @override
  Stream<UserSetting?> watchSettings() => Stream.value(settings);
}

class _TestHistoryDao extends Fake implements HistoryDao {
  @override
  Stream<List<HistoryData>> watchHistory({int? limit}) => Stream.value([]);
}

class _TestAlarmDao extends Fake implements AlarmDao {
  @override
  Stream<List<AlarmData>> watchHistory({int? limit}) => Stream.value([]);
}
