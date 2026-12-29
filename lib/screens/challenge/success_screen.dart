import 'dart:math';

import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/screens/challenge/challenge_layout.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/history_card.dart';
import 'package:hoot/widgets/raised_button.dart';
import 'package:material_ui/material_ui.dart';

/// Shown after a challenge is beaten, with how long it took to wake up.
class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.time});

  /// From when the alarm first rang until the challenge was beaten.
  final Duration time;

  static Route<void> route(Duration time) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, _, _) => SuccessScreen(time: time),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );

  @override
  Widget build(BuildContext context) => ChallengeLayout(
    title: 'Challenge complete!',
    stillRinging: false,
    art: _owl,
    sheet: ChallengeSheet(
      waves: true,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 30, 24, max(MediaQuery.paddingOf(context).bottom, 24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("You're up!", style: HootText.headingTitle),
            const SizedBox(height: 6),
            Text('Your alarm is off.', style: HootText.bodyLG.on(Brand.grey500)),
            const SizedBox(height: 16),
            _result(),
            const SizedBox(height: 22),
            RaisedButton(
              onPressed: () => {Navigator.of(context).pop()},
              color: Brand.purple500,
              edgeColor: Brand.purple700,
              child: Text('Done', style: HootText.actionLG.on(Brand.white)),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _result() {
    final status = getHistoryStatus(time);
    final minutes = time.inMinutes;
    final seconds = time.inSeconds % 60;

    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      decoration: BoxDecoration(
        color: status == HistoryStatus.onTime ? Brand.green100 : Brand.orange100,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(16)),
            child: Art.icon(HootArt.iconCheck, color: status.color),
          ),
          Expanded(
            child: Text(
              minutes == 0 ? '${seconds}s' : '${minutes}m ${seconds}s',
              style: HootText.headingMD,
            ),
          ),
          Text(status.label, style: HootText.labelMD.on(status.color)),
        ],
      ),
    );
  }

  /// The cheering owl pops up while the confetti flies out.
  Widget _owl(Size space) {
    final scale = min(1.0, space.height / 388);
    final center = Offset(space.width / 2, space.height - 200 * scale);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (context, value, _) {
        final t = MediaQuery.disableAnimationsOf(context) ? 1.0 : value;
        final pop = const Interval(0, .6, curve: Curves.easeOutBack).transform(t);
        final fly = const Interval(.2, 1, curve: Curves.easeOutCubic).transform(t);
        final width = 280 * scale * (.7 + .3 * pop);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Ring(center: center, radius: 150 * scale, color: Brand.purple500),
            Ring(center: center, radius: 112 * scale, color: Brand.purple400),
            Positioned.fill(child: CustomPaint(painter: _ConfettiPainter(center, scale, fly))),
            Positioned(
              left: center.dx - width / 2,
              top: center.dy - 115 / 280 * width,
              child: Art(HootArt.owlCheering, width: width),
            ),
          ],
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.center, this.scale, this.progress);

  final Offset center;
  final double scale;

  /// 0 when all pieces are behind the owl, and 1 when they're in place.
  final double progress;

  /// Where each piece ends up, measured from the middle of the owl.
  static const _pieces = [
    (Offset(-131, -170), Brand.orange400),
    (Offset(-81, -210), Brand.purple300),
    (Offset(129, -184), Brand.orange400),
    (Offset(151, -110), Brand.purple300),
    (Offset(-149, -80), Brand.purple300),
    (Offset(85, -220), Brand.purple200),
    (Offset(147, 40), Brand.orange400),
    (Offset(-141, 60), Brand.purple200),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    for (final (i, (place, color)) in _pieces.indexed) {
      final at = center + place * scale * progress;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(i * 47 * pi / 180 * progress)
        ..drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 8, 16), const Radius.circular(4)),
          Paint()..color = color,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.progress != progress || old.center != center || old.scale != scale;
}
