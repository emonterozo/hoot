import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../theme/type.dart';
import '../../widgets/art.dart';
import '../../widgets/night_sky.dart';

class TabHeader extends StatelessWidget {
  const TabHeader(this.title, {super.key, required this.subtitle, this.owl = HootArt.owlThinking});

  final String title;
  final String subtitle;
  final HootArt owl;

  // All distances are measured from the bottom of the status bar.
  static const _sheetTop = 126.0;
  static const _sheetRadius = 32.0;

  // Star positions, with x measured back from the right edge.
  static const List<Star> _stars = [
    (x: 196, y: 14, r: 7),
    (x: 16, y: 10, r: 3),
    (x: 212, y: 104, r: 3),
    (x: 252, y: 98, r: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: top + _sheetTop + 20,
      width: double.infinity,
      child: Stack(
        // The sheet's rounded corners reach a little below this box.
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + _sheetTop + _sheetRadius,
            child: ColoredBox(
              color: Brand.purple500,
              child: Stack(
                children: [
                  for (final (radius, color) in [(104.0, Brand.purple400), (76.0, Brand.purple300)])
                    Ring(center: Offset(width - 96, top + 104), radius: radius, color: color),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: NightSky(
                        stars: _stars,
                        place: (x, y) => Offset(width - x, top + y),
                        scale: 1,
                        colorOf: (_, _) => Brand.purple200,
                        opacity: 1,
                      ),
                    ),
                  ),
                  Positioned(right: 12, top: top + 21, child: Art(owl, width: 168)),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: _sheetRadius,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Brand.white,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 30,
            top: top + _sheetTop - 9,
            child: const Art(HootArt.hands, width: 132),
          ),
          Positioned(
            left: 24,
            right: 176,
            top: top + 24,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(title, style: HootText.headingTitle.on(Brand.white)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, maxLines: 2, style: HootText.bodyMD.on(Brand.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String nextRingLabel(DateTime? next, DateTime now) {
  if (next == null) return 'No alarm is on';
  // Round up, so an alarm 30 seconds away reads 1m and not 0m.
  final minutes = (next.difference(now).inSeconds / 60).ceil();
  if (minutes < 1) return 'Ringing now';
  final days = minutes ~/ (24 * 60);
  final hours = minutes ~/ 60 % 24;
  final mins = minutes % 60;
  final parts = [
    if (days > 0) '${days}d',
    if (hours > 0) '${hours}h',
    if (mins > 0 && days == 0) '${mins}m',
  ];
  return 'Next rings in ${parts.join(' ')}';
}
