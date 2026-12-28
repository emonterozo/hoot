import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:hoot/core/utils/constants.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';
import '../theme/type.dart';

typedef WakeUp = ({DateTime scheduledAt, DateTime completedAt});

class WeeklyGraph extends StatelessWidget {
  const WeeklyGraph({super.key, required this.history, this.today});

  final List<WakeUp> history;

  final DateTime? today;

  static const height = 236.0;

  // The average wake-up time of each day, Monday to Sunday. Null for a day without a finished alarm.
  static List<Duration?> dailyAverages(List<WakeUp> history, DateTime monday) => [
    for (var day = 0; day < 7; day++)
      _average([
        for (final h in history)
          if (DateUtils.isSameDay(
            h.scheduledAt,
            DateTime(monday.year, monday.month, monday.day + day),
          ))
            h.completedAt.difference(h.scheduledAt),
      ]),
  ];

  static Duration? _average(Iterable<Duration> times) =>
      times.isEmpty ? null : times.reduce((a, b) => a + b) ~/ times.length;

  // How much slower (above 0) or faster (below 0) this week was, in percent.
  static int? _change(Duration? now, Duration? before) =>
      now == null || before == null || before.inSeconds == 0
      ? null
      : ((now.inSeconds / before.inSeconds - 1) * 100).round();

  @override
  Widget build(BuildContext context) {
    final now = today ?? DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final lastMonday = DateTime(monday.year, monday.month, monday.day - 7);

    // Days without an alarm are left out of both weekly averages.
    final week = dailyAverages(history, monday);
    final average = _average(week.nonNulls);
    final change = _change(average, _average(dailyAverages(history, lastMonday).nonNulls));

    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(28)),
        child: MediaQuery.withNoTextScaling(
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: [
                    for (final (i, time) in week.indexed)
                      if (time != null) '${days[i]} ${_format(time)}',
                  ].join(', '),
                  child: CustomPaint(painter: _CurvePainter(week, now.weekday - 1)),
                ),
              ),
              Positioned(
                left: 20,
                top: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('Time to wake up', style: HootText.labelMD.on(Brand.grey500)),
                    Text(
                      average == null ? 'No average yet' : '${_format(average)} avg',
                      style: HootText.headingLG,
                    ),
                  ],
                ),
              ),
              if (change != null && change != 0)
                Positioned(right: 20, top: 28, child: _WeeklyChange(change)),
              if (average == null)
                Positioned(
                  left: 34,
                  right: 34,
                  top: 118,
                  height: 30,
                  child: ColoredBox(
                    color: Brand.white,
                    child: Center(
                      child: Text(
                        history.isEmpty
                            ? 'Beat your first alarm to start your curve.'
                            : 'No wake-ups yet this week.',
                        style: HootText.bodyMD,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: _CurvePainter.sidePadding,
                right: _CurvePainter.sidePadding,
                top: 202,
                child: ExcludeSemantics(
                  child: Row(
                    children: [
                      for (final (i, day) in days.indexed)
                        Expanded(
                          child: Text(
                            day,
                            textAlign: TextAlign.center,
                            style: HootText.labelSM.on(
                              i == now.weekday - 1 ? Brand.purple600 : Brand.grey500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// "3m 40s", or "58s" under a minute.
String _format(Duration time) {
  final seconds = time.inSeconds % 60;
  if (time.inMinutes == 0) return '${seconds}s';
  return '${time.inMinutes}m ${seconds.toString().padLeft(2, '0')}s';
}

// Green with a down arrow when this week was faster, orange with an up arrow  when it was slower.
class _WeeklyChange extends StatelessWidget {
  const _WeeklyChange(this.percent);

  final int percent;

  @override
  Widget build(BuildContext context) {
    final slower = percent > 0;
    final color = slower ? Brand.orange800 : Brand.green800;
    return Semantics(
      label: '${percent.abs()}% ${slower ? 'slower' : 'faster'} this week',
      excludeSemantics: true,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: slower ? Brand.orange100 : Brand.green100,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            RotatedBox(
              quarterTurns: slower ? 2 : 0,
              child: CustomPaint(size: const Size(10, 12), painter: _ArrowPainter(color)),
            ),
            Text('${percent.abs()}% this week', style: HootText.labelSM.on(color)),
          ],
        ),
      ),
    );
  }
}

// A small arrow pointing down.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(5, 1)
      ..lineTo(5, 11)
      ..moveTo(1, 7)
      ..lineTo(5, 11)
      ..lineTo(9, 7),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}

// The dashed guides, the soft fill, the curve and its points.
class _CurvePainter extends CustomPainter {
  const _CurvePainter(this.week, this.today);

  final List<Duration?> week;

  // Index in [week] of the highlighted day.
  final int today;

  // Space outside the seven day columns, shared with the day labels.
  static const sidePadding = 5.5;

  static const _top = 100.0, _bottom = 162.0, _fillBottom = 186.0;

  @override
  void paint(Canvas canvas, Size size) {
    final guide = Paint()
      ..color = Brand.purple200
      ..strokeWidth = 1;
    for (final y in const [103.0, 133.0, 163.0]) {
      for (var x = 20.0; x < size.width - 20; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(min(x + 3, size.width - 20), y), guide);
      }
    }

    final byDay = _points(size.width);
    final points = byDay.nonNulls.toList();
    if (points.isEmpty) return;
    final curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1], to = points[i];
      final middle = (from.dx + to.dx) / 2;
      curve.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }

    // A single day has a point but no curve.
    if (points.length > 1) {
      final fill = Path.from(curve)
        ..lineTo(points.last.dx, _fillBottom)
        ..lineTo(points.first.dx, _fillBottom)
        ..close();
      canvas
        ..drawPath(
          fill,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Brand.purple500.withValues(alpha: .38),
                Brand.purple500.withValues(alpha: .02),
              ],
            ).createShader(Rect.fromLTRB(0, _top, size.width, _fillBottom)),
        )
        ..drawPath(
          curve,
          Paint()
            ..color = Brand.purple500
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
    }

    for (final (i, point) in byDay.indexed) {
      if (point == null) continue;
      final isToday = i == today;
      // The outer circle shows as a ring around the inner one.
      canvas
        ..drawCircle(
          point,
          isToday ? 9.5 : 6.5,
          Paint()..color = isToday ? Brand.white : Brand.purple500,
        )
        ..drawCircle(
          point,
          isToday ? 6.5 : 3.5,
          Paint()..color = isToday ? Brand.purple600 : Brand.white,
        );
    }
  }

  // A point for each day with a wake-up. The slowest day is at the top and the fastest at the bottom, or all in the middle when they are equal.
  List<Offset?> _points(double width) {
    final seconds = [for (final time in week) time?.inSeconds];
    final known = seconds.nonNulls;
    if (known.isEmpty) return const [];
    final fastest = known.reduce(min);
    final range = known.reduce(max) - fastest;
    final column = (width - sidePadding * 2) / week.length;
    return [
      for (final (i, s) in seconds.indexed)
        if (s == null)
          null
        else
          Offset(
            sidePadding + column * (i + .5),
            _bottom - (range == 0 ? .5 : (s - fastest) / range) * (_bottom - _top),
          ),
    ];
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.today != today || !listEquals(old.week, week);
}
