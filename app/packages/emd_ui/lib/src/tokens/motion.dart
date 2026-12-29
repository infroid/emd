import 'package:flutter/widgets.dart';

/// One set of timings and two curves. A press takes 120 ms, a page 560, a sheet 620 to come and 320 to go.
abstract final class EmdMotion {
  static const press = Duration(milliseconds: 120);
  static const settleTime = Duration(milliseconds: 220);
  static const move = Duration(milliseconds: 420);
  static const roll = Duration(milliseconds: 560);
  static const page = Duration(milliseconds: 560);
  static const pageBack = Duration(milliseconds: 460);
  static const sheet = Duration(milliseconds: 620);
  static const sheetOut = Duration(milliseconds: 320);

  /// With reduced motion a page or a sheet fades instead.
  static const fade = Duration(milliseconds: 140);

  /// A page or a sheet that has just opened takes no taps for this long: the second tap of a double tap would land on it.
  static const guard = Duration(milliseconds: 400);

  static const settle = Cubic(.22, .9, .24, 1);
  static const run = Cubic(.36, .12, .3, 1);
  static const leave = Cubic(.5, 0, .8, .6);
  static const Curve spring = _Spring();
}

/// The soft spring of the material: 6 % too far, then back.
class _Spring extends Curve {
  const _Spring();
  static const _at = [0.0, .03, .06, .10, .15, .20, .25, .30, .35, .40, .46, .52, .60, .70, .80, 1.0];
  static const _v = [0.0, .034, .118, .275, .491, .688, .844, .953, 1.02, 1.053, 1.063, 1.055, 1.033, 1.011, .999, 1.0];

  @override
  double transformInternal(double t) {
    var i = 1;
    while (_at[i] < t) {
      i++;
    }
    final share = (t - _at[i - 1]) / (_at[i] - _at[i - 1]);
    return _v[i - 1] + (_v[i] - _v[i - 1]) * share;
  }
}
