import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../theme/type.dart';
import '../../widgets/art.dart';
import '../../widgets/buttons.dart';
import '../../widgets/night_sky.dart';

class SplashWelcome extends StatefulWidget {
  const SplashWelcome({super.key, this.onWelcome, this.onGetStarted, this.onSplashDone});

  final VoidCallback? onWelcome;
  final VoidCallback? onGetStarted;
  final VoidCallback? onSplashDone;

  @override
  State<SplashWelcome> createState() => _SplashWelcomeState();
}

class _SplashWelcomeState extends State<SplashWelcome>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  // Sleepy 0.8 s, wake 0.45 s, awake 1.0 s, shrink 0.6 s.
  static const _total = 2850;
  static const _awakeEnd = 2250 / _total;
  static const _wake = Interval(800 / _total, 1250 / _total, curve: Curves.easeInOut);
  static const _shrink = Interval(_awakeEnd, 1, curve: Curves.easeInOut);

  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _total),
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    _play();
  }

  Future<void> _play() async {
    try {
      if (widget.onSplashDone case final done?) {
        await _time.animateTo(_awakeEnd).orCancel;
        done();
      } else {
        await _time.forward().orCancel;
        widget.onWelcome?.call();
      }
    } on TickerCanceled {
      // The screen closed first, for example because an alarm rang.
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return LayoutBuilder(
      builder: (context, box) =>
          AnimatedBuilder(animation: _time, builder: (context, _) => _frame(context, box.biggest)),
    );
  }

  Widget _frame(BuildContext context, Size size) {
    final still = MediaQuery.disableAnimationsOf(context);
    var wake = _wake.transform(_time.value);
    var t = _shrink.transform(_time.value);
    if (still) {
      wake = wake.roundToDouble();
      t = t.roundToDouble();
    }

    final w = size.width, h = size.height;
    final heroHeight = min(500 * w / 402, h * 500 / 874);

    // Maps a point on the 402 x 874 splash frame, and on the 402 x 500 hero,
    // to this screen.
    final splashScale = min(w / 402, h / 874);
    final heroScale = min(w / 402, heroHeight / 500);
    Offset splash(double x, double y) =>
        Offset(w / 2 + (x - 201) * splashScale, h / 2 + (y - 437) * splashScale);
    Offset hero(double x, double y) =>
        Offset(w / 2 + (x - 201) * heroScale, heroHeight + (y - 500) * heroScale);

    double mix(double a, double b, [double? at]) => a + (b - a) * (at ?? t);
    Offset mixAt(Offset a, Offset b) => Offset.lerp(a, b, t)!;

    final owlAt = mixAt(splash(61, 262), hero(69, 136));
    final owlWidth = mix(280 * splashScale, 264 * heroScale);
    final appear = const Interval(.45, 1).transform(t);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightStatusBar,
      child: ColoredBox(
        color: Brand.white,
        child: Stack(
          children: [
            Positioned.fill(
              top: heroHeight,
              child: Opacity(
                opacity: appear,
                child: IgnorePointer(
                  ignoring: appear < 1,
                  child: _WelcomeText(onGetStarted: widget.onGetStarted),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: mix(h, heroHeight),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32 * t)),
                child: ColoredBox(
                  color: Brand.purple500,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Spread over the whole screen, whatever its shape. The
                      // rings cover the stars nearest the owl as they grow.
                      Positioned.fill(
                        child: CustomPaint(
                          painter: NightSky.splash(
                            place: (x, y) => Offset(x * w / 402, y * h / 874),
                            scale: splashScale,
                            wake: wake,
                            opacity: (1 - t * 2.5).clamp(0, 1),
                          ),
                        ),
                      ),
                      Ring(
                        center: mixAt(splash(201, 392), hero(201, 327)),
                        radius: mix(mix(70, 160, wake) * splashScale, 205 * heroScale),
                        color: Brand.purple400,
                      ),
                      Ring(
                        center: mixAt(splash(201, 392), hero(201, 310)),
                        radius: mix(mix(50, 116, wake) * splashScale, 160 * heroScale),
                        color: Brand.purple300,
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: NightSky(
                            stars: welcomeStars,
                            place: hero,
                            scale: heroScale,
                            colorOf: (_, _) => Brand.purple200,
                            opacity: appear,
                          ),
                        ),
                      ),
                      Positioned(
                        left: owlAt.dx,
                        top: owlAt.dy,
                        child: Stack(
                          children: [
                            if (wake < 1) Art(HootArt.owlAsleep, width: owlWidth),
                            Opacity(
                              opacity: wake,
                              child: Art(HootArt.owlOneEyeOpen, width: owlWidth),
                            ),
                          ],
                        ),
                      ),
                      _centered(
                        at: mixAt(splash(201, 604), hero(201, 94)),
                        scale: mix(splashScale, 40 / 72 * heroScale),
                        // Fades out and in again, so it never crosses the owl.
                        child: Opacity(
                          opacity: (((t - .5).abs() - .2) / .3).clamp(0, 1),
                          child: Text(
                            'HOOT',
                            textScaler: TextScaler.noScaling,
                            style: HootText.displayBrand.on(Brand.white),
                          ),
                        ),
                      ),
                      if (t < 1)
                        _centered(
                          at: splash(201, 660),
                          scale: splashScale,
                          child: Opacity(
                            opacity: (1 - t * 2.5).clamp(0, 1),
                            child: Text(
                              'Your buddy for better wake-ups!',
                              textScaler: TextScaler.noScaling,
                              style: HootText.actionLG.on(Brand.white),
                            ),
                          ),
                        ),
                      if (appear > 0) ..._heroProps(hero, heroScale, appear),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _heroProps(Offset Function(double, double) hero, double scale, double appear) {
    Widget prop(double x, double y, double degrees, Widget child) => _centered(
      at: hero(x, y),
      scale: scale * (.7 + .3 * appear),
      child: Opacity(
        opacity: appear,
        child: Transform.rotate(angle: degrees * pi / 180, child: child),
      ),
    );
    return [
      prop(
        64,
        232,
        -8,
        _Tile(
          width: 96,
          height: 72,
          radius: 20,
          child: Text('7 + 5', textScaler: TextScaler.noScaling, style: HootText.headingLG),
        ),
      ),
      prop(344, 176, 8, const Art(HootArt.qr, width: 80)),
      prop(354, 304, -6, const Art(HootArt.steps, width: 72)),
      prop(
        201,
        418,
        0,
        _Tile(
          width: 270,
          height: 92,
          radius: 46,
          child: Text('Stop', textScaler: TextScaler.noScaling, style: HootText.headingXL),
        ),
      ),
    ];
  }

  /// Places [child] by its centre.
  Widget _centered({required Offset at, required double scale, required Widget child}) =>
      Positioned(
        left: at.dx - 250,
        top: at.dy - 60,
        width: 500,
        height: 120,
        child: ExcludeSemantics(
          child: Center(
            child: Transform.scale(scale: scale, child: child),
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
  });

  final double width;
  final double height;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(radius)),
    child: child,
  );
}

class _WelcomeText extends StatelessWidget {
  const _WelcomeText({required this.onGetStarted});

  final VoidCallback? onGetStarted;

  @override
  Widget build(BuildContext context) => IntroText(
    title: 'Wake up. For real.',
    titleStyle: HootText.headingXL,
    gap: 12,
    body:
        'HOOT replaces the ordinary Stop button with escalating challenges '
        'that get your brain thinking and your body moving — so you actually '
        'get out of bed.',
    button: 'Get Started',
    onPressed: onGetStarted,
  );
}

class IntroText extends StatelessWidget {
  const IntroText({
    super.key,
    required this.title,
    required this.titleStyle,
    required this.gap,
    required this.body,
    required this.button,
    required this.onPressed,
    this.progress,
    this.top = 32,
  });

  final String title;
  final TextStyle titleStyle;
  final double top;
  final double gap;
  final String body;
  final Widget? progress;
  final String button;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(24, 0, 24, max(MediaQuery.paddingOf(context).bottom, 8) + 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: top, bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: titleStyle)),
                SizedBox(height: gap),
                Text(body, style: HootText.bodyLG.on(Brand.grey500)),
              ],
            ),
          ),
        ),
        if (progress != null) ...[progress!, const SizedBox(height: 32)],
        PrimaryButton(button, onPressed: onPressed),
      ],
    ),
  );
}
