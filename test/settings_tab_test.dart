import 'package:flutter_test/flutter_test.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/screens/main/settings_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

const _sound = 'HOOT alarm sound';
const _challenge = 'Enable challenge';

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'HOOT',
      packageName: 'hoot',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    ),
  );

  testWidgets('shows the saved settings', (tester) async {
    await _pumpSettingsTab(
      tester,
      _TestUserSettingsDao(name: 'Hoot', enableSound: false, enableChallenge: true),
    );

    expect(find.text('Your name'), findsOneWidget);
    expect(find.text('Hoot'), findsOneWidget);
    expect(_isOn(tester, _sound), isFalse);
    expect(find.text("Plays your phone's alarm"), findsOneWidget);
    expect(_isOn(tester, _challenge), isTrue);
    expect(find.text('Finish one to stop the alarm'), findsOneWidget);
  });

  testWidgets('invites the user to add a name when none is saved', (tester) async {
    await _pumpSettingsTab(tester, _TestUserSettingsDao());

    expect(find.text('Add your name'), findsOneWidget);
    expect(find.text('Your name'), findsNothing);
  });

  testWidgets('saves the hoot sound when its switch is tapped', (tester) async {
    final dao = _TestUserSettingsDao();
    final scheduler = _TestAlarmScheduler(dao);
    await _pumpSettingsTab(tester, dao, scheduler: scheduler);

    await tester.tap(_switchOf(_sound));
    await tester.pumpAndSettle();

    expect(dao.savedSounds, [false]);
    // The alarms update only after the setting is saved.
    expect(scheduler.savedBeforeUpdate, [1]);
    expect(dao.savedChallenges, isEmpty);
    expect(_isOn(tester, _sound), isFalse);
    expect(find.text("Plays your phone's alarm"), findsOneWidget);

    await tester.tap(_switchOf(_sound));
    await tester.pumpAndSettle();

    expect(dao.savedSounds, [false, true]);
    expect(find.text('Plays the HOOT alarm'), findsOneWidget);
  });

  testWidgets('saves the challenge when its row is tapped', (tester) async {
    final dao = _TestUserSettingsDao();
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text(_challenge));
    await tester.pumpAndSettle();

    expect(dao.savedChallenges, [false]);
    expect(dao.savedSounds, isEmpty);
    expect(_isOn(tester, _challenge), isFalse);
    expect(find.text('Stop ends the alarm right away'), findsOneWidget);
  });

  testWidgets('saves a trimmed name with the save button', (tester) async {
    final dao = _TestUserSettingsDao();
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Add your name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' Owly ');
    await tester.tap(find.byTooltip('Save name'));
    await tester.pumpAndSettle();

    expect(dao.savedNames, ['Owly']);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Owly'), findsOneWidget);
  });

  testWidgets('saves the name with the keyboard done button', (tester) async {
    final dao = _TestUserSettingsDao(name: 'Hoot');
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Hoot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Owly');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(dao.savedNames, ['Owly']);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('saves the name when tapping outside the field', (tester) async {
    final dao = _TestUserSettingsDao(name: 'Hoot');
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Hoot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Owly');
    await tester.tap(find.text('version 1.0.0'));
    await tester.pumpAndSettle();

    expect(dao.savedNames, ['Owly']);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('starts editing from the saved name and skips saving it unchanged', (tester) async {
    final dao = _TestUserSettingsDao(name: 'Hoot');
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Hoot'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Hoot');

    await tester.tap(find.byTooltip('Save name'));
    await tester.pumpAndSettle();

    expect(dao.savedNames, isEmpty);
    expect(find.text('Hoot'), findsOneWidget);
  });

  testWidgets('removes the name when it is cleared', (tester) async {
    final dao = _TestUserSettingsDao(name: 'Hoot');
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Hoot'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byTooltip('Save name'));
    await tester.pumpAndSettle();

    expect(dao.savedNames, ['']);
    expect(find.text('Add your name'), findsOneWidget);
  });

  testWidgets('limits the name to ten characters', (tester) async {
    final dao = _TestUserSettingsDao();
    await _pumpSettingsTab(tester, dao);

    await tester.tap(find.text('Add your name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'abcdefghijkl');
    await tester.tap(find.byTooltip('Save name'));
    await tester.pumpAndSettle();

    expect(dao.savedNames, ['abcdefghij']);
  });

  testWidgets('shows the privacy and about links and the version', (tester) async {
    await _pumpSettingsTab(tester, _TestUserSettingsDao());

    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('version 1.0.0'), findsOneWidget);
  });
}

Finder _switchOf(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(InkWell)).first,
  matching: find.byType(Switch),
);

bool _isOn(WidgetTester tester, String title) => tester.widget<Switch>(_switchOf(title)).value;

Future<void> _pumpSettingsTab(
  WidgetTester tester,
  _TestUserSettingsDao dao, {
  _TestAlarmScheduler? scheduler,
}) async {
  // Phone width, and tall enough to show every option without scrolling.
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(402, 1200);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: _TestAppDatabase(dao)),
        Provider<AlarmScheduler>.value(value: scheduler ?? _TestAlarmScheduler(dao)),
      ],
      child: const MaterialApp(home: Scaffold(body: SettingsTab())),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestAlarmScheduler extends Fake implements AlarmScheduler {
  _TestAlarmScheduler(this.dao);

  final _TestUserSettingsDao dao;

  // How many sound changes were saved at each update.
  final savedBeforeUpdate = <int>[];

  @override
  Future<void> updateSound() async => savedBeforeUpdate.add(dao.savedSounds.length);
}

class _TestAppDatabase extends Fake implements AppDatabase {
  _TestAppDatabase(this.userSettingsDao);

  @override
  final UserSettingsDao userSettingsDao;
}

class _TestUserSettingsDao extends Fake implements UserSettingsDao {
  _TestUserSettingsDao({String name = '', bool enableSound = true, bool enableChallenge = true})
    : settings = UserSetting(
        id: 1,
        name: name,
        onboardingCompleted: true,
        enableSound: enableSound,
        enableChallenge: enableChallenge,
      );

  final UserSetting settings;
  final savedNames = <String>[];
  final savedSounds = <bool>[];
  final savedChallenges = <bool>[];

  @override
  Future<UserSetting?> getSettings() async => settings;

  @override
  Future<void> setName(String name) async => savedNames.add(name);

  @override
  Future<void> setEnableSound(bool value) async => savedSounds.add(value);

  @override
  Future<void> setEnableChallenge(bool value) async => savedChallenges.add(value);
}
