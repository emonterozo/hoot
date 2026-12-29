import 'package:alarm/alarm.dart' as phone;
import 'package:flutter/foundation.dart';
import 'package:hoot/core/daos/alarm_dao.dart';
import 'package:hoot/core/daos/user_settings_dao.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/theme/brand.dart';
import 'package:permission_handler/permission_handler.dart';

class AlarmScheduler {
  AlarmScheduler(this._dao, this._userSettingsDao);

  final AlarmDao _dao;
  final UserSettingsDao _userSettingsDao;

  static const _hootSound = 'assets/audio/hoot-ringtone.mp3';

  // An alarm this close to now may be ringing or snoozed.
  static const _inProgress = Duration(minutes: 30);

  // Stands in for the weekday of an alarm that rings only once.
  static const _once = 0;

  Future<void> _last = Future.value();

  // Call once, before runApp.
  Future<void> init() async {
    await phone.Alarm.init();
    await phone.Alarm.setWarningNotificationOnKill(
      'Your HOOT alarm may not ring',
      'Open HOOT again so it can wake you up.',
    );
    await syncAll();
    await updateSound();
  }

  Future<void> updateSound() => _inOrder(() async {
    final sound = await _sound();
    for (final set in await phone.Alarm.getAlarms()) {
      if (set.assetAudioPath == sound) continue;
      if (await phone.Alarm.isRinging(set.id)) continue;
      final alarm = await _dao.getAlarm(alarmIdOf(set.id));
      if (alarm == null) continue;
      await _schedule(alarm, set.id % 10, at: set.dateTime);
    }
  });

  Future<String?> _sound() async {
    final settings = await _userSettingsDao.getSettings();
    return settings?.enableSound ?? true ? _hootSound : null;
  }

  // Call after an alarm is beaten. An alarm without repeat days is switched
  // off, and any other alarm waits for its next day.
  Future<bool> complete(int alarmId) async {
    final alarm = await _dao.getAlarm(alarmId);
    if (alarm != null && alarm.repeatDays.isEmpty) await _dao.setIsEnabled(alarmId, false);
    return sync(alarmId);
  }

  // Call after an alarm is added, edited, switched or deleted. It also stops
  // the alarm if it's ringing.
  //
  // Returns false if the alarm is on but might not ring, because the phone
  // refused it or a permission is missing.
  Future<bool> sync(int alarmId) => _inOrder(() async {
    for (final set in await phone.Alarm.getAlarms()) {
      if (alarmIdOf(set.id) == alarmId) await phone.Alarm.stop(set.id);
    }
    final alarm = await _dao.getAlarm(alarmId);
    if (alarm == null || !alarm.isEnabled) return true;

    final allowed = await _askPermission();
    var scheduled = true;
    for (final day in _daysOf(alarm)) {
      if (!await _schedule(alarm, day)) scheduled = false;
    }
    // Otherwise a refused alarm looks on, but the phone has nothing to ring.
    if (!scheduled && alarm.repeatDays.isEmpty) await _dao.setIsEnabled(alarmId, false);
    return allowed && scheduled;
  });

  // Fixes anything that changed while the app was closed. Alarms that are
  // ringing or snoozed are left alone.
  Future<void> syncAll() => _inOrder(() async {
    final now = DateTime.now();
    final alarms = await _dao.watchAlarms().first;
    final extra = {for (final set in await phone.Alarm.getAlarms()) set.id: set.dateTime};
    for (final alarm in alarms.where((alarm) => alarm.isEnabled)) {
      for (final day in _daysOf(alarm)) {
        final current = extra.remove(_phoneId(alarm.id, day));
        if (current != null &&
            (current == nextRingOn(day, alarm.timeOfDay, now) ||
                current.difference(now).abs() < _inProgress)) {
          continue;
        }
        // The phone keeps an alarm until it has rung, so this one is done.
        if (day == _once && (current == null || current.isBefore(now))) {
          if (current != null) await phone.Alarm.stop(_phoneId(alarm.id, day));
          await _dao.setIsEnabled(alarm.id, false);
          continue;
        }
        await _schedule(alarm, day);
      }
    }
    for (final id in extra.keys) {
      await phone.Alarm.stop(id);
    }
  });

  // The database id of the alarm behind a phone alarm.
  static int alarmIdOf(int phoneId) => phoneId ~/ 10;

  static List<int> _daysOf(AlarmData alarm) =>
      alarm.repeatDays.isEmpty ? const [_once] : alarm.repeatDays;

  static int _phoneId(int alarmId, int day) => alarmId * 10 + day;

  Future<bool> _schedule(AlarmData alarm, int day, {DateTime? at}) async {
    final sound = await _sound();
    try {
      return await phone.Alarm.set(
        alarmSettings: _settings(alarm, day, sound).copyWith(dateTime: at),
      );
    } on Exception catch (error) {
      debugPrint('Could not schedule alarm ${alarm.id}: $error');
      return false;
    }
  }

  phone.AlarmSettings _settings(AlarmData alarm, int day, String? sound) => phone.AlarmSettings(
    id: _phoneId(alarm.id, day),
    dateTime: nextRingOn(day, alarm.timeOfDay, DateTime.now()),
    // Null plays the phone's own alarm sound.
    assetAudioPath: sound,
    loopAudio: true,
    vibrate: true,
    allowSameSecondScheduling: true,
    warningNotificationOnKill: defaultTargetPlatform == TargetPlatform.iOS,
    androidFullScreenIntent: true,
    // Swiping the app or its notification away must not beat the alarm.
    androidStopAlarmOnTermination: false,
    volumeSettings: phone.VolumeSettings.fade(
      volume: .8,
      fadeDuration: const Duration(seconds: 5),
      volumeEnforced: true,
    ),
    notificationSettings: phone.NotificationSettings(
      title: alarm.name.isEmpty ? 'Hoot Call' : alarm.name,
      body: 'Open HOOT and finish your challenge to turn off the alarm.',
      icon: 'ic_notification',
      iconColor: Brand.purple500,
      androidStopAlarmOnDismiss: false,
    ),
  );

  Future<bool> _askPermission() async {
    final notifications = await Permission.notification.request();
    if (defaultTargetPlatform == TargetPlatform.android &&
        await Permission.scheduleExactAlarm.isDenied) {
      final exact = await Permission.scheduleExactAlarm.request();
      if (!exact.isGranted) return false;
    }
    return notifications.isGranted;
  }

  // Runs one change at a time, so quick taps on a switch can't overlap.
  Future<T> _inOrder<T>(Future<T> Function() change) {
    final result = _last.then((_) => change());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}

// The first time after [now] that falls on [day], where 1 is Monday and 0 is
// any day.
// [timeOfDay] is minutes after midnight.
DateTime nextRingOn(int day, int timeOfDay, DateTime now) {
  DateTime inDays(int days) =>
      DateTime(now.year, now.month, now.day + days, timeOfDay ~/ 60, timeOfDay % 60);
  final wait = day == 0 ? 0 : (day - now.weekday) % 7;
  final ring = inDays(wait);
  return ring.isAfter(now) ? ring : inDays(wait + (day == 0 ? 1 : 7));
}
