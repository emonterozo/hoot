import 'dart:async';

import 'package:drift/drift.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/screens/challenge/math_challenge.dart';
import 'package:hoot/screens/challenge/motion_challenge.dart';
import 'package:hoot/screens/challenge/scan_challenge.dart';
import 'package:hoot/screens/challenge/success_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Shows the challenge with this id from the `challenges` map. When it's beaten
/// it returns true and makes way for the [SuccessScreen]. It returns null when
/// the user goes back.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({
    super.key,
    required this.challengeId,
    required this.count,
    required this.rangAt,
  });

  final int challengeId;

  /// How many problems, scans, shakes or steps it takes.
  final int count;

  /// When the alarm first rang.
  final DateTime rangAt;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  static const _math = 1;

  late var _id = widget.challengeId;
  late var _count = widget.count;

  /// Why the challenge changed to Solve math by itself, if it did.
  String? _mathIntro;

  @override
  void initState() {
    super.initState();
    // A walk has no taps, so the screen would turn off halfway.
    unawaited(WakelockPlus.enable());
  }

  @override
  void dispose() {
    unawaited(WakelockPlus.disable());
    super.dispose();
  }

  Future<void> _finish() async {
    if (!mounted) return;
    final database = context.read<AppDatabase>();
    final time = DateTime.now().difference(widget.rangAt);
    await database.historyDao.addHistory(
      HistoryCompanion.insert(
        scheduledAt: widget.rangAt,
        completedAt: DateTime.now(),
        challengeId: _id,
        challengeCount: Value(_count),
      ),
    );
    // ignore: use_build_context_synchronously
    Navigator.of(context).pushReplacement(SuccessScreen.route(time), result: true);
  }

  /// A way out when the camera or the motion sensor doesn't work, so nobody is
  /// stuck with a ringing alarm.
  void _switchToMath([String? intro]) {
    if (!mounted) return;
    setState(() {
      _id = _math;
      _count = randomCount(_math);
      _mathIntro = intro;
    });
  }

  @override
  Widget build(BuildContext context) => switch (_id) {
    2 => ScanChallenge(count: _count, onDone: _finish, onSolveMath: _switchToMath),
    3 || 4 => MotionChallenge(
      motion: _id == 3 ? Motion.shake : Motion.walk,
      count: _count,
      onDone: _finish,
      onUnavailable: () => _switchToMath("HOOT can't sense movement, so solve these instead."),
    ),
    _ => MathChallenge(count: _count, intro: _mathIntro, onDone: _finish),
  };
}
