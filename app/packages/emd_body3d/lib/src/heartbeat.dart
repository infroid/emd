import 'dart:math' as math;

/// The only thing in the body that moves by itself: the heart, at the last pulse the person measured.
///
/// Nobody measured one, or it is too far off to be right ([bpm] null): it stays still. The app never makes up a pulse.
class Heartbeat {
  Heartbeat({this.bpm});

  double? bpm;
  double _at = 0;

  bool get still => bpm == null || bpm! < 30 || bpm! > 220;

  void step(double seconds) {
    if (still) {
      _at = 0;
      return;
    }
    _at = (_at + seconds * bpm! / 60) % 1;
  }

  /// Seconds since this beat began.
  double get _since => still ? 0 : _at * 60 / bpm!;

  /// How far the upper rooms have drawn together, 0 to 1. They go first.
  double get upper => still ? 0 : _squeeze(_since, .0, .09, .14);

  /// How far the lower rooms have drawn together, 0 to 1. Short to close, slower to open, as in a real beat.
  double get lower => still ? 0 : _squeeze(_since, .13, .13, math.min(.26, 60 / bpm! - .27));

  static double _squeeze(double t, double from, double close, double open) {
    if (t < from || t > from + close + open) return 0;
    final x = t < from + close ? (t - from) / close : 1 - (t - from - close) / open;
    return x * x * (3 - 2 * x);
  }
}
