import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/app.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/intro_flow.dart';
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
      name: '',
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

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.userSettingsDao);

  @override
  final UserSettingsDao userSettingsDao;
}

class _TestUserSettingsDao extends Fake implements UserSettingsDao {
  _TestUserSettingsDao(this.settings);

  final UserSetting? settings;

  @override
  Future<UserSetting?> getSettings() async => settings;
}
