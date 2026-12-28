import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:material_ui/material_ui.dart';

void showSnoozeSnackBar(BuildContext context, DateTime until) {
  final time = TimeOfDay.fromDateTime(until).format(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        clipBehavior: Clip.none,
        duration: const Duration(seconds: 5),
        content: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: _Glide(child: _SnoozeCard(time: time)),
        ),
      ),
    );
}

class _Glide extends StatelessWidget {
  const _Glide({required this.child});

  final Widget child;

  static const _total = 5250;
  static const _enter = Interval(250 / _total, 800 / _total, curve: Curves.easeOutCubic);
  static const _leave = Interval(4850 / _total, 1, curve: Curves.easeInCubic);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: _total),
      child: child,
      builder: (_, t, child) {
        final shown = _enter.transform(t) - _leave.transform(t);
        return Opacity(
          opacity: shown,
          child: Transform.translate(offset: Offset(0, 48 * (1 - shown)), child: child),
        );
      },
    );
  }
}

class _SnoozeCard extends StatelessWidget {
  const _SnoozeCard({required this.time});

  final String time;

  static const _radius = BorderRadius.all(Radius.circular(24));

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // The solid edge under the card, like the one on the buttons.
    decoration: const BoxDecoration(color: Brand.purple500, borderRadius: _radius),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ClipRRect(
        borderRadius: _radius,
        child: ColoredBox(
          color: Brand.purple900,
          child: Stack(
            children: [
              const Positioned.fill(child: _SleepingOwl()),
              Padding(
                padding: const EdgeInsets.fromLTRB(116, 18, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Text('Snoozing…', style: HootText.headingMD.on(Brand.white)),
                    Text('Ringing again at $time', style: HootText.bodyMD.on(Brand.purple100)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SleepingOwl extends StatelessWidget {
  const _SleepingOwl();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final center = Offset(56, box.maxHeight - 32);
      return Stack(
        children: [
          Ring(center: center, radius: 92, color: Brand.purple800),
          Ring(center: center, radius: 62, color: Brand.purple700),
          Ring(center: center, radius: 40, color: Brand.purple500),
          Positioned.fill(
            child: CustomPaint(
              painter: NightSky(
                stars: [
                  (x: 16, y: 16, r: 5),
                  (x: 104, y: 14, r: 2),
                  (x: box.maxWidth - 24, y: 20, r: 6),
                  (x: box.maxWidth - 50, y: 14, r: 2),
                ],
                place: Offset.new,
                scale: 1,
                colorOf: (_, _) => Brand.purple200,
                opacity: 1,
              ),
            ),
          ),
          const Positioned(left: 16, bottom: -4, child: Art(HootArt.owlAsleep, width: 80)),
        ],
      );
    },
  );
}
