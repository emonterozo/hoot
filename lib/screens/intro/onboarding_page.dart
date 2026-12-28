import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../theme/type.dart';
import '../../widgets/art.dart';
import '../../widgets/buttons.dart';
import 'splash_welcome.dart';

enum OnboardingStep {
  brain(
    'Wake That Brain!',
    'No more mindless snoozing! Solve quick, everyday challenges to prove '
        "you're awake. Get it wrong? HOOT isn't giving up just yet!",
  ),
  move(
    'Get Up and Move!',
    'Some challenges need more than brainpower. Scan a QR code, shake your '
        'phone, or take a few steps. Time to get those feet moving!',
  ),
  streak(
    'Keep Your Streak Alive!',
    'See how quickly you conquer each alarm, track your wake-up history, and '
        'build a streak of successful wake-ups. HOOT is rooting for you!',
  );

  const OnboardingStep(this.title, this.body);
  final String title;
  final String body;

  bool get isLast => this == values.last;
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.step,
    required this.onBack,
    required this.onSkip,
    required this.onNext,
  });

  final OnboardingStep step;
  final VoidCallback onBack;
  final VoidCallback? onSkip;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final heroHeight = min(460 * box.maxWidth / 402, box.maxHeight * 460 / 874);
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: darkStatusBar,
        child: Column(
          children: [
            SizedBox(
              height: heroHeight,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                child: ColoredBox(
                  color: Brand.purple100,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: MediaQuery.withNoTextScaling(
                            child: FittedBox(
                              alignment: Alignment.bottomCenter,
                              child: _HeroArt(step),
                            ),
                          ),
                        ),
                      ),
                      _controls(context),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: IntroText(
                top: 30,
                title: step.title,
                titleStyle: HootText.headingTitle,
                gap: 16,
                body: step.body,
                progress: _Progress(step.index),
                button: step.isLast ? "Let's Get Started!" : 'Next',
                onPressed: onNext,
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _controls(BuildContext context) => Positioned(
    left: 12,
    right: 12,
    top: MediaQuery.paddingOf(context).top + 2,
    child: Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: 'Back',
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          icon: const Art.icon(HootArt.iconBack, color: Brand.purple900),
        ),
        const Spacer(),
        if (onSkip != null) QuietButton('Skip', onPressed: onSkip, color: Brand.purple700),
      ],
    ),
  );
}

class _Progress extends StatelessWidget {
  const _Progress(this.current);

  final int current;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Step ${current + 1} of 3',
    child: Row(
      spacing: 8,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: i == current ? 32 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? Brand.purple500 : Brand.purple200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}

/// The illustration on its 402 x 460 design frame.
class _HeroArt extends StatelessWidget {
  const _HeroArt(this.step);

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 402,
    height: 460,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const Ring(center: Offset(201, 310), radius: 170, color: Brand.purple200),
        ...switch (step) {
          OnboardingStep.brain => _brain,
          OnboardingStep.move => _move,
          OnboardingStep.streak => _streak,
        },
      ],
    ),
  );

  static Widget _art(HootArt art, double x, double y, double width, [double degrees = 0]) =>
      Positioned(
        left: x,
        top: y,
        child: Transform.rotate(
          angle: degrees * pi / 180,
          child: Art(art, width: width),
        ),
      );

  static List<Widget> get _brain => [
    _art(HootArt.owlThinking, 76, 116, 250),
    Positioned(
      left: 41,
      top: 282,
      width: 320,
      height: 154,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(28)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('8 + 7 = ?', style: HootText.headingXL),
            Row(
              spacing: 8,
              children: [
                for (final answer in [13, 15, 16])
                  Expanded(
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: answer == 15 ? Brand.green600 : Brand.purple50,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '$answer',
                        style: HootText.headingLG.on(answer == 15 ? Brand.white : Brand.purple900),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
    _art(HootArt.hands, 103, 269, 196),
  ];

  static List<Widget> get _move => [
    _art(HootArt.trail, 14, 404, 170),
    _art(HootArt.phone, 190, 126, 200, 9),
    _art(HootArt.owlRunning, 2, 182, 232, -5),
  ];

  static List<Widget> get _streak => [
    _art(HootArt.sparks, 31, 112, 340),
    _art(HootArt.owlCheering, 69, 128, 264),
    Positioned(
      left: 24,
      top: 342,
      width: 354,
      height: 92,
      child: Container(
        padding: const EdgeInsets.only(top: 12),
        decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(28)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            for (final (i, day) in 'MTWTFSS'.split('').indexed)
              SizedBox(
                width: 38,
                child: Column(
                  spacing: 4,
                  children: [
                    Text(day, style: HootText.labelMD),
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i < 6 ? Brand.green600 : Brand.purple100,
                        shape: BoxShape.circle,
                      ),
                      child: i < 6 ? const Art.icon(HootArt.iconCheck, color: Brand.white) : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  ];
}
