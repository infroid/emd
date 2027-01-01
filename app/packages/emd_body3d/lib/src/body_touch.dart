import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'body_net.dart';
import 'body_part.dart';

/// What a finger means. The part right under it, with two exceptions, because a finger is wide and covers what it points at: a part smaller
/// than a finger wins over a large one beside it, and where nothing lies right under the finger, the nearest part is meant.
class BodyTouch {
  const BodyTouch(this.part, this.here, [this.detail]);

  final BodyPart part;

  /// The piece of it that was touched, on its own page.
  final BodyDetail? detail;

  /// What else lies there: in it, before it, behind it. The nearest to the finger first.
  final List<BodyPart> here;

  /// Points of the page round the finger. What is smaller than [_finger] is hard to touch.
  static const _rings = [0.0, 5.0, 10.0, 15.0, 20.0], _finger = 30.0;

  /// Such lists are read, not searched.
  static const most = 8;

  /// [sight] tells all parts on the line of sight through a point of the page, the nearest first. [wide] is how many points of the page a part
  /// is long, [around] what lies in it.
  static BodyTouch? find(
    Offset finger,
    List<BodyHit> Function(Offset point) sight, {
    required double Function(BodyPart part) wide,
    List<BodyPart> Function(BodyPart part)? around,
  }) {
    // Each part with the smallest ring that meets it: where one sees it, and where it lies behind another one.
    final seen = <BodyPart, double>{}, there = <BodyPart, double>{};
    for (final ring in _rings) {
      for (var i = 0; i < (ring == 0 ? 1 : 12); i++) {
        final hits = sight(finger + Offset.fromDirection(i * math.pi / 6, ring));
        final first = hits.where((h) => !h.$1.hidden).firstOrNull?.$1;
        if (first != null) seen.putIfAbsent(first, () => ring);
        for (final (part, _) in hits) {
          there.putIfAbsent(part, () => ring);
        }
      }
    }
    // A nail lies where no other part is.
    if (seen.isEmpty) seen.addAll(there);
    if (seen.isEmpty) return null;
    final small = seen.keys.where((p) => wide(p) < _finger && seen[p]! <= 15).firstOrNull;
    final part = small ?? seen.keys.first;
    final under = [
          for (final MapEntry(key: p, value: ring) in there.entries)
            if (ring <= 10 && p != part) p,
        ],
        inside = around?.call(part) ?? const [];
    // What is in it comes before what lies behind it.
    return BodyTouch(part, {...under.where(inside.contains), ...under, ...inside}.take(most).toList());
  }
}
