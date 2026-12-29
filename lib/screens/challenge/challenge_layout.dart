import 'dart:math';

import 'package:flutter/services.dart';
import 'package:hoot/screens/ring/ring_screen.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:material_ui/material_ui.dart';

/// What every challenge shares: the night sky, the back button, the ringing
/// pill and the title, with [art] in the middle and a white [sheet] below.
class ChallengeLayout extends StatefulWidget {
  const ChallengeLayout({
    super.key,
    required this.title,
    required this.art,
    required this.sheet,
    this.stillRinging = true,
  });

  final String title;

  /// Builds the art for the space between the title and the sheet. It's drawn
  /// over the sheet, so the owl can hold on to its edge.
  final Widget Function(Size space) art;
  final Widget sheet;
  final bool stillRinging;

  @override
  State<ChallengeLayout> createState() => _ChallengeLayoutState();
}

class _ChallengeLayoutState extends State<ChallengeLayout> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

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
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightStatusBar,
      child: Scaffold(
        backgroundColor: Brand.purple900,
        // Very large text would push the challenge off the screen.
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: Stack(
            children: [
              Positioned.fill(child: _Sky(top: top)),
              // Bottom first, so the art is drawn over the sheet.
              Column(
                verticalDirection: VerticalDirection.up,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  widget.sheet,
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: top + 110),
                      child: LayoutBuilder(builder: (_, box) => widget.art(box.biggest)),
                    ),
                  ),
                ],
              ),
              Positioned(left: 24, right: 24, top: top + 6, child: _header(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Column(
    children: [
      Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              tooltip: 'Back to alarm',
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tight(const Size.square(44)),
              style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              icon: const CircleAvatar(
                radius: 20,
                backgroundColor: Brand.purple600,
                child: Art.icon(HootArt.iconBack, color: Brand.white),
              ),
            ),
          ),
          if (widget.stillRinging) RingingPill(pulse: _pulse, label: 'Still ringing'),
        ],
      ),
      const SizedBox(height: 8),
      Semantics(
        header: true,
        child: Text(
          widget.title,
          textAlign: TextAlign.center,
          style: HootText.headingTitle.on(Brand.white),
        ),
      ),
    ],
  );
}

/// The big sound waves and the stars.
class _Sky extends StatelessWidget {
  const _Sky({required this.top});

  final double top;

  /// Star positions, with y measured from the bottom of the status bar.
  static const List<Star> _stars = [
    (x: 36, y: 80, r: 7),
    (x: 84, y: 114, r: 2.5),
    (x: 366, y: 74, r: 6),
    (x: 322, y: 120, r: 2.5),
    (x: 22, y: 174, r: 2.5),
    (x: 380, y: 164, r: 2.5),
    (x: 30, y: 254, r: 5),
    (x: 374, y: 268, r: 6),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final center = Offset(width / 2, top + 260);
    final scale = max(1.0, width / 402);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Ring(center: center, radius: 320 * scale, color: Brand.purple800),
        Ring(center: center, radius: 214 * scale, color: Brand.purple700),
        Positioned.fill(
          child: CustomPaint(
            painter: NightSky(
              stars: _stars,
              place: (x, y) => Offset(x * width / 402, top + y),
              scale: 1,
              colorOf: (_, _) => Brand.purple200,
              opacity: 1,
            ),
          ),
        ),
      ],
    );
  }
}

/// The white sheet at the bottom of a challenge.
class ChallengeSheet extends StatelessWidget {
  const ChallengeSheet({super.key, required this.child, this.waves = false});

  final Widget child;

  /// Whether to draw soft sound waves in the top right corner.
  final bool waves;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      color: Brand.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    child: waves
        ? LayoutBuilder(
            builder: (_, box) => Stack(
              children: [
                for (final (radius, color) in [(116.0, Brand.purple50), (66.0, Brand.purple100)])
                  Ring(center: Offset(box.maxWidth - 30, 0), radius: radius, color: color),
                child,
              ],
            ),
          )
        : child,
  );
}

/// One bar for each problem or scan: green when done, purple for the current
/// one.
class ChallengeBars extends StatelessWidget {
  const ChallengeBars({super.key, required this.count, required this.done});

  final int count;
  final int done;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (var i = 0; i < count; i++)
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 10,
            decoration: BoxDecoration(
              color: i < done
                  ? Brand.green600
                  : i == done
                  ? Brand.purple500
                  : Brand.purple100,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
    ],
  );
}

final challengeLabel = HootText.labelMD.copyWith(fontSize: 16, height: 22 / 16);
