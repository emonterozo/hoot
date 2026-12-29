import 'dart:async';
import 'dart:math';

import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/screens/challenge/challenge_layout.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/raised_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

enum _Scan { looking, gotOne, sameCode, blocked }

/// Scan [count] different codes. Product barcodes count too, because most homes
/// have more of those than QR codes.
class ScanChallenge extends StatefulWidget {
  const ScanChallenge({
    super.key,
    required this.count,
    required this.onDone,
    required this.onSolveMath,
  });

  final int count;
  final VoidCallback onDone;

  /// Called by the button that shows when HOOT can't use the camera.
  final VoidCallback onSolveMath;

  @override
  State<ScanChallenge> createState() => _ScanChallengeState();
}

class _ScanChallengeState extends State<ScanChallenge> {
  // For QR codes only, add formats: const [BarcodeFormat.qrCode].
  final _camera = MobileScannerController();
  final _codes = <String>{};
  var _scan = _Scan.looking;
  Timer? _reset;

  @override
  void initState() {
    super.initState();
    _camera.addListener(_checkCamera);
  }

  @override
  void dispose() {
    _reset?.cancel();
    _camera.removeListener(_checkCamera);
    unawaited(_camera.dispose());
    super.dispose();
  }

  /// Offers math when the camera doesn't work, and scanning when it does again.
  void _checkCamera() {
    final isBlocked = _camera.value.error != null;
    final wasBlocked = _scan == _Scan.blocked;
    if (isBlocked == wasBlocked || (!isBlocked && !_camera.value.isRunning)) {
      return;
    }
    // The camera can report this in the middle of a build.
    scheduleMicrotask(() {
      if (!mounted) return;
      _reset?.cancel();
      setState(() => _scan = isBlocked ? _Scan.blocked : _Scan.looking);
    });
  }

  void _onDetect(BarcodeCapture capture) {
    // Take one code at a time, and give people time to read what happened.
    if (_scan != _Scan.looking) return;
    final codes = capture.barcodes.map((code) => code.rawValue).nonNulls;
    if (codes.isEmpty) return;
    final fresh = codes.where((code) => !_codes.contains(code)).firstOrNull;
    setState(() {
      if (fresh == null) {
        _scan = _Scan.sameCode;
      } else {
        _codes.add(fresh);
        _scan = _Scan.gotOne;
      }
    });
    final isDone = _codes.length == widget.count;
    _reset = Timer(Duration(milliseconds: isDone ? 1200 : 2500), () {
      if (isDone) return widget.onDone();
      setState(() => _scan = _Scan.looking);
    });
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.count - _codes.length;
    final (title, text, hint) = switch (_scan) {
      _Scan.looking => (
        'Find a QR code',
        'Get up and point your camera at one.\n'
            'Each scan needs a different code.',
        'Try food packs or gadget boxes',
      ),
      _Scan.gotOne when left == 0 => (
        'Got it!',
        'That was the last one.\nYour alarm is turning off.',
        'All done',
      ),
      _Scan.gotOne => (
        'Got it!',
        'Now find a different one.\nTry another room!',
        '$left more to go',
      ),
      _Scan.sameCode => (
        'Same code again',
        'You already scanned that one.\nLook for a different code.',
        "That one doesn't count twice",
      ),
      _Scan.blocked => (
        "Can't use the camera",
        'No problem! Solve some math instead,\nand your alarm will turn off.',
        '',
      ),
    };
    return ChallengeLayout(
      title: challenges[2]!.name,
      art: _view,
      sheet: ChallengeSheet(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            22,
            24,
            max(MediaQuery.paddingOf(context).bottom + 24, 24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${_codes.length} of ${widget.count} scanned', style: HootText.headingMD),
              const SizedBox(height: 12),
              ChallengeBars(count: widget.count, done: _codes.length),
              const SizedBox(height: 18),
              Semantics(liveRegion: true, child: Text(title, style: HootText.headingLG)),
              const SizedBox(height: 6),
              Text(text, style: HootText.bodyLG.on(Brand.grey500)),
              if (_scan == _Scan.blocked)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: RaisedButton(
                    onPressed: widget.onSolveMath,
                    color: Brand.purple500,
                    edgeColor: Brand.purple700,
                    child: Text('Solve math instead', style: HootText.actionLG.on(Brand.white)),
                  ),
                )
              // Very short screens need the room for the camera.
              else if (MediaQuery.sizeOf(context).height >= 600)
                Padding(padding: const EdgeInsets.only(top: 20), child: _hint(hint)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hint(String text) {
    final (art, background, color, textColor) = switch (_scan) {
      _Scan.looking => (HootArt.challengeScan, Brand.purple50, Brand.purple600, Brand.purple900),
      _Scan.gotOne => (HootArt.iconCheck, Brand.green100, Brand.green700, Brand.green800),
      _Scan.sameCode ||
      _Scan.blocked => (HootArt.iconAlert, Brand.orange100, Brand.orange700, Brand.orange700),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      constraints: const BoxConstraints(minHeight: 68),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(24)),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(16)),
            child: Art.icon(art, color: color),
          ),
          Expanded(child: Text(text, style: challengeLabel.on(textColor))),
        ],
      ),
    );
  }

  /// The camera, with the owl peeking over the sheet in front of it.
  Widget _view(Size space) {
    final (owl, showing) = switch (_scan) {
      _Scan.looking => (HootArt.owlThinking, 62.5),
      _Scan.gotOne => (HootArt.owlCheering, 80.0),
      _Scan.sameCode || _Scan.blocked => (HootArt.owlStop, 62.5),
    };
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 24,
          right: 24,
          top: 0,
          bottom: 24,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Brand.purple950,
              borderRadius: BorderRadius.circular(32),
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Brand.purple300, width: 3),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _camera,
                  onDetect: _onDetect,
                  placeholderBuilder: (_) => const SizedBox(),
                  errorBuilder: (_, _) => const SizedBox(),
                ),
                if (_scan != _Scan.blocked)
                  CustomPaint(
                    painter: _FramePainter(switch (_scan) {
                      _Scan.looking => Brand.white,
                      _Scan.gotOne => Brand.green200,
                      _Scan.sameCode || _Scan.blocked => Brand.orange400,
                    }),
                  ),
                if (_scan == _Scan.gotOne) const _Badge(HootArt.iconCheck, color: Brand.green600),
                if (_scan == _Scan.blocked) const _Badge(HootArt.iconAlert, color: Brand.orange700),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: ClipRect(
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  right: 28,
                  top: space.height - showing,
                  child: Art(owl, width: 100),
                ),
              ],
            ),
          ),
        ),
        if (_scan == _Scan.looking)
          Positioned(
            right: 38.7,
            top: space.height - 5.4,
            child: const Art(HootArt.hands, width: 78.6),
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, {required this.color});

  final HootArt icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: CircleAvatar(
      radius: 34,
      backgroundColor: color,
      child: Art(icon, width: 48, color: Brand.white),
    ),
  );
}

/// The four corners that show where to hold the code.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final side = min(160.0, size.height - 48);
    if (side < 40) return;
    final box = Rect.fromCenter(center: size.center(Offset.zero), width: side, height: side);
    const radius = 18.0;
    final length = side * .21;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final (corner, x, y) in [
      (box.topLeft, 1, 1),
      (box.topRight, -1, 1),
      (box.bottomLeft, 1, -1),
      (box.bottomRight, -1, -1),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + y * length)
          ..lineTo(corner.dx, corner.dy + y * radius)
          ..quadraticBezierTo(corner.dx, corner.dy, corner.dx + x * radius, corner.dy)
          ..lineTo(corner.dx + x * length, corner.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.color != color;
}
