import 'dart:async';

import 'package:alarm/alarm.dart' as phone;
import 'package:drift/drift.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/screens/challenge/challenge_screen.dart';
import 'package:hoot/screens/ring/ring_screen.dart';
import 'package:hoot/widgets/snooze_snack_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class RingListener extends StatefulWidget {
  const RingListener({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<RingListener> createState() => _RingListenerState();
}

class _RingListenerState extends State<RingListener> {
  Route<bool>? _challenge;
  static const _snoozeLength = Duration(minutes: 5);
  static const _snoozeLimit = 3;

  late final StreamSubscription<void> _subscription;
  final _snoozes = <int, int>{};
  final _rangAt = <int, DateTime>{};
  phone.AlarmSettings? _ringing;
  Route<void>? _route;

  @override
  void initState() {
    super.initState();
    _subscription = phone.Alarm.ringing.listen((set) => _show(set.alarms.firstOrNull));
  }

  @override
  void dispose() {
    // ignore: discarded_futures
    _subscription.cancel();
    super.dispose();
  }

  void _show(phone.AlarmSettings? ringing) {
    if (ringing?.id == _ringing?.id) return;
    _ringing = ringing;
    final navigator = widget.navigatorKey.currentState!;
    if (_challenge case final challenge? when challenge.isActive) {
      navigator.removeRoute(challenge);
    }
    if (_route case final route?) {
      // Fades out when the alarm stops. removeRoute would close it instantly.
      if (ringing == null && route.isCurrent) {
        navigator.pop();
      } else if (route.isActive) {
        navigator.removeRoute(route);
      }
    }
    _route = null;
    if (ringing == null) return;
    ScaffoldMessenger.of(navigator.context).removeCurrentSnackBar();

    final snoozes = _snoozes[ringing.id] ?? 0;
    if (snoozes == 0) {
      final now = DateTime.now();
      _rangAt[ringing.id] = ringing.dateTime.isAfter(now) ? now : ringing.dateTime;
    }
    final route = _route = PageRouteBuilder<void>(
      fullscreenDialog: true,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      // Its own messenger keeps the app's snackbars off this screen.
      pageBuilder: (_, _, _) => ScaffoldMessenger(
        child: RingScreen(
          onStartChallenge: () => _startChallenge(ringing),
          onDismiss: () => _dismiss(ringing),
          onSnooze: snoozes < _snoozeLimit ? () => _snooze(ringing) : null,
        ),
      ),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
        child: child,
      ),
    );
    navigator.push(route);
  }

  Future<void> _dismiss(phone.AlarmSettings ringing) async {
    final database = context.read<AppDatabase>();
    final scheduler = context.read<AlarmScheduler>();
    _snoozes.remove(ringing.id);
    await scheduler.complete(AlarmScheduler.alarmIdOf(ringing.id));
    await database.historyDao.addHistory(
      HistoryCompanion.insert(
        scheduledAt: _rangAt[ringing.id]!,
        completedAt: DateTime.now(),
        challengeId: 5,
        challengeCount: Value(0),
      ),
    );
  }

  Future<void> _snooze(phone.AlarmSettings ringing) async {
    _snoozes.update(ringing.id, (count) => count + 1, ifAbsent: () => 1);
    final until = DateTime.now().add(_snoozeLength);
    final snoozed = await phone.Alarm.set(alarmSettings: ringing.copyWith(dateTime: until));
    final home = widget.navigatorKey.currentContext;
    if (!snoozed || home == null || !home.mounted) return;
    showSnoozeSnackBar(home, until);
  }

  Future<void> _startChallenge(phone.AlarmSettings ringing) async {
    final scheduler = context.read<AlarmScheduler>();
    final dao = context.read<AppDatabase>().alarmDao;
    final alarmId = AlarmScheduler.alarmIdOf(ringing.id);

    final alarm = await dao.getAlarm(alarmId);

    if (_ringing?.id != ringing.id || (_challenge?.isActive ?? false)) return;

    if (alarm != null) {
      final route = _challenge = MaterialPageRoute<bool>(
        builder: (_) => ChallengeScreen(
          challengeId: alarm.challengeId,
          count: alarm.challengeCount,
          rangAt: _rangAt[ringing.id]!,
        ),
      );
      final beaten = await widget.navigatorKey.currentState!.push(route);
      // The user went back, so the alarm keeps ringing.
      if (beaten != true) return;
    }

    _snoozes.remove(ringing.id);
    await scheduler.complete(alarmId);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
