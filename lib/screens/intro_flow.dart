import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/screens/main/main_screen.dart';
import 'package:hoot/widgets/smooth_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'onboarding_page.dart';
import 'splash_welcome.dart';

class IntroFlow extends StatefulWidget {
  const IntroFlow({super.key});

  @override
  State<IntroFlow> createState() => _IntroFlowState();
}

class _IntroFlowState extends State<IntroFlow> {
  final _pages = PageController();
  bool _welcomed = false;
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) => MediaQuery.disableAnimationsOf(context)
      ? _pages.jumpToPage(page)
      : _pages.animateToPage(
          page,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );

  Future<void> _finishOnboarding() async {
    final database = context.read<AppDatabase>();

    await database.userSettingsDao.setOnboardingCompleted(true);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      SmoothRoute(
        reduceMotion: MediaQuery.disableAnimationsOf(context),
        builder: (_) => const MainScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _go(_page - 1);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: PageView(
          controller: _pages,
          physics: _welcomed ? null : const NeverScrollableScrollPhysics(),
          onPageChanged: (page) => setState(() => _page = page),
          children: [
            _SmoothPage(
              controller: _pages,
              index: 0,
              child: SplashWelcome(
                onWelcome: () => setState(() => _welcomed = true),
                onGetStarted: () => _go(1),
              ),
            ),
            for (final (i, step) in OnboardingStep.values.indexed)
              _SmoothPage(
                controller: _pages,
                index: i + 1,
                child: OnboardingPage(
                  step: step,
                  onBack: () => _go(i),
                  onSkip: step.isLast ? null : _finishOnboarding,
                  onNext: step.isLast ? _finishOnboarding : () => _go(i + 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SmoothPage extends StatelessWidget {
  const _SmoothPage({required this.controller, required this.index, required this.child});

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final page = controller.hasClients && controller.position.haveDimensions
            ? controller.page!
            : controller.initialPage.toDouble();

        // 0 when the page is centred, 1 when it is fully off screen.
        final distance = reduceMotion ? 0.0 : (index - page).abs().clamp(0.0, 1.0);

        return Opacity(
          opacity: 1 - distance,
          child: Transform.scale(scale: 1 - 0.06 * distance, child: child),
        );
      },
    );
  }
}
