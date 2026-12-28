import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';

/// What a piece of a dial says.
enum RingPart {
  /// Taken, done.
  done,

  /// Still to come.
  todo,

  /// Overdue.
  late,

  /// Out of the range: keep an eye on it.
  watch;

  Color of(EmdColors c) => switch (this) {
    done => c.action,
    todo => c.edge.withValues(alpha: .34),
    late => c.red,
    watch => c.amber,
  };
}

/// Draws what lies in the groove of a dial: a tube of colour as long as what is done, or, for a reading, the stretch of the target with a
/// bead where the reading lies. So nobody takes a reading for progress. All angles in degrees, clockwise from the top.
class RingPainter extends CustomPainter {
  const RingPainter({
    required this.c,
    this.parts,
    this.from = 0,
    this.to = 360,
    this.share = 0,
    this.range,
    this.tone = RingPart.done,
    this.width = 13,
  });
  final EmdColors c;

  /// One piece for each, or null for one line that covers [share] of the way [from] to [to].
  final List<RingPart>? parts;
  final double from, to, share;

  /// The target of a reading, as two shares of the way. Then [share] is a place and no length.
  final (double, double)? range;
  final RingPart tone;

  /// Of the line, on a dial of 260.
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 260, pieces = parts;
    if (pieces != null) {
      final w = 360 / pieces.length, gap = pieces.length > 1 ? 9.0 : 0.0;
      for (final (i, p) in pieces.indexed) {
        _arc(canvas, size, k, i * w + gap / 2, (i + 1) * w - gap / 2, _paint(p, size, k));
      }
      return;
    }
    final all = to - from, r = range;
    if (r != null) {
      final band = _paint(RingPart.done, size, k)
        ..shader = null
        ..color = c.action.withValues(alpha: c.isDark ? .62 : .42);
      _arc(canvas, size, k, from + all * r.$1, from + all * r.$2, band);
      _bead(canvas, size, k, from + all * share);
      return;
    }
    if (share > 0) _arc(canvas, size, k, from, from + all * share, _paint(tone, size, k));
  }

  /// A round bead with an edge of the sheet, so that it stands out on the target too.
  void _bead(Canvas canvas, Size size, double k, double at) {
    final a = (at - 90) * math.pi / 180, place = size.center(Offset(math.cos(a), math.sin(a)) * 114 * k);
    canvas
      ..drawCircle(place, (width * .5 + 11) * k, Paint()..color = c.bg)
      ..drawCircle(place, (width * .5 + 5) * k, Paint()..color = tone == RingPart.todo ? c.muted : tone.of(c));
  }

  Paint _paint(RingPart p, Size size, double k) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width * k
      ..color = p.of(c);
    if (p == RingPart.done) {
      paint.shader = LinearGradient(
        begin: const Alignment(-.69, -.85),
        end: const Alignment(.69, .85),
        colors: [c.actionHi, c.actionLo],
      ).createShader(Offset.zero & size);
    }
    return paint;
  }

  void _arc(Canvas canvas, Size size, double k, double a, double b, Paint paint) => canvas.drawArc(
    Rect.fromCircle(center: size.center(Offset.zero), radius: 114 * k),
    (a - 90) * math.pi / 180,
    (b - a) * math.pi / 180,
    false,
    paint,
  );

  @override
  bool shouldRepaint(RingPainter old) =>
      old.c != c ||
      old.parts != parts ||
      old.share != share ||
      old.range != range ||
      old.tone != tone ||
      old.width != width;
}
