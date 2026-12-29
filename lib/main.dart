import 'package:flutter/services.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final scheduler = AlarmScheduler(database.alarmDao, database.userSettingsDao);
  await scheduler.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    MultiProvider(
      providers: [
        Provider<AppDatabase>(create: (_) => database, dispose: (_, db) => db.close()),
        Provider<AlarmScheduler>.value(value: scheduler),
      ],
      child: const MyApp(),
    ),
  );
}
