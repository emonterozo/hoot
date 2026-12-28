import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/app.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/daos/history_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/intro/intro_flow.dart';
import 'package:hoot/screens/intro/onboarding_page.dart';
import 'package:hoot/screens/intro/splash_welcome.dart';
import 'package:hoot/screens/main/home_tab.dart';
import 'package:provider/provider.dart';

void main() {
  // The test font is wider than the app's, which overflows the onboarding art.
  setUpAll(() async {
    for (final family in ['Gabarito', 'Figtree']) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load();
    }
  });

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

  testWidgets('crossfades in place from welcome to the last onboarding page', (tester) async {
    await tester.pumpWidget(
      Provider<AppDatabase>.value(
        value: _TestAppDatabase(_TestUserSettingsDao(null)),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Get Started'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.getTopLeft(find.byType(SplashWelcome)).dx, moreOrLessEquals(0, epsilon: 0.01));
    expect(
      tester.getTopLeft(find.byType(OnboardingPage).first).dx,
      moreOrLessEquals(0, epsilon: 0.01),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wake That Brain!').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Next').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Get Up and Move!').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Next').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Keep Your Streak Alive!').hitTestable(), findsOneWidget);

    await tester.tap(find.byTooltip('Back').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Get Up and Move!').hitTestable(), findsOneWidget);
  });

  testWidgets('shows the home screen after a completed onboarding splash', (tester) async {
    final settings = UserSetting(
      id: 1,
      name: 'Hoot',
      onboardingCompleted: true,
      enableSound: true,
      enableChallenge: true,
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
  Stream<List<AlarmData>> watchAlarms({int? limit}) => Stream.value([]);
}
