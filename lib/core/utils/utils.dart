import 'dart:convert';

import 'package:drift/drift.dart';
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

({HootArt art, String name, String suffix})? getChallenge(int id) => challenges[id];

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
