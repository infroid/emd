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

  /// A line runs from the crown to the feet and turns one view into the next: 0 it has not begun, 1 it has arrived.
  final sweep = Spring(1, speed: 3.2, near: .004);
  BodyLayer _from = BodyLayer.skin, _to = BodyLayer.skin;
  BodyLayer? _next;

  /// Over the line one sees the new view, under it still the old one. Both are the same when no line runs.
  BodyLayer get over => sweep.atRest ? _there : _to;
  BodyLayer get under => sweep.atRest ? _there : _from;
  BodyLayer get _there => sweep.target == 1 ? _to : _from;

  /// The view that is chosen, even if it is still on its way.
  BodyLayer get layer => _next ?? _there;

  /// Whether the files of a view have been read. Until then the line waits.
  bool Function(BodyLayer layer) has = (_) => true;

  /// All parts of a view, to choose from a list. Empty until its files have been read.
  List<BodyPart> Function(BodyLayer layer) partsOf = (_) => const [];

  /// How far each part has come out to the viewer, or has lit up, 0 to 1. Two at most: one comes, one goes back.
  final out = <BodyPart, Spring>{};

  /// What the page shows: the height of its middle in the body, half of what is seen from top to bottom, both in metres.
  final lookAt = Spring(.9, speed: 5.4), lookHalf = Spring(1, speed: 5.4);

  /// Points at the bottom of the page that a card covers.
  final covered = Spring(0, speed: 6);

  BodyFigure _figure = BodyFigure.one;
  double _shape = .6;

  BodyPart? _shown;
  BodyPart? get shown => _shown;
  bool _held = false;

  /// How much nearer the person went with two fingers, and how far up or down, in metres.
  double _nearer = 1, _up = 0;
  bool get isNear => _nearer > 1.05;

  bool get atRest => !_held && beat.still && _all.every((s) => s.atRest);

  /// Something is on its way, apart from the heart that only beats.
  bool get travelling => _held || _all.any((s) => !s.atRest);
  Iterable<Spring> get _all => [turn, sweep, lookAt, lookHalf, covered, ...out.values];

  /// One sees more of the back than of the front.
  bool get facesAway => math.cos(turn.target) < -.5;

  /// How much everything else has gone quiet because a part is looked at.
  double get quiet => out.values.fold(0.0, (most, s) => math.max(most, s.value)).clamp(0, 1);

  // The fingers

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

  /// Two fingers: [nearer] times as near as before, and [up] metres higher. It follows at once.
  void pinch({double nearer = 1, double up = 0}) {
    _nearer = (_nearer * nearer).clamp(1, 7);
    _up = _nearer == 1 ? 0 : _up + up;
    _look();
    lookAt.hold(lookAt.target);
    lookHalf.hold(lookHalf.target);
    _changed();
  }

  // The keys

  /// To another view. In the middle of the way back to where it came from the line turns round, to a third view it finishes first.
  void see(BodyLayer to) {
    if (to == layer) return;
    _putBack();
    _wide();
    _next = null;
    if (sweep.atRest) {
      _next = to;
      _begin();
    } else if (to == _from || to == _to) {
      sweep.target = to == _to ? 1 : 0;
    } else {
      _next = to;
    }
    _look();
    _changed();
  }

  /// The files of a view have been read.
  void arrived() {
    _begin();
    _changed();
  }

  void _begin() {
    final to = _next;
    if (to == null || !sweep.atRest || !has(to)) return;
    _from = sweep.value == 1 ? _to : _from;
    _to = to;
    _next = null;
    sweep
      ..hold(0)
      ..target = 1;
  }

  void show(BodyPart part) {
    if (_shown == part) return;
    _putBack();
    _shown = part;
    // The one before the last has to be gone, two can be on their way.
    for (final old in [...out.keys]) {
      if (old != part && out.length > (out.containsKey(part) ? 2 : 1)) out.remove(old);
    }
    (out[part] ??= Spring(0, speed: 6.4, bounce: part.comesOut ? .16 : 0)).target = 1;
    _wide();
    _look();
    _changed();
  }

  /// Puts back what is out, then goes back to the whole view, then to the skin.
  void back() {
    if (_shown == null && !isNear) return see(BodyLayer.skin);
    _putBack();
    _wide();
    _look();
    _changed();
  }

  /// To the front or to the back, for people who cannot drag.
  void face({required bool front}) {
    final round = (turn.value / (2 * math.pi)).roundToDouble() * 2 * math.pi;
    turn.target = front ? round : round + (turn.value >= round ? math.pi : -math.pi);
    _changed();
  }

  /// The parts belong to a figure. When another one stands there, nothing is out.
  void forget() {
    _shown = null;
    out.clear();
    _wide();
    _look();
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

  void _wide() {
    _nearer = 1;
    _up = 0;
  }

  void _look() {
    final tall = _figure.tall, part = _shown;
    var (at, half, wide) = switch (layer) {
      BodyLayer.organs => (tall * .735, tall * .295, .25),
      _ => (tall * .5, tall * .53, .50),
    };
    if (part != null && part.comesOut) {
      half = tall * .23;
      at = part.middle.y.clamp(half * .8, tall - half * .8);
      wide = .20;
    } else if (part != null) {
      half = (part.size.y * .72).clamp(.16, half);
      at = part.middle.y;
      wide = math.min(wide, .16 + part.size.x / 2);
    }
    final whole = math.max(half, wide / _shape);
    lookHalf.target = whole / _nearer;
    lookAt.target = (at + _up).clamp(math.min(at, lookHalf.target * .6), math.max(at, tall - lookHalf.target * .6));
    _up = lookAt.target - at;
  }

  void _putBack() {
    final part = _shown;
    if (part == null) return;
    out[part]?.target = 0;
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
    out.removeWhere((_, s) => s.atRest && s.value == 0);
    if (_next != null) _begin();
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
