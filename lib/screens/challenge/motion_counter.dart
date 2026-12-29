import 'dart:math';

/// Counts shakes or steps from the phone's motion sensor.
abstract class MotionCounter {
  static const _gravity = 9.81;

  /// The strength of a motion reading in g. A phone lying still reads 1.
  static double strength(double x, double y, double z) => sqrt(x * x + y * y + z * z) / _gravity;

  /// Takes the reading at [time], and returns how many shakes or steps it adds.
  int add(double strength, Duration time);
}

/// Counts hard shakes.
class ShakeCounter implements MotionCounter {
  /// How hard a shake must be, in g. Raise it if shaking feels too easy.
  static const _hard = 2.2;
  static const _calm = 1.5;
  static const _shortest = Duration(milliseconds: 250);

  Duration? _last;
  var _isReady = true;

  @override
  int add(double strength, Duration time) {
    if (strength < _calm) _isReady = true;
    if (!_isReady || strength < _hard) return 0;
    if (_last case final last? when time - last < _shortest) return 0;
    _isReady = false;
    _last = time;
    return 1;
  }
}

/// Counts steps while the phone is in someone's hand or pocket.
///
/// Steps count from the fourth one in a row at walking speed, and then the
/// first ones count too. That way a bump, a shake or the buzzing of the alarm
/// doesn't count as walking.
class StepCounter implements MotionCounter {
  /// How far the smoothed reading must go up and down, in g. Lower these if
  /// steps are missed, and raise them if steps count while standing still.
  static const _up = .05;
  static const _down = .04;
  static const _tooHard = 2.0;
  static const _shortest = Duration(milliseconds: 300);
  static const _longest = Duration(milliseconds: 1200);
  static const _inARow = 4;

  /// Three rounds of smoothing, each over this many seconds.
  static const _smoothing = .08;
  final _smooth = [1.0, 1.0, 1.0];

  Duration? _time;
  Duration? _lastStep;
  Duration? _lastShake;
  var _row = 0;
  var _isReady = true;

  @override
  int add(double strength, Duration time) {
    final previous = _time ?? time;
    _time = time;
    final seconds = (time - previous).inMicroseconds / Duration.microsecondsPerSecond;
    var value = strength;
    for (var i = 0; i < _smooth.length; i++) {
      value = _smooth[i] += (value - _smooth[i]) * min(1, seconds / _smoothing);
    }

    if (strength > _tooHard) _lastShake = time;
    if (value < 1 - _down) _isReady = true;
    if (!_isReady || value < 1 + _up) return 0;
    final gap = _lastStep == null ? null : time - _lastStep!;
    if (gap != null && gap < _shortest) return 0;

    _isReady = false;
    _lastStep = time;
    final shake = _lastShake;
    if (shake != null && time - shake < _longest) {
      _row = 0;
      return 0;
    }
    _row = gap != null && gap <= _longest ? _row + 1 : 1;
    return _row < _inARow
        ? 0
        : _row == _inARow
        ? _inARow
        : 1;
  }
}
