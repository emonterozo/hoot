import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/add_button.dart';
import 'package:hoot/widgets/alarm_card.dart';
import 'package:hoot/widgets/alarm_form.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AlarmTab extends StatefulWidget {
  const AlarmTab({super.key});

  static const pageSize = 20;

  @override
  State<AlarmTab> createState() => _AlarmTabState();
}

class _AlarmTabState extends State<AlarmTab> {
  // How close to the end, in pixels, the next page starts loading.
  static const _loadMoreExtent = 200.0;

  var _limit = AlarmTab.pageSize;
  late Stream<List<AlarmData>> _alarm = _watch();

  Stream<List<AlarmData>> _watch() =>
      context.read<AppDatabase>().alarmDao.watchAlarms(limit: _limit);

  bool _onScroll(ScrollNotification notification, int loaded) {
    // Fewer records than the limit means a page is still loading or none are left.
    if (loaded >= _limit && notification.metrics.extentAfter < _loadMoreExtent) {
      setState(() {
        _limit += AlarmTab.pageSize;
        _alarm = _watch();
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return StreamBuilder<List<AlarmData>>(
      stream: _alarm,
      builder: (context, snapshot) {
        final List<AlarmData> alarms = snapshot.data ?? [];
        // The loaded records stay on screen while the next page loads.
        final loading = !snapshot.hasData && !snapshot.hasError;

        final now = DateTime.now();
        final next = nextRing(alarms, now);

        return Stack(
          children: [
            Column(
              children: [
                TabHeader(
                  'Alarms',
                  subtitle: next == null
                      ? "No alarms on. HOOT's napping."
                      : nextRingLabel(next, now),
                  owl: next == null ? HootArt.owlAsleep : HootArt.owlOneEyeOpen,
                ),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : _list(alarms, EdgeInsets.fromLTRB(24, 12, 24, bottom + 24)),
                ),
              ],
            ),
            Positioned(
              right: 24,
              bottom: bottom + 24,
              child: AddButton(onPressed: () => showAlarmForm(context)),
            ),
          ],
        );
      },
    );
  }

  Widget _list(List<AlarmData> alarms, EdgeInsets padding) {
    if (alarms.isEmpty) {
      return Center(
        child: EmptyState(
          title: 'No alarms yet',
          message: 'Tap + to add one, and HOOT will get you up.',
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) => _onScroll(notification, alarms.length),
      child: ListView.separated(
        padding: padding,
        itemCount: alarms.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => _card(alarms[index]),
      ),
    );
  }

  Widget _card(AlarmData alarm) {
    final id = alarm.isRandom ? 0 : alarm.challengeId;
    final challenge = getChallenge(id);

    return AlarmCard(
      timeOfDay: alarm.timeOfDay,
      name: alarm.name.isEmpty ? 'Rise and Hoot' : alarm.name,
      repeatDays: alarm.repeatDays,
      challengeId: id,
      challenge: alarm.isRandom ? 'Random challenge' : challenge!.name,
      isEnabled: alarm.isEnabled,
      onChanged: (on) async {
        final scheduler = context.read<AlarmScheduler>();
        await context.read<AppDatabase>().alarmDao.setIsEnabled(alarm.id, on);
        await scheduler.sync(alarm.id);
      },
      onTap: () async {
        await showAlarmForm(context, alarm: alarm);
      },
    );
  }
}
