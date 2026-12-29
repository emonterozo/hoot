import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/buttons.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:hoot/widgets/raised_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RingScreen extends StatefulWidget {
  const RingScreen({
    super.key,
    required this.onStartChallenge,
    required this.onDismiss,
    required this.onSnooze,
  });

  final VoidCallback onStartChallenge;

  // Null when there are no snoozes left.
  final VoidCallback? onSnooze;

  final VoidCallback onDismiss;

  @override
  State<RingScreen> createState() => _RingScreenState();
}

class _RingScreenState extends State<RingScreen> with SingleTickerProviderStateMixin {
  static const _change = Duration(milliseconds: 350);

  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final Timer _clock;

  // Whether the "Not so fast!" sheet is open.
  var _stopped = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse
        ..stop()
        ..value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _clock.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && _stopped) setState(() => _stopped = false);
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightStatusBar,
      child: Scaffold(
        backgroundColor: Brand.purple900,
        resizeToAvoidBottomInset: false,
        // Fixed positions keep the time and buttons where a sleepy user expects
        // them, so very large text sizes are capped here.
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: LayoutBuilder(builder: (context, box) => _alarm(context, box.biggest)),
        ),
      ),
    ),
  );

  Widget _alarm(BuildContext context, Size size) {
    final insets = MediaQuery.paddingOf(context);

    // The owl and its waves sit between the time and the Stop button.
    final top = insets.top + 238;
    final bottomInset = max(insets.bottom, 8.0) + 28;
    final buttonsTop = size.height - bottomInset - 176;
    final room = max(0.0, buttonsTop - top);
    final middle = top + room / 2;
    final owlWidth = min(240.0, room * .72 * 280 / 260) * (_stopped ? 260 / 240 : 1.0);
    final waveScale = min(1.0, room / 336);

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        AnimatedPositioned(
          duration: _change,
          curve: Curves.easeInOut,
          left: 0,
          right: 0,
          top: middle + 8 - 380 - (_stopped ? 28 : 0),
          height: 760,
          child: CustomPaint(painter: _WavePainter(_pulse, waveScale)),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: NightSky(
              stars: _stars,
              // Keeps the stars clear of the text and buttons on every screen.
              place: (x, y) => Offset(
                x * size.width / 402,
                y < 200
                    ? insets.top + y - 62
                    : y > 800
                    ? size.height - (874 - y) * bottomInset / 62
                    : middle + (y - 468) * waveScale,
              ),
              scale: 1,
              colorOf: (_, _) => Brand.purple200,
              opacity: 1,
            ),
          ),
        ),
        AnimatedPositioned(
          duration: _change,
          curve: Curves.easeInOut,
          left: (size.width - owlWidth) / 2,
          top: middle - owlWidth * 130 / 280 - (_stopped ? 14 : 0),
          width: owlWidth,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _stopped ? 0 : _owlHop.evaluate(_pulse)),
              child: child,
            ),
            child: AnimatedSwitcher(
              duration: _change,
              child: Art(
                _stopped ? HootArt.owlStop : HootArt.owlHooting,
                key: ValueKey(_stopped),
                width: owlWidth,
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: insets.top + 12,
          child: Column(
            children: [
              RingingPill(pulse: _pulse, label: _stopped ? 'Still ringing' : 'Alarm ringing'),
              const SizedBox(height: 12),
              Text(
                'Rise and shine!',
                textAlign: TextAlign.center,
                style: HootText.headingLG.on(Brand.white),
              ),
              const SizedBox(height: 4),
              _BigTime(DateTime.now()),
            ],
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: bottomInset,
          child: IgnorePointer(
            ignoring: _stopped,
            child: AnimatedOpacity(
              duration: _change,
              opacity: _stopped ? 0 : 1,
              child: Column(spacing: 16, children: [_stopButton(), _snoozeButton()]),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: _change,
          curve: Curves.easeInOut,
          left: 0,
          right: 0,
          bottom: _stopped ? 0 : -460,
          child: ExcludeFocus(
            excluding: !_stopped,
            child: ExcludeSemantics(
              excluding: !_stopped,
              child: _NotSoFastSheet(
                onStart: widget.onStartChallenge,
                onBack: () => setState(() => _stopped = false),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stopButton() => RaisedButton(
    height: 88,
    color: Brand.white,
    edgeColor: Brand.purple300,
    onPressed: () async {
      final database = context.read<AppDatabase>();
      final userSettings = await database.userSettingsDao.getSettings();
      if (!mounted) return;
      final challengeOn = userSettings?.enableChallenge ?? true;
      if (challengeOn) {
        setState(() => _stopped = true);
      } else {
        widget.onDismiss();
      }
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Stop', style: HootText.actionXL),
        Text(
          'Starts your wake-up challenge',
          textAlign: TextAlign.center,
          style: HootText.bodyMD.on(Brand.purple700),
        ),
      ],
    ),
  );

  Widget _snoozeButton() {
    final available = widget.onSnooze != null;
    return PillButton(
      height: 64,
      color: Colors.transparent,
      pressedColor: Brand.purple700,
      border: BorderSide(color: available ? Brand.purple300 : Brand.purple700, width: 2),
      onPressed: widget.onSnooze,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          if (available) const Art.icon(HootArt.iconSnooze, color: Brand.purple100),
          Text(
            available ? 'Snooze' : 'No snoozes left',
            style: HootText.actionLG.on(available ? Brand.purple50 : Brand.purple300),
          ),
        ],
      ),
    );
  }
}

// The background stars, on the 402 x 874 design frame.
const _stars = <Star>[
  (x: 36, y: 98, r: 8),
  (x: 74, y: 134, r: 2.5),
  (x: 354, y: 92, r: 6),
  (x: 380, y: 138, r: 2.5),
  (x: 22, y: 168, r: 2.5),
  (x: 336, y: 140, r: 2),
  (x: 28, y: 326, r: 6),
  (x: 376, y: 318, r: 7),
  (x: 48, y: 366, r: 2.5),
  (x: 352, y: 358, r: 2.5),
  (x: 20, y: 430, r: 2.5),
  (x: 384, y: 420, r: 2.5),
  (x: 28, y: 548, r: 5),
  (x: 380, y: 540, r: 5),
  (x: 52, y: 600, r: 2.5),
  (x: 352, y: 604, r: 2.5),
  (x: 36, y: 838, r: 5),
  (x: 368, y: 836, r: 2.5),
  (x: 92, y: 852, r: 2),
];

// Builds a looping sequence from (seconds, value) keyframes, easing in and out of each one.
Animatable<double> _keyframes(List<(double, double)> frames) => TweenSequence([
  for (var i = 1; i < frames.length; i++)
    TweenSequenceItem(
      weight: frames[i].$1 - frames[i - 1].$1,
      tween: Tween(
        begin: frames[i - 1].$2,
        end: frames[i].$2,
      ).chain(CurveTween(curve: Curves.easeInOut)),
    ),
]);

final _owlHop = _keyframes(const [
  (0, 0),
  (.2, -8),
  (.45, 0),
  (.8, 0),
  (1, -8),
  (1.25, 0),
  (1.6, 0),
]);

final _bellSwing = _keyframes(const [
  (0, 0),
  (.08, 14),
  (.2, -14),
  (.32, 12),
  (.44, -10),
  (.56, 0),
  (.8, 0),
  (.88, 14),
  (1, -14),
  (1.12, 12),
  (1.24, -10),
  (1.36, 0),
  (1.6, 0),
]);

// The three sound waves, largest first: radius, color and pulse.
final _waves = [
  (
    360.0,
    Brand.purple800,
    _keyframes(const [(0, 1), (.3, 1), (.65, 1.06), (1.1, 1), (1.4, 1.05), (1.6, 1)]),
  ),
  (
    250.0,
    Brand.purple700,
    _keyframes(const [(0, 1), (.15, 1), (.5, 1.07), (.95, 1), (1.3, 1.07), (1.6, 1)]),
  ),
  (
    146.0,
    Brand.purple500,
    _keyframes(const [(0, 1), (.35, 1.07), (.8, 1), (1.15, 1.07), (1.6, 1)]),
  ),
];

class _WavePainter extends CustomPainter {
  _WavePainter(this.pulse, this.scale) : super(repaint: pulse);

  final Animation<double> pulse;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (radius, color, wave) in _waves) {
      canvas.drawCircle(
        size.center(Offset.zero),
        radius * scale * wave.evaluate(pulse),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.scale != scale;
}

class RingingPill extends StatelessWidget {
  const RingingPill({super.key, required this.pulse, required this.label});

  final Animation<double> pulse;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
      decoration: BoxDecoration(color: Brand.purple100, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          AnimatedBuilder(
            animation: pulse,
            builder: (context, child) =>
                Transform.rotate(angle: -_bellSwing.evaluate(pulse) * pi / 180, child: child),
            child: const Art.icon(HootArt.iconBell, color: Brand.purple900),
          ),
          Text(label, style: HootText.labelMD),
        ],
      ),
    ),
  );
}

class _BigTime extends StatelessWidget {
  const _BigTime(this.time);

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final hour = use24Hour ? '${time.hour}'.padLeft(2, '0') : '${(time.hour + 11) % 12 + 1}';
    final digits = '$hour:${'${time.minute}'.padLeft(2, '0')}';
    final period = use24Hour
        ? ''
        : time.hour < 12
        ? 'AM'
        : 'PM';
    return SizedBox(
      height: 136,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 8,
            children: [
              Text(
                digits,
                textScaler: TextScaler.noScaling,
                style: HootText.displayTime.on(Brand.white),
              ),
              if (period.isNotEmpty)
                Text(
                  period,
                  textScaler: TextScaler.noScaling,
                  style: HootText.headingLG.on(Brand.purple100),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotSoFastSheet extends StatelessWidget {
  const _NotSoFastSheet({required this.onStart, required this.onBack});

  final VoidCallback onStart;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      color: Brand.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      // Keep your boxShadow here if you added one.
    ),
    child: Stack(
      children: [
        const Positioned.fill(child: _SoundWaves()),
        Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            36,
            24,
            max(MediaQuery.paddingOf(context).bottom + 8, 24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                // Keeps the title clear of the bell.
                padding: const EdgeInsets.only(right: 64),
                child: Semantics(
                  header: true,
                  child: Text('Not so fast!', style: HootText.headingTitle),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Finish a quick challenge to turn off your alarm. It keeps '
                "ringing until you're done.",
                style: HootText.bodyLG.on(Brand.grey500),
              ),
              const SizedBox(height: 22),
              RaisedButton(
                onPressed: onStart,
                color: Brand.purple500,
                edgeColor: Brand.purple700,
                child: Text('Start Challenge', style: HootText.actionLG.on(Brand.white)),
              ),
              const SizedBox(height: 14),
              RaisedButton(
                onPressed: onBack,
                height: 56,
                depth: 6,
                color: Brand.purple50,
                edgeColor: Brand.purple200,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    const Art.icon(HootArt.iconBell, color: Brand.purple600),
                    Text('Back to alarm', style: HootText.actionLG.on(Brand.purple700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SoundWaves extends StatelessWidget {
  const _SoundWaves();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final x = box.maxWidth - 50;
        return Stack(
          children: [
            Ring(center: Offset(x, 38), radius: 176, color: Brand.purple50),
            Ring(center: Offset(x, 38), radius: 118, color: Brand.purple100),
            Ring(center: Offset(x, 42), radius: 46, color: Brand.purple200),
            Ring(center: Offset(x, 42), radius: 30, color: Brand.purple500),
            Positioned(
              left: x - 18,
              top: 24,
              child: Transform.rotate(
                angle: pi / 15,
                child: const Art(HootArt.iconBell, width: 36, color: Brand.white),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: NightSky(
                  stars: [
                    (x: 26, y: 22, r: 6),
                    (x: 120, y: 20, r: 2.5),
                    (x: 22, y: box.maxHeight - 13, r: 6),
                    (x: 60, y: box.maxHeight - 13, r: 2.5),
                    (x: box.maxWidth - 26, y: box.maxHeight - 13, r: 6),
                  ],
                  place: Offset.new,
                  scale: 1,
                  colorOf: (_, _) => Brand.purple200,
                  opacity: 1,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}
