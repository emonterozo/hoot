import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/intro_flow.dart';
import 'package:hoot/screens/splash_welcome.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/smooth_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isOnboardingCompleted = false;

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final database = context.read<AppDatabase>();

    final settings = await database.userSettingsDao.getSettings();

    if (!mounted) return;

    setState(() {
      _isOnboardingCompleted = settings?.onboardingCompleted ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HOOT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Brand.purple500,
          onPrimary: Brand.white,
          surface: Brand.white,
          onSurface: Brand.purple900,
          error: Brand.red600,
          onError: Brand.white,
        ),
        scaffoldBackgroundColor: Brand.white,
        fontFamily: HootText.bodyFont,
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Brand.purple500,
          selectionColor: Brand.purple200,
          selectionHandleColor: Brand.purple500,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: Brand.purple900,
          contentTextStyle: HootText.bodyMD.on(Brand.white),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: _isOnboardingCompleted
          ? Builder(
              builder: (context) {
                return SplashWelcome(
                  onSplashDone: () {
                    Navigator.of(context).pushReplacement(
                      SmoothRoute(
                        reduceMotion: MediaQuery.disableAnimationsOf(context),
                        builder: (_) => const HomeScreen(),
                      ),
                    );
                  },
                );
              },
            )
          : IntroFlow(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [Text('Hello')]),
        ),
      ),
    );
  }
}
