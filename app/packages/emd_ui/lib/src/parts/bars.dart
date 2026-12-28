import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';

/// One piece of an [EmdDayBar].
enum BarPart {
  /// Behind us: grey.
  done,

  /// Missed or late: red.
  bad,

  /// Now.
  now,

  /// Here and waiting.
  waiting,

  /// Still to come.
  later,

  /// Nothing planned.
  open,
}

/// A whole day, a ward or a store on one line, a piece for each: who was seen, who waits, what is free.
class EmdDayBar extends StatelessWidget {
  const EmdDayBar(this.parts, {super.key, required this.label});
  final List<BarPart> parts;
  final String label;

  @override
  Widget build(BuildContext context) => _Groove(label: label, height: 10, painter: _DayPainter(context.c, parts));
}

/// A groove in the sheet with a drawing in it. The words say the same to a screen reader.
class _Groove extends StatelessWidget {
  const _Groove({required this.label, required this.height, required this.painter});
  final String label;
  final double height;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: Relief(
      dent: true,
      deep: 2.5,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(context.c.well),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: painter),
        ),
      ),
    ),
  );
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.c, this.parts);
  final EmdColors c;
  final List<BarPart> parts;

  @override
  void paint(Canvas canvas, Size size) {
    if (parts.isEmpty) return;
    final gap = parts.length > 40 ? 1.0 : 2.0, wide = (size.width - gap * (parts.length - 1)) / parts.length;
    for (final (i, p) in parts.indexed) {
      final ink = switch (p) {
        BarPart.done => c.edge.withValues(alpha: .45),
        BarPart.bad => c.red,
        BarPart.now => c.action,
        BarPart.waiting => c.action.withValues(alpha: .55),
        BarPart.later => c.action.withValues(alpha: .22),
        BarPart.open => null,
      };
      if (ink == null) continue;
      final box = Rect.fromLTWH(i * (wide + gap), 0, math.max(1, wide), size.height);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(3)), Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_DayPainter old) => old.parts != parts || old.c != c;
}

/// Where one result lies: the usual range as a band, the result as a mark. Which range it is stands beside it in words.
class EmdRange extends StatelessWidget {
  const EmdRange(
    this.value, {
    super.key,
    required this.lo,
    required this.hi,
    required this.label,
    this.tone = Tone.plain,
  });
  final double value, lo, hi;
  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) =>
      _Groove(label: label, height: 8, painter: _RangePainter(context.c, value, lo, hi, tone));
}

class _RangePainter extends CustomPainter {
  const _RangePainter(this.c, this.value, this.lo, this.hi, this.tone);
  final EmdColors c;
  final double value, lo, hi;
  final Tone tone;

  @override
  void paint(Canvas canvas, Size size) {
    // the band is the middle third, whatever its numbers are
    final third = size.width / 3, at = ((value - lo) / (hi - lo)).clamp(-.92, 1.92);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(third, 0, third, size.height), const Radius.circular(99)),
      Paint()..color = c.action.withValues(alpha: c.isDark ? .42 : .24),
    );
    final mid = Offset(third + at * third, size.height / 2);
    final ink = switch (tone) {
      Tone.bad => c.red,
      Tone.warn => c.amber,
      _ => c.fg,
    };
    canvas
      ..drawCircle(mid, 7.5, Paint()..color = c.bg)
      ..drawCircle(mid, 5.5, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_RangePainter old) => old.value != value || old.lo != lo || old.hi != hi || old.c != c;
}

/// How far one thing is on a fixed way, as small dots: a sample, a claim, an order. [at] is the number of stages behind it.
class EmdStages extends StatelessWidget {
  const EmdStages({super.key, required this.at, required this.of, required this.label, this.bad = false});
  final int at, of;
  final String label;

  /// It is stuck at the next one.
  final bool bad;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: CustomPaint(size: Size(of * 16 - 4, 12), painter: _StagePainter(context.c, at, of, bad)),
  );
}

class _StagePainter extends CustomPainter {
  const _StagePainter(this.c, this.at, this.of, this.bad);
  final EmdColors c;
  final int at, of;
  final bool bad;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < of; i++) {
      final mid = Offset(i * 16 + 6, size.height / 2), next = i == at;
      if (i < at || (next && bad)) {
        canvas.drawCircle(mid, 5, Paint()..color = next ? c.red : c.action);
      } else {
        canvas.drawCircle(
          mid,
          4.25,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = next ? c.action : c.edge.withValues(alpha: .6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StagePainter old) => old.at != at || old.of != of || old.bad != bad || old.c != c;
}
