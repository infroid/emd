import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'body_part.dart';
import 'heartbeat.dart';
import 'spring.dart';

/// Where everything in the body is at this moment and where it is going. No drawing here, so every rule of movement can be tested.
///
/// The rules: a thing moves from where it is to where it goes. It follows the finger. It can be turned round at any moment.
class BodyMotion extends ChangeNotifier {
  BodyMotion({this.pulse = const Pulse.none(), this.reduced = false}) : beat = Heartbeat(bpm: pulse.bpm);

  final Pulse pulse;

  /// The person asked their phone for less movement: everything is at its goal at once, and the view fades instead.
  bool reduced;

  final Heartbeat beat;

  /// How far the body is turned, in radians. 0 is the front, grows when the finger goes to the right. A part that is out turns with the
  /// body, so one always knows from which side one looks at it.
  final turn = Spring(0, speed: 7, near: .001);

  /// 0: the skin is closed. 1: one sees the organs.
  final open = Spring(0, speed: 4.6);

  /// For every part, how far it has come out to the viewer, 0 to 1.
  final out = {for (final part in BodyPart.values) part: Spring(0, speed: 6.4, bounce: .16)};

  /// What the page shows: the height of its middle in the body, half of what is seen from top to bottom, both in metres.
  final lookAt = Spring(.9, speed: 5.4), lookHalf = Spring(1, speed: 5.4);

  /// Points at the bottom of the page that a card covers.
  final covered = Spring(0, speed: 6);

  BodyFigure _figure = BodyFigure.one;
  double _shape = .6;

  /// Where the middle of each part lies, in metres from the floor. The model knows.
  Map<BodyPart, double> heights = const {};

  BodyPart? _shown;
  BodyPart? get shown => _shown;
  bool get isOpen => open.target == 1;
  bool _held = false;

  bool get atRest => !_held && beat.still && _all.every((s) => s.atRest);

  /// Something is on its way, apart from the heart that only beats.
  bool get travelling => _held || _all.any((s) => !s.atRest);
  Iterable<Spring> get _all => [turn, open, lookAt, lookHalf, covered, ...out.values];

  /// One sees more of the back than of the front.
  bool get facesAway => math.cos(turn.target) < -.5;

  /// How much a part has gone quiet because another one is out.
  double quiet(BodyPart? part) {
    var most = 0.0;
    for (final MapEntry(:key, :value) in out.entries) {
      if (key != part) most = math.max(most, value.value);
    }
    return most.clamp(0, 1);
  }

  // The finger

  void grab() {
    _held = true;
    turn.hold(turn.value);
    _changed();
  }

  /// The finger went this part of a full turn.
  void drag(double turns) {
    turn.hold(turn.value + turns * 2 * math.pi);
    _changed();
  }

  /// The finger let go, with this speed in turns per second. It runs out by itself, and settles on front, side or back when it is close.
  void release(double turnsPerSecond) {
    _held = false;
    final v = turnsPerSecond * 2 * math.pi,
        end = turn.value + v * .22,
        quarter = (end / (math.pi / 2)).round() * math.pi / 2;
    turn
      ..target = (end - quarter).abs() < .24 ? quarter : end
      ..velocity = v;
    _changed();
  }

  // The keys

  void openUp(bool inside) {
    if (!inside) _putBack();
    open.target = inside ? 1 : 0;
    _look();
    _changed();
  }

  void show(BodyPart part) {
    if (_shown == part) return;
    _putBack();
    _shown = part;
    out[part]!.target = 1;
    open.target = 1;
    _look();
    _changed();
  }

  void back() {
    if (_shown == null) return openUp(false);
    _putBack();
    _look();
    _changed();
  }

  /// To the front or to the back, for people who cannot drag.
  void face({required bool front}) {
    final round = (turn.value / (2 * math.pi)).roundToDouble() * 2 * math.pi;
    turn.target = front ? round : round + (turn.value >= round ? math.pi : -math.pi);
    _changed();
  }

  /// What of the page is free, and whose body it is. Called by the view whenever one of them changes.
  void room({required BodyFigure figure, required double shape, required double covered}) {
    final first = lookAt.value == .9 && lookAt.atRest;
    _figure = figure;
    _shape = shape;
    this.covered.target = covered;
    _look();
    if (first) {
      for (final s in [lookAt, lookHalf, this.covered]) {
        s.hold(s.target);
      }
    }
  }

  void _look() {
    final tall = _figure.tall, part = _shown;
    final (at, half, wide) = switch ((part, isOpen)) {
      (null, false) => (tall * .5, tall * .53, .50),
      (null, true) => (tall * .745, tall * .275, .25),
      (final part?, _) => (tall * .745 * .5 + (heights[part] ?? tall * .72) * .5, tall * .23, .20),
    };
    lookAt.target = at;
    lookHalf.target = math.max(half, wide / _shape);
  }

  void _putBack() {
    final part = _shown;
    if (part == null) return;
    out[part]!.target = 0;
    _shown = null;
  }

  /// Tells its listeners once everything has arrived.
  void step(double seconds) {
    final before = travelling;
    for (final s in _all) {
      if (reduced) {
        s.hold(s.target);
      } else {
        s.step(seconds);
      }
    }
    if (!reduced) beat.step(seconds);
    if (before && !travelling) _changed();
  }

  void _changed() => notifyListeners();
}

/// The last pulse the person measured. It decides how the heart beats, so it always comes with its time.
@immutable
class Pulse {
  const Pulse(double this.bpm, {required this.when});
  const Pulse.none() : bpm = null, when = null;
  final double? bpm;
  final String? when;
}
