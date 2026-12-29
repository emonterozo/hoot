import 'dart:async';
import 'dart:math';

import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/screens/challenge/challenge_layout.dart';
import 'package:hoot/screens/challenge/motion_counter.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

enum Motion { shake, walk }

/// Shake the phone or take steps, [count] times.
class MotionChallenge extends StatefulWidget {
  const MotionChallenge({
    super.key,
    required this.motion,
    required this.count,
    required this.onDone,
    required this.onUnavailable,
  });

  final Motion motion;
  final int count;
  final VoidCallback onDone;

  /// Called when the phone has no motion sensor.
  final VoidCallback onUnavailable;

  @override
  State<MotionChallenge> createState() => _MotionChallengeState();
}

class _MotionChallengeState extends State<MotionChallenge> with SingleTickerProviderStateMixin {
  late final MotionCounter _counter = _isWalk ? StepCounter() : ShakeCounter();
  late final StreamSubscription<AccelerometerEvent> _sensor;
  late final Timer _sensorCheck;
  late final _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  DateTime? _firstReading;
  var _done = 0;
  var _hasStopped = false;
  Timer? _stopCheck;

  bool get _isWalk => widget.motion == Motion.walk;
  bool get _isDone => _done >= widget.count;

  @override
  void initState() {
    super.initState();
    _sensor = accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen(_onMotion, onError: (_) => widget.onUnavailable());
    _sensorCheck = Timer(const Duration(seconds: 3), () {
      if (_firstReading == null) widget.onUnavailable();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate();
  }

  @override
  void dispose() {
    unawaited(_sensor.cancel());
    _sensorCheck.cancel();
    _stopCheck?.cancel();
    _wiggle.dispose();
    super.dispose();
  }

  void _onMotion(AccelerometerEvent event) {
    final time = event.timestamp.difference(_firstReading ??= event.timestamp);
    final strength = MotionCounter.strength(event.x, event.y, event.z);
    final added = _counter.add(strength, time);
    if (_isDone || added == 0) return;
    setState(() {
      _done = min(widget.count, _done + added);
      _hasStopped = false;
    });
    _animate();
    _stopCheck?.cancel();
    if (_isDone) {
      _stopCheck = Timer(const Duration(milliseconds: 1200), widget.onDone);
    } else {
      _stopCheck = Timer(const Duration(seconds: 3), () {
        setState(() => _hasStopped = true);
        _animate();
      });
    }
  }

  void _animate() {
    if (_hasStopped || MediaQuery.disableAnimationsOf(context)) {
      _wiggle.stop();
    } else if (!_wiggle.isAnimating) {
      _wiggle.repeat(reverse: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final challenge = challenges[_isWalk ? 4 : 3]!;
    final (note, noteColor, noteBackground) = _isDone
        ? ('You did it!', Brand.green700, Brand.green100)
        : _hasStopped
        ? ("Don't stop now!", Brand.orange700, Brand.orange100)
        : ('${widget.count - _done} more to go!', Brand.purple700, Brand.purple100);
    final screen = MediaQuery.sizeOf(context);
    // Short screens need the room for the ring.
    final showMorning = screen.height >= 700;

    return ChallengeLayout(
      title: challenge.name,
      art: _ring,
      sheet: ChallengeSheet(
        waves: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 22),
            Text(
              '$_done',
              textAlign: TextAlign.center,
              style: HootText.headingLG.copyWith(
                fontSize: 104,
                height: 108 / 104,
                letterSpacing: -3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'of ${widget.count}',
              textAlign: TextAlign.center,
              style: HootText.headingMD.on(Brand.grey500),
            ),
            const SizedBox(height: 20),
            Center(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  color: noteBackground,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(note, style: challengeLabel.on(noteColor)),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _hasStopped
                    ? 'Your alarm rings until you finish.'
                    : _isWalk
                    ? 'Walk around with your phone in hand.'
                    : 'Hold on tight and shake it hard.',
                textAlign: TextAlign.center,
                style: HootText.bodyMD.on(Brand.grey500),
              ),
            ),
            if (showMorning)
              Art(HootArt.morning, width: screen.width)
            else
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
          ],
        ),
      ),
    );
  }

  Widget _ring(Size space) {
    final scale = max(0.0, min(1.0, (space.height - 20) / 288));
    return Align(
      alignment: const Alignment(0, -.6),
      child: SizedBox.square(
        dimension: 284 * scale,
        child: FittedBox(
          child: SizedBox.square(
            dimension: 284,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: min(1, _done / widget.count)),
              duration: const Duration(milliseconds: 250),
              builder: (_, progress, child) => CustomPaint(
                painter: _RingPainter(progress),
                foregroundPainter: _isWalk || _hasStopped ? null : const _ShakeMarksPainter(),
                child: child,
              ),
              child: Center(child: _hero()),
            ),
          ),
        ),
      ),
    );
  }

  /// The walking owl or the shaking phone. It dozes off when you stop.
  Widget _hero() {
    final Widget art;
    if (_isWalk) {
      art = _hasStopped
          ? const Art(HootArt.owlAsleep, width: 170)
          : const Art(HootArt.owlRunning, width: 182);
    } else {
      art = Art(_hasStopped ? HootArt.phoneAsleep : HootArt.phoneAwake, width: 92);
    }
    return AnimatedBuilder(
      animation: _wiggle,
      builder: (_, child) {
        final swing = Curves.easeInOut.transform(_wiggle.value);
        if (_hasStopped) return child!;
        return _isWalk
            ? Transform.translate(offset: Offset(0, -6 * swing), child: child)
            : Transform.rotate(angle: (14 - 28 * swing) * pi / 180, child: child);
      },
      child: art,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(center, 134, Paint()..color = Brand.purple500)
      ..drawCircle(center, 100, Paint()..color = Brand.purple400)
      ..drawCircle(center, 134, line..color = Brand.purple600);
    if (progress == 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 134),
      -pi / 2,
      2 * pi * progress,
      false,
      line..color = Brand.white,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

class _ShakeMarksPainter extends CustomPainter {
  const _ShakeMarksPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..drawPath(
        Path()
          ..moveTo(-75, -34)
          ..quadraticBezierTo(-89, 0, -79, 36)
          ..moveTo(75, -36)
          ..quadraticBezierTo(89, 0, 75, 34),
        Paint()
          ..color = Brand.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_ShakeMarksPainter old) => false;
}
