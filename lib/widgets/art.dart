import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Every drawing in assets/art, by file name.
enum HootArt {
  owlAsleep('owl-asleep'),
  owlOneEyeOpen('owl-one-eye-open'),
  owlThinking('owl-thinking'),
  owlRunning('owl-running'),
  owlCheering('owl-cheering'),
  owlHooting('owl-hooting'),
  owlStop('owl-stop'),
  hands('prop-hands'),
  phone('prop-phone'),
  qr('prop-qr'),
  sparks('prop-sparks'),
  steps('prop-steps'),
  trail('prop-trail'),
  iconAlarm('icon-alarm'),
  iconBack('icon-back'),
  iconBell('icon-bell'),
  iconCheck('icon-check'),
  iconHistory('icon-history'),
  iconHome('icon-home'),
  iconSettings('icon-settings'),
  iconSnooze('icon-snooze'),
  iconUser('icon-user'),
  iconEdit('icon-edit'),
  iconSound('icon-sound'),
  iconPrivacy('icon-privacy'),
  iconAbout('icon-about'),
  iconNext('icon-next'),
  iconClose('icon-close'),
  iconAlert('icon-alert'),
  iconMail('icon-mail'),
  iconCode('icon-code'),
  challengeMath('challenge-math'),
  challengeScan('challenge-qr-scan'),
  challengeShakePhone('challenge-shake-phone'),
  challengeWalkSteps('challenge-walk-steps'),
  challengeNone('challenge-none'),
  emptyState('empty-state'),
  phoneAwake('phone-awake'),
  phoneAsleep('phone-asleep'),
  morning('morning'),
  owlWaving('owl-waving'),
  settingsNight('settings-night');

  const HootArt(this.file);
  final String file;
  String get path => 'assets/art/$file.svg';

  /// Loads all art up front so nothing pops in during an animation.
  static Future<void> preload() => Future.wait([
    for (final art in values)
      svg.cache.putIfAbsent(
        SvgAssetLoader(art.path).cacheKey(null),
        () => SvgAssetLoader(art.path).loadBytes(null),
      ),
  ]);
}

/// A drawing at [width]. It is decorative, so screen readers skip it.
class Art extends StatelessWidget {
  const Art(this.art, {super.key, required this.width, this.color});

  const Art.icon(this.art, {super.key, required this.color}) : width = 24;

  final HootArt art;
  final double width;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    art.path,
    width: width,
    excludeFromSemantics: true,
    colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}

/// A plain circle placed by its centre inside a [Stack].
class Ring extends StatelessWidget {
  const Ring({super.key, required this.center, required this.radius, required this.color});

  final Offset center;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Positioned(
    left: center.dx - radius,
    top: center.dy - radius,
    width: radius * 2,
    height: radius * 2,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// Status bar icon color for the screen behind it.
const lightStatusBar = SystemUiOverlayStyle.light;
const darkStatusBar = SystemUiOverlayStyle.dark;
