import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'body_part.dart';
import 'body_place.dart';
import 'heartbeat.dart';
import 'spring.dart';

/// Where everything in the body is at this moment and where it is going. No drawing here, so every rule of movement can be tested.
///
/// The rules: a thing moves from where it is to where it goes. It follows the finger. It can be turned round at any moment.
class BodyMotion extends ChangeNotifier {
  BodyMotion({this.pulse = const Pulse.none(), this.reduced = false, this.first = BodyLayer.skin})
    : beat = Heartbeat(bpm: pulse.bpm),
      _from = first,
      _to = first;

  /// The view it opens with.
  final BodyLayer first;

  final Pulse pulse;

  /// The person asked their phone for less movement: everything is at its goal at once, and the view fades instead.
  bool reduced;

  final Heartbeat beat;

  /// How far the body is turned, in radians. 0 is the front, grows when the finger goes to the right. A part that is out turns with the
  /// body, so one always knows from which side one looks at it.
  final turn = Spring(0, speed: 7, near: .001);

  /// A line runs from the crown to the feet and turns one view into the next: 0 it has not begun, 1 it has arrived.
  final sweep = Spring(1, speed: 3.2, near: .004);
  BodyLayer _from, _to;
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

  /// How far each part has come out to the viewer, 0 to 1. Two at most: one comes, one goes back.
  final out = <BodyPart, Spring>{};

  /// How far a part that is out has turned from its simple form into the true one, 0 to 1. A line of light runs over it.
  final truth = <BodyPart, Spring>{};

  /// Whether the true form of a part has been read. Until then it stays simple.
  bool Function(BodyPart part) knows = (_) => false;

  /// How much each detail of the part that is out is lit, 0 to 1, by its number. The newest comes last.
  final lit = <int, Spring>{};

  /// The detail that is chosen on the page of a part.
  BodyDetail? get detail => _detail;
  BodyDetail? _detail;

  /// A detail that was chosen by its name has to be found by the eye: how far the page turns, how much nearer it goes, and where the detail
  /// lies in the body as it stands, from the middle of the part. Null until the true form has been read.
  BodySight? Function(BodyPart part, BodyDetail detail) sight = (_, _) => null;
  bool _find = false;

  /// How far everything else has gone because a part is looked at: 0 all is there, 1 the part is alone on the page.
  final alone = Spring(0, speed: 6.4, near: .004);

  /// What the page shows: the height of its middle in the body, half of what is seen from top to bottom, both in metres.
  final lookAt = Spring(.9, speed: 5.4), lookHalf = Spring(1, speed: 5.4);

  /// How much nearer the person went, and how far up or down, in metres.
  final near = Spring(1, speed: 6, near: .004), up = Spring(0, speed: 6);
  bool get isNear => near.target > 1.05;

  /// The place in the body that stands in the middle of the page, to its left and to its front. The body turns round this place, so what one
  /// looks at from near stays on the page.
  final _left = Spring(0, speed: 6), _front = Spring(0, speed: 6);

  /// How far the page has moved to the right, in metres.
  double get across => _left.value * math.cos(turn.value) + _front.value * math.sin(turn.value);

  /// Half of what one sees at the nearest: a bone of the ear is then as large as a finger.
  static const _finest = .015;
  double get _nearest => _shown == null ? lookHalf.target / _finest : 8;

  /// The same as [lookAt] and [lookHalf], with what the fingers did.
  double get seenAt => lookAt.value + up.value;
  double get seenHalf => lookHalf.value / near.value;

  /// Points at the bottom of the page that a card covers.
  final covered = Spring(0, speed: 6);

  BodyFigure _figure = BodyFigure.one;
  double _shape = .6;

  /// How wide what is free of the page is, against its height.
  double get shape => _shape;

  BodyPart? _shown;
  BodyPart? get shown => _shown;

  /// What was asked for and is not out yet, because its files are still being read.
  BodyPlace? get asked => _asked;
  BodyPlace? _asked;
  bool _held = false;

  bool get atRest => !_held && beat.still && _all.every((s) => s.atRest);

  /// Something is on its way, apart from the heart that only beats.
  bool get travelling => _held || _all.any((s) => !s.atRest);
  Iterable<Spring> get _all => [
    turn, sweep, alone, lookAt, lookHalf, near, up, _left, _front, covered, //
    ...out.values, ...truth.values, ...lit.values,
  ];

  /// One sees more of the back than of the front.
  bool get facesAway => math.cos(turn.target) < -.5;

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

  /// The finger let go, with this speed in turns per second. It runs out by itself. The whole body comes to rest on its front, a side or its
  /// back. From near it stays as it was turned.
  void release(double turnsPerSecond) {
    _held = false;
    final v = turnsPerSecond * 2 * math.pi, end = turn.value + v * .22;
    turn
      ..target = isNear ? end : _straight(end)
      ..velocity = v;
    _changed();
  }

  static double _straight(double turn) => (turn / (math.pi / 2)).round() * math.pi / 2;

  /// The fingers: [nearer] times as near as before, round the place where they are, and [right] and [up] metres further. It follows at once.
  void pinch({double nearer = 1, double right = 0, double up = 0, (double right, double up) at = (0, 0)}) {
    final before = near.value;
    near.hold((before * nearer).clamp(1, _nearest));
    final grown = 1 - before / near.value;
    _go(right + at.$1 * grown, up + at.$2 * grown, (s, to) => s.hold(to));
    _changed();
  }

  /// With a key: one step nearer or further, for one hand and for who cannot pinch.
  void closer({required bool nearer}) {
    final to = (near.target * (nearer ? 2.2 : 1 / 2.2)).clamp(1.0, _nearest);
    if (to < 1.3) {
      _wide();
    } else {
      near.target = to;
      _go(0, 0, (s, to) => s.target = to);
    }
    _changed();
  }

  bool get canGoCloser => near.target < _nearest * .99;

  /// Moves the page over the body. One can go to the edge of what the whole page shows, not away from it.
  void _go(double right, double up, void Function(Spring s, double to) move) {
    final part = 1 - 1 / near.target, high = lookHalf.target * part, wide = high * _shape;
    final c = math.cos(turn.value), s = math.sin(turn.value), now = across;
    final step = (now + right).clamp(-wide, wide) - now;
    move(_left, _left.value + step * c);
    move(_front, _front.value + step * s);
    move(this.up, (this.up.value + up).clamp(-high, high));
  }

  /// What the fingers lie on is [deep] metres in front of the middle of the body: from now on it turns round that.
  void turnRound(double deep) {
    final c = math.cos(turn.value), s = math.sin(turn.value), step = deep - (_front.value * c - _left.value * s);
    _left.hold(_left.value - step * s);
    _front.hold(_front.value + step * c);
  }

  // The keys

  /// To another view. In the middle of the way back to where it came from the line turns round, to a third view it finishes first.
  void see(BodyLayer to) {
    _asked = null;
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
    _answer();
    _changed();
  }

  /// Goes to the view of a part and brings it out, as soon as it has been read.
  void ask(BodyPlace place) {
    if (layer != place.layer) see(place.layer);
    _asked = place;
    _answer();
    _changed();
  }

  void _answer() {
    final asked = _asked;
    final part = asked == null ? null : partsOf(asked.layer).where(asked.isOf).firstOrNull;
    if (part == null) return;
    show(part);
    if (part.details.where((d) => d.name == asked!.detail).firstOrNull case final detail?) pick(detail, find: true);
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

  /// What else lies where the part that is out was touched, before it, behind it or in it. Small and hidden parts are found here.
  List<BodyPart> here = const [];

  /// What lies in and round a part, for one that was not touched but chosen by its name.
  List<BodyPart> Function(BodyPart part) around = (_) => const [];

  /// Brings a part out. If another one is out, that one goes home first. [here] is what the finger may have meant too.
  void show(BodyPart part, {List<BodyPart>? here}) {
    _asked = null;
    if (_shown == part) return pick(null);
    _shown = part;
    _pick(null);
    this.here = here ?? around(part);
    _follow();
    _wide();
    _look();
    _changed();
  }

  /// Lights a detail of the part that is out, or none. With [find] the page turns and goes near, until one sees it.
  void pick(BodyDetail? detail, {bool find = false}) {
    if (_detail == detail || _shown == null) return;
    _pick(detail);
    _find = find && detail != null;
    if (detail == null) _wide();
    _follow();
    _changed();
  }

  void _pick(BodyDetail? detail) {
    _detail = detail;
    _find = false;
    if (detail != null) {
      final before = lit.remove(detail.id);
      lit[detail.id] = before ?? Spring(0, speed: 9, near: .004);
    }
    for (final MapEntry(key: id, value: s) in lit.entries) {
      s.target = id == detail?.id ? 1 : 0;
    }
  }

  void _goTo(BodySight s) {
    final round = ((turn.value - s.turn) / (2 * math.pi)).roundToDouble() * 2 * math.pi;
    turn.target = s.turn + round;
    near.target = s.nearer.clamp(1, _nearest);
    final there = isNear ? s.at : (left: 0.0, up: 0.0, front: 0.0);
    _left.target = there.left;
    up.target = there.up;
    _front.target = there.front;
  }

  /// Puts back the detail that is lit, then what is out, then goes back to the whole view, then to the first one.
  void back() {
    final waited = _asked != null;
    _asked = null;
    if (waited && _shown == null) return _changed();
    if (_detail != null) return pick(null);
    if (_shown == null && !isNear) return see(first);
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
    here = const [];
    _detail = null;
    _find = false;
    lit.clear();
    out.clear();
    truth.clear();
    alone.hold(0);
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
    turn.target = _straight(turn.target);
    near.target = 1;
    for (final s in [up, _left, _front]) {
      s.target = 0;
    }
  }

  /// What a view shows of a figure: the height of its middle, half of what is seen from top to bottom and from side to side at least.
  static (double at, double half, double wide) frame(BodyFigure figure, BodyLayer layer) => switch (layer) {
    BodyLayer.organs => (figure.tall * .70, figure.tall * .325, .25),
    _ => (figure.tall * .5, figure.tall * .53, .50),
  };

  void _look() {
    final tall = _figure.tall, part = _shown;
    var (at, half, wide) = frame(_figure, layer);
    if (part != null) {
      half = tall * .23;
      at = part.middle.y.clamp(half * .8, tall - half * .8);
      wide = .20;
    }
    lookHalf.target = math.max(half, wide / _shape);
    lookAt.target = at;
  }

  void _putBack() {
    if (_shown == null) return;
    _shown = null;
    here = const [];
    _pick(null);
    _follow();
  }

  /// One thing after the other: a part comes out, then it turns into the true one. It becomes simple again before it goes home.
  void _follow() {
    for (final MapEntry(key: part, value: s) in out.entries) {
      final mine = part == _shown;
      if (mine && s.value > .9 && knows(part)) truth[part] ??= Spring(0, speed: 0, near: .004);
      final t = truth[part]
        ?..target = mine ? 1 : 0
        ..speed = mine ? 3.4 : 9;
      s.target = mine || (t?.value ?? 0) > .25 ? 1 : 0;
    }
    final part = _shown, detail = _detail;
    if (_find && (truth[part]?.value ?? 0) > .5) {
      if (sight(part!, detail!) case final there?) {
        _find = false;
        _goTo(there);
      }
    }
    if (part != null && !out.containsKey(part) && out.length < 2 && out.values.every((s) => s.value < .4)) {
      out[part] = Spring(0, speed: 6.4, bounce: .16)..target = 1;
    }
    alone.target = part != null || out.values.any((s) => s.target == 1) ? 1 : 0;
  }

  /// Tells its listeners once everything has arrived.
  void step(double seconds) {
    final before = travelling;
    _follow();
    for (final s in _all.toList()) {
      if (reduced) {
        s.hold(s.target);
      } else {
        s.step(seconds);
      }
    }
    out.removeWhere((_, s) => s.atRest && s.value == 0);
    lit.removeWhere((_, s) => s.atRest && s.value == 0);
    truth.removeWhere((part, s) => !out.containsKey(part) || (s.atRest && s.value == 0));
    _follow();
    if (_next != null) _begin();
    if (!reduced) beat.step(seconds);
    if (before && !travelling) _changed();
  }

  void _changed() => notifyListeners();
}

/// From where one sees a detail best, see [BodyMotion.sight].
typedef BodySight = ({double turn, double nearer, ({double left, double up, double front}) at});

/// The last pulse the person measured. It decides how the heart beats. The page that shows the heart also shows the reading with its time.
@immutable
class Pulse {
  const Pulse(double this.bpm);
  const Pulse.none() : bpm = null;
  final double? bpm;
}
