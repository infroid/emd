import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../layout/whole_words.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';

/// Every drawing here has a [label] that says in words what it shows. The drawing itself is hidden from screen readers.
Widget _spoken(String label, Widget drawing) =>
    Semantics(image: true, label: label, excludeSemantics: true, child: drawing);

double _share(double v, double min, double max) => ((v - min) / (max - min)).clamp(0.0, 1.0);

/// The one number of a screen, with its unit and a short line above it.
class EmdBig extends StatelessWidget {
  const EmdBig(this.value, {super.key, this.unit, this.over, this.tone = Tone.muted, this.center = false});
  final String value;
  final String? unit, over;
  final Tone tone;

  /// In the middle of the page, for an amount to pay or a time to wait for.
  final bool center;

  @override
  Widget build(BuildContext context) {
    final c = context.c, big = _words(c);
    return center ? Center(child: big) : big;
  }

  Widget _words(EmdColors c) => MergeSemantics(
    child: Column(
      crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (over != null) Text(over!, style: EmdType.small.semi.copyWith(height: 1.3, color: tone.of(c))),
        Text.rich(
          TextSpan(
            text: value,
            style: EmdType.hero.copyWith(height: 1, color: c.fg),
            children: [
              if (unit != null)
                TextSpan(
                  text: '  $unit',
                  style: EmdType.text.copyWith(color: c.muted, letterSpacing: 0),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// How much of something is there: tablets left, steps of the goal. [value] from 0 to 1.
class EmdTrack extends StatelessWidget {
  const EmdTrack(this.value, {super.key, required this.label, this.low = false});
  final double value;
  final String label;

  /// Amber: it runs out soon.
  final bool low;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return _spoken(
      label,
      Relief(
        dent: true,
        deep: 2.5,
        shape: const ReliefShape.pill(),
        fill: EmdFill.flat(c.well),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: SizedBox(
            height: 8,
            child: CustomPaint(
              size: Size.infinite,
              painter: _TrackPainter(
                value.clamp(0, 1),
                low ? EmdFill.flat(c.amber) : EmdFill.slope(90, [c.actionHi, c.action]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter(this.value, this.fill);
  final double value;
  final EmdFill fill;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTWH(0, 0, math.max(8, size.width * value), size.height);
    canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(99)), fill.paint(bar));
  }

  @override
  bool shouldRepaint(_TrackPainter old) => old.value != value || old.fill != fill;
}

/// A line over time, with the target as a faint band. Scaled to the line, so a small change shows.
class EmdTrend extends StatelessWidget {
  const EmdTrend(this.series, {super.key, required this.label, this.lo, this.hi, this.height = 110});
  final List<double> series;
  final double? lo, hi;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) => _spoken(
    label,
    Padding(
      padding: const EdgeInsets.only(right: 6),
      child: CustomPaint(size: Size(double.infinity, height), painter: _TrendPainter(context.c, series, lo, hi)),
    ),
  );
}

/// A line over time, small enough for the end of a row. The row says what it shows.
class EmdSpark extends StatelessWidget {
  const EmdSpark(this.series, {super.key, this.lo, this.hi});
  final List<double> series;
  final double? lo, hi;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 72,
      child: EmdTrend(series, label: '', lo: lo, hi: hi, height: 34),
    ),
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.c, this.series, this.lo, this.hi);
  final EmdColors c;
  final List<double> series;
  final double? lo, hi;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    // the near edge of the target shows also when every value lies outside it
    final least = math.min(series.reduce(math.min), hi ?? double.infinity),
        most = math.max(series.reduce(math.max), lo ?? double.negativeInfinity);
    final pad = (most == least ? 1 : most - least) * .4;
    double y(double v) => 4 + (1 - _share(v, least - pad, most + pad)) * (size.height - 8);
    double x(int i) => series.length < 2 ? size.width : i / (series.length - 1) * size.width;
    if (lo != null || hi != null) {
      final band = Rect.fromLTRB(0, y(hi ?? most + pad), size.width, y(lo ?? least - pad));
      canvas.drawRRect(
        RRect.fromRectAndRadius(band, const Radius.circular(8)),
        Paint()..color = c.action.withValues(alpha: c.isDark ? .2 : .1),
      );
      for (final edge in [lo, hi]) {
        if (edge != null && edge > least - pad && edge < most + pad) _edge(canvas, size, y(edge));
      }
    }
    final line = Path()..moveTo(x(0), y(series.first));
    for (var i = 1; i < series.length; i++) {
      line.lineTo(x(i), y(series[i]));
    }
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        line.shift(const Offset(1, 3)),
        Paint.from(pen)
          ..color = c.shade
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..drawPath(line, pen..color = c.action);
    final end = Offset(size.width, y(series.last));
    canvas
      ..drawCircle(end, 7, Paint()..color = c.bg)
      ..drawCircle(end, 4, Paint()..color = c.action);
  }

  /// Where the target ends, as a line of dots.
  void _edge(Canvas canvas, Size size, double y) {
    final pen = Paint()
      ..color = c.action.withValues(alpha: .7)
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 2, y), pen);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.series != series || old.c != c || old.lo != lo || old.hi != hi;
}

/// Amounts side by side. Those that reach [goal] are strong, the others faint.
class EmdBars extends StatelessWidget {
  const EmdBars(this.series, {super.key, required this.label, this.goal, this.height = 110});
  final List<double> series;
  final double? goal;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) {
    final most = [goal ?? 0, ...series].reduce(math.max);
    return _spoken(
      label,
      SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 7,
          children: [
            for (final v in series)
              Expanded(
                child: Container(
                  height: math.max(.08, most == 0 ? 0 : v / most) * height,
                  decoration: BoxDecoration(
                    color: context.c.action.withValues(alpha: goal == null || v >= goal! ? 1 : .3),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A week in seven marks: 0 missed, between 0 and 1 partly, 1 all of it, null not yet.
class EmdBeads extends StatelessWidget {
  const EmdBeads(this.values, {super.key, required this.label, this.words});
  final List<double?> values;
  final List<String>? words;
  final String label;

  @override
  Widget build(BuildContext context) => _spoken(
    label,
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (i, v) in values.indexed)
          Column(
            spacing: 8,
            children: [
              CustomPaint(size: const Size.square(26), painter: _BeadPainter(context.c, v)),
              if (words != null) Text(words![i], style: EmdType.small.copyWith(color: context.c.muted)),
            ],
          ),
      ],
    ),
  );
}

class _BeadPainter extends CustomPainter {
  const _BeadPainter(this.c, this.value);
  final EmdColors c;
  final double? value;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size, v = value ?? 0, mid = box.center, r = size.width / 2;
    if (v >= 1) {
      canvas
        ..drawCircle(
          mid + const Offset(2, 2),
          r,
          Paint()
            ..color = c.shade
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
        )
        ..drawCircle(mid, r, EmdFill.slope(145, [c.actionHi, c.actionLo]).paint(box));
      return;
    }
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = value == null ? c.edge.withValues(alpha: .4) : c.edge;
    canvas.drawCircle(mid, r, Paint()..color = c.well);
    if (v > 0) canvas.drawArc(box, -math.pi / 2, 2 * math.pi * v, true, Paint()..color = c.action);
    canvas.drawCircle(mid, r - .75, rim);
  }

  @override
  bool shouldRepaint(_BeadPainter old) => old.value != value || old.c != c;
}

/// Two to four numbers side by side, each with a word under it.
class EmdFacts extends StatelessWidget {
  const EmdFacts(this.items, {super.key});

  /// The number, then its word.
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final (value, word) in items)
        Expanded(
          child: MergeSemantics(
            child: Column(
              children: [
                WholeWords(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    style: EmdType.title.digits.copyWith(color: context.c.fg),
                  ),
                ),
                WholeWords(
                  child: Text(
                    word,
                    textAlign: TextAlign.center,
                    style: EmdType.small.copyWith(color: context.c.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
