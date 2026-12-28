import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/history_card.dart';

String weekdayShort(int weekday) => days[weekday - 1];
String weekdayFull(int weekday) => fullDays[weekday - 1];

String greeting(DateTime now) => switch (now.hour) {
  < 12 => 'Good morning',
  < 18 => 'Good afternoon',
  _ => 'Good evening',
};

String longDate(DateTime d) => '${weekdayFull(d.weekday)}, ${months[d.month - 1]} ${d.day}';

String shortDate(DateTime d) => '${weekdayShort(d.weekday)}, ${months[d.month - 1]} ${d.day}';

String formatTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour >= 12 ? 'PM' : 'AM';

  return '$hour:$minute $period';
}

String formatDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;

  return seconds > 0 ? '${minutes}m ${seconds}s' : '${minutes}m';
}

HistoryStatus getHistoryStatus(Duration duration) {
  if (duration >= const Duration(minutes: 30)) {
    return HistoryStatus.dismissed;
  }

  if (duration > const Duration(minutes: 5)) {
    return HistoryStatus.slow;
  }

  return HistoryStatus.onTime;
}

({HootArt art, int max, int min, String name, int step, String suffix})? getChallenge(int id) =>
    challenges[id];

int randomCount(int challengeId) {
  final c = challenges[challengeId]!;
  return c.min + Random().nextInt((c.max - c.min) ~/ c.step + 1) * c.step;
}

class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) {
    return (jsonDecode(fromDb) as List).cast<String>();
  }

  @override
  String toSql(List<String> value) {
    return jsonEncode(value);
  }
}

DateTime? nextRing(List<AlarmData> alarms, DateTime now) {
  DateTime? soonest;
  for (final alarm in alarms) {
    if (!alarm.isEnabled) continue;
    // Day 7 covers an alarm that already rang today and repeats next week.
    for (var i = 0; i <= 7; i++) {
      final ring = DateTime(
        now.year,
        now.month,
        now.day + i,
        alarm.timeOfDay ~/ 60,
        alarm.timeOfDay % 60,
      );
      // An alarm without repeat days rings once, on the first day it can.
      final onDay = alarm.repeatDays.isEmpty || alarm.repeatDays.contains(ring.weekday);
      if (onDay && ring.isAfter(now)) {
        if (soonest == null || ring.isBefore(soonest)) soonest = ring;
        break;
      }
    }
  }
  return soonest;
}
