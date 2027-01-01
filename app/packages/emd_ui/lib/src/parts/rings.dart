import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/obj.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'object.dart';
import 'ring.dart';

/// What the ring of a small dial says. It means what the ring of [EmdDial] means: how much is done, or where a reading lies against its
/// target. For anything else (time left, a count, a stock, an age, a grade) leave it out: then there is no ring at all.
@immutable
sealed class RingFill {
  const RingFill();
}

/// How much is done, from 0 to 1. Full is finished.
class RingShare extends RingFill {
  const RingShare(this.share);
  final double share;
}

/// A value on a scale, with the target marked. Without a target there is nothing to compare, so no ring is drawn.
class RingGauge extends RingFill {
  const RingGauge(this.value, {required this.min, required this.max, this.lo, this.hi});
  final double value, min, max;
  final double? lo, hi;
  double at(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
  bool get hasTarget => lo != null || hi != null;
}

/// One piece for each: the doses of a day.
class RingPieces extends RingFill {
  const RingPieces(this.parts);
  final List<RingPart> parts;
}

/// The dial, small: the ring says how much is done or how a reading stands, the disc says of what. In [EmdRings], or alone in a row.
/// Without a [fill] there is no ring: a round key when [raised] is set, a dish in front of a row, else only what it holds.
class EmdMiniDial extends StatelessWidget {
  const EmdMiniDial({
    super.key,
    this.fill,
    this.tone = RingPart.done,
    this.number,
    this.unit,
    this.obj,
    this.icon,
    this.size = 88,
    this.pressed = false,
    this.flat = false,
    this.raised = false,
    this.alert,
    this.label,
  });

  /// At the end of a row, instead of a value.
  const EmdMiniDial.end({super.key, this.fill, this.tone = RingPart.done, this.number, this.label})
    : unit = null,
      obj = null,
      icon = null,
      size = 54,
      pressed = false,
      flat = false,
      raised = false,
      alert = null;

  final RingFill? fill;
  final RingPart tone;

  /// One thing on the disc: a number, one of our objects or a face, or an icon.
  final String? number, unit;
  final Obj? obj;
  final EmdIcon? icon;
  final double size;
  final bool pressed;

  /// In front of a row: what lies on a slab is not raised once more.
  final bool flat;

  /// It can be pressed, so its disc stands up. Without a ring it looks like any other key.
  final bool raised;

  /// Lights up a key without a ring: something behind it needs a look. Words beside it say what.
  final Tone? alert;

  /// What a screen reader says. Left out inside [EmdRings], where the item has one.
  final String? label;

  bool get _isPlain => switch (fill) {
    null => true,
    final RingGauge gauge => !gauge.hasTarget,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final dial = _isPlain ? _plain(context) : _ring(context);
    return label == null
        ? ExcludeSemantics(child: dial)
        : Semantics(image: true, label: label, excludeSemantics: true, child: dial);
  }

  Widget _plain(BuildContext context) {
    final c = context.c;
    final up = raised && !pressed && !flat;
    final body = SizedBox.square(
      dimension: size,
      child: Center(child: _inside(c, size * .98)),
    );
    if (!raised && !flat) return body;
    final lit = switch (alert) {
      null => null,
      Tone.bad => c.red,
      _ => c.amber,
    };
    final key = Relief(
      up: up,
      dent: !up,
      e: 8,
      deep: 4,
      quick: pressed,
      edge: lit == null ? (up ? context.keyEdge : null) : BorderSide(color: lit, width: 2.5),
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(lit == null ? (up ? c.bg : c.well) : Color.alphaBlend(lit.withValues(alpha: .16), c.bg)),
      child: body,
    );
    if (lit == null) return key;
    return Stack(
      children: [
        key,
        Positioned(top: 0, right: 0, child: AlertDot(lit)),
      ],
    );
  }

  Widget _ring(BuildContext context) {
    final c = context.c, f = fill;
    final share = switch (f) {
      RingShare(:final share) => share.clamp(0.0, 1.0),
      RingGauge(:final value) => f.at(value),
      _ => 0.0,
    };
    return Relief(
      dent: true,
      deep: 4,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(c.well),
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: context.still ? share : 0, end: share),
          duration: context.still ? Duration.zero : const Duration(milliseconds: 900),
          curve: EmdMotion.settle,
          builder: (context, drawn, disc) => CustomPaint(
            painter: RingPainter(
              c: c,
              parts: f is RingPieces ? f.parts : null,
              from: f is RingGauge ? -135 : 0,
              to: f is RingGauge ? 135 : 360,
              share: drawn,
              range: f is RingGauge ? (f.at(f.lo ?? f.min), f.at(f.hi ?? f.max)) : null,
              tone: tone,
              width: 22,
            ),
            child: disc,
          ),
          child: Center(
            child: Relief(
              up: raised && !pressed && !flat,
              dent: pressed,
              e: 4,
              deep: 3,
              quick: pressed,
              edge: raised ? context.keyEdge : null,
              shape: const ReliefShape.pill(),
              fill: raised ? c.face : null,
              child: SizedBox.square(
                dimension: size * .7,
                child: Center(child: _inside(c, size * .7)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [disc] is how wide the part is that it lies on.
  Widget _inside(EmdColors c, double disc) {
    if (number != null) {
      return Padding(
        padding: EdgeInsets.all(_isPlain ? 12 : 5),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                number!,
                style: (size > 60 ? (_isPlain ? EmdType.title : EmdType.head) : EmdType.small.strong).digits.copyWith(
                  height: 1.15,
                  letterSpacing: -.4,
                  color: c.fg,
                ),
              ),
              if (unit != null) Text(unit!, style: EmdType.small.copyWith(height: 1, color: c.muted)),
            ],
          ),
        ),
      );
    }
    if (obj != null) {
      return obj!.isFace ? ClipOval(child: EmdObject(obj!, size: disc)) : EmdObject(obj!, size: disc * .68);
    }
    return icon == null ? const SizedBox() : Ic(icon!, size: 22, color: c.muted);
  }
}

/// The dot on a key that lights up, with a rim in the colour of the sheet.
class AlertDot extends StatelessWidget {
  const AlertDot(this.color, {super.key});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: context.c.bg, width: 3),
    ),
  );
}

/// One of [EmdRings].
@immutable
class RingItem {
  const RingItem(
    this.label, {
    this.under,
    this.sub,
    this.subTone,
    this.number,
    this.unit,
    this.obj,
    this.icon,
    this.fill,
    this.tone = RingPart.done,
    this.alert,
    this.onPressed,
    this.say,
  });

  /// One or two words.
  final String label;

  /// Quiet words that are always there: a strength, a range.
  final String? under;

  /// Only when it changes what you do next. It takes the colour of [tone], unless [subTone] says otherwise.
  final String? sub;
  final Tone? subTone;
  final String? number, unit;
  final Obj? obj;
  final EmdIcon? icon;
  final RingFill? fill;
  final RingPart tone;

  /// The key lights up, because something behind it needs a look: [Tone.warn], or [Tone.bad] for what cannot wait. [sub] has to say what.
  final Tone? alert;
  final VoidCallback? onPressed;

  /// The spoken name, with all that the picture says.
  final String? say;
}

/// Small dials side by side, for things you know by sight: medicines, readings, people. One with a ring may stand next to one without. A
/// last row that is not full stands in the middle. The whole group counts as one raised part.
class EmdRings extends StatelessWidget {
  const EmdRings(this.items, {super.key, this.columns = 3, this.size = 88});
  final List<RingItem> items;
  final int columns;
  final double size;

  @override
  Widget build(BuildContext context) =>
      EmdGrid(columns: columns, least: 90, children: [for (final item in items) _Ring(item, size)]);
}

class _Ring extends StatelessWidget {
  const _Ring(this.item, this.size);
  final RingItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (item.onPressed == null) {
      return Semantics(label: item.say, excludeSemantics: item.say != null, child: _body(context, false));
    }
    return Pressable(onPressed: item.onPressed, label: item.say, shape: const ReliefShape.round(24), builder: _body);
  }

  Widget _body(BuildContext context, bool down) {
    final c = context.c,
        tone =
            item.subTone ??
            item.alert ??
            switch (item.tone) {
              RingPart.late => Tone.bad,
              RingPart.watch => Tone.warn,
              _ => Tone.muted,
            };
    return Column(
      children: [
        EmdMiniDial(
          fill: item.fill,
          tone: item.tone,
          number: item.number,
          unit: item.unit,
          obj: item.obj,
          icon: item.icon,
          size: size,
          pressed: down,
          raised: item.onPressed != null,
          alert: item.alert,
        ),
        const SizedBox(height: 10),
        Text(
          item.label,
          textAlign: TextAlign.center,
          style: EmdType.text.semi.copyWith(height: 1.25, letterSpacing: -.16, color: c.fg).inTongue(context),
        ),
        for (final (words, color) in [(item.under, c.muted), (item.sub, tone.of(c))])
          if (words != null)
            Text(
              words,
              textAlign: TextAlign.center,
              style: EmdType.small.copyWith(color: color),
            ),
      ],
    );
  }
}

/// Equal places next to each other, fewer in a row when the letters are large. A last row that is not full stands in the middle.
class EmdGrid extends StatelessWidget {
  const EmdGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 8,
    this.rowGap = 24,
    this.least = 0,
  });
  final int columns;
  final List<Widget> children;
  final double gap, rowGap;

  /// The least width of a place at usual letters. It grows with them.
  final double least;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final least = MediaQuery.textScalerOf(context).scale(this.least);
      var columns = this.columns;
      while (columns > 1 && (box.maxWidth - gap * (columns - 1)) / columns < least) {
        columns--;
      }
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Column(
        spacing: rowGap,
        children: [
          for (var i = 0; i < children.length; i += columns)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: gap,
              children: [for (final child in children.skip(i).take(columns)) SizedBox(width: width, child: child)],
            ),
        ],
      );
    },
  );
}
