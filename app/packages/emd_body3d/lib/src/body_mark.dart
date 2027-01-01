import 'dart:math' as math;

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'body_place.dart';

/// A part of the body that has something to say here. A screen reader finds it by [say], a finger by touching it.
@immutable
class BodyMark {
  const BodyMark(
    this.place, {
    required this.say,
    required this.onPressed,
    this.watch = false,
    this.at = Alignment.center,
  });
  final BodyPlace place;
  final String say;
  final VoidCallback onPressed;

  /// Something to ask a doctor about: an amber dot stands on it. The words for it stand elsewhere on the page.
  final bool watch;

  /// Where on the part the dot stands: not between two lungs, but on one of them.
  final Alignment at;
}

/// Where the marks stand on the page: the room each one takes, and its dot. [seen] is how much of the dots one sees.
@immutable
class BodySpots {
  const BodySpots(this.places, this.seen);
  final Map<BodyPlace, (Rect room, Offset dot)> places;
  final double seen;
}

/// The amber dots. They follow the body while it turns.
class BodyDots extends CustomPainter {
  BodyDots(this.marks, this.spots, this.c) : super(repaint: spots);
  final List<BodyMark> marks;
  final ValueNotifier<BodySpots> spots;
  final EmdColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final BodySpots(:places, :seen) = spots.value;
    if (seen <= 0) return;
    for (final mark in marks) {
      final dot = places[mark.place]?.$2;
      if (dot == null || !mark.watch) continue;
      // From near a dot can leave the picture: it fades before the edge.
      final edge = [dot.dx, dot.dy, size.width - dot.dx, size.height - dot.dy].reduce(math.min);
      final there = seen * ((edge - 6) / 14).clamp(0, 1);
      if (there == 0) continue;
      canvas
        ..drawCircle(dot, 8, Paint()..color = c.bg.withValues(alpha: there))
        ..drawCircle(dot, 5.5, Paint()..color = c.amber.withValues(alpha: there));
    }
  }

  @override
  bool shouldRepaint(BodyDots old) => old.marks != marks || old.spots != spots || old.c != c;
}
