import 'package:flutter/widgets.dart';

import '../theme/brand.dart';

typedef Star = ({double x, double y, double r});

/// The splash sky, on the 402 x 874 design frame.
const splashStars = <Star>[
  (x: 52, y: 112, r: 13),
  (x: 118, y: 82, r: 2.5),
  (x: 168, y: 132, r: 3),
  (x: 232, y: 96, r: 9),
  (x: 304, y: 128, r: 2.5),
  (x: 352, y: 92, r: 14),
  (x: 30, y: 180, r: 2.5),
  (x: 92, y: 196, r: 8),
  (x: 150, y: 222, r: 2.5),
  (x: 206, y: 184, r: 3),
  (x: 268, y: 212, r: 14),
  (x: 334, y: 186, r: 3),
  (x: 378, y: 228, r: 7),
  (x: 38, y: 268, r: 10),
  (x: 366, y: 304, r: 3),
  (x: 24, y: 346, r: 3),
  (x: 376, y: 392, r: 12),
  (x: 30, y: 440, r: 8),
  (x: 372, y: 488, r: 2.5),
  (x: 48, y: 536, r: 3),
  (x: 350, y: 552, r: 9),
  (x: 26, y: 632, r: 2.5),
  (x: 378, y: 640, r: 3),
  (x: 70, y: 724, r: 12),
  (x: 150, y: 752, r: 2.5),
  (x: 214, y: 726, r: 7),
  (x: 290, y: 762, r: 3),
  (x: 338, y: 714, r: 2.5),
  (x: 366, y: 772, r: 10),
  (x: 34, y: 790, r: 3),
  (x: 112, y: 808, r: 8),
  (x: 246, y: 806, r: 2.5),
];

/// The few stars left on the Welcome hero, on its 402 x 500 frame.
const welcomeStars = <Star>[
  (x: 36, y: 92, r: 10),
  (x: 74, y: 142, r: 3),
  (x: 336, y: 84, r: 3),
  (x: 372, y: 112, r: 9),
  (x: 24, y: 330, r: 3),
  (x: 380, y: 372, r: 7),
];

/// The stars around the Home greeting, measured from the bottom of the status
/// bar.
const homeStars = <Star>[
  (x: 250, y: 22, r: 8),
  (x: 136, y: 106, r: 7),
  (x: 384, y: 22, r: 3),
  (x: 186, y: 124, r: 3),
];

/// Draws [stars], placed by [place] and sized by [scale].
class NightSky extends CustomPainter {
  NightSky({
    required this.stars,
    required this.place,
    required this.scale,
    required this.colorOf,
    required this.opacity,
  });

  /// Bright while the owl sleeps, then dimmed to Purple 300 as [wake] goes from
  /// 0 to 1.
  factory NightSky.splash({
    required Offset Function(double x, double y) place,
    required double scale,
    required double wake,
    required double opacity,
  }) => NightSky(
    stars: splashStars,
    place: place,
    scale: scale,
    opacity: opacity,
    colorOf: (i, star) => Color.lerp(
      star.r >= 9
          ? Brand.white
          : i.isOdd
          ? Brand.purple200
          : Brand.purple100,
      Brand.purple300,
      wake,
    )!,
  );

  final List<Star> stars;
  final Offset Function(double x, double y) place;
  final double scale;
  final Color Function(int index, Star star) colorOf;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity == 0) return;
    for (final (i, star) in stars.indexed) {
      final at = place(star.x, star.y);
      final r = star.r * scale;
      final color = colorOf(i, star);
      final paint = Paint()..color = color.withValues(alpha: opacity);
      if (star.r < 4) {
        canvas.drawCircle(at, r, paint);
        continue;
      }
      // Four points with curved sides.
      final path = Path()..moveTo(at.dx, at.dy - r);
      for (final (cx, cy, x, y) in const [
        (.14, -.14, 1.0, 0.0),
        (.14, .14, 0.0, 1.0),
        (-.14, .14, -1.0, 0.0),
        (-.14, -.14, 0.0, -1.0),
      ]) {
        path.quadraticBezierTo(at.dx + cx * r, at.dy + cy * r, at.dx + x * r, at.dy + y * r);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(NightSky old) => true;
}
