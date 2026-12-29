import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'day_parts.dart';
import 'object.dart';
import 'slab.dart';

/// One day of [EmdDays].
@immutable
class DayItem<T> {
  const DayItem(this.value, {required this.weekday, required this.date, required this.say, this.off = false});
  final T value;

  /// "Fri" and "12".
  final String weekday, date;

  /// "Friday 12 June, no times left".
  final String say;

  /// Nothing free: it shows, struck out.
  final bool off;
}

/// Days in one groove, the chosen one lifted out. Five to seven days.
class EmdDays<T> extends StatelessWidget {
  const EmdDays({super.key, required this.label, required this.days, required this.chosen, required this.onChanged});
  final String label;
  final List<DayItem<T>> days;
  final T? chosen;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Relief(
        dent: true,
        edge: context.keyEdge,
        shape: const ReliefShape.round(30),
        fill: EmdFill.flat(c.well),
        child: _Strip(
          at: days.indexWhere((d) => d.value == chosen),
          children: [for (final d in days) _day(context, d)],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, DayItem<T> d) {
    final c = context.c, on = d.value == chosen;
    return Pressable(
      onPressed: d.off ? null : () => onChanged(d.value),
      on: on,
      label: d.say,
      shape: const ReliefShape.round(24),
      ringGap: -3,
      builder: (context, down) => Relief(
        up: on,
        e: 3,
        shape: const ReliefShape.round(24),
        fill: on ? c.face : EmdFill.flat(c.well.withValues(alpha: 0)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          child: Column(
            spacing: 2,
            children: [
              WholeWords(
                child: Text(d.weekday, maxLines: 1, style: EmdType.small.copyWith(color: on ? c.actionText : c.muted)),
              ),
              WholeWords(
                child: Text(
                  d.date,
                  style: EmdType.head.digits.copyWith(
                    color: on ? c.actionText : (d.off ? c.faint : c.fg),
                    fontWeight: d.off ? FontWeight.w500 : null,
                    decoration: d.off ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Days beside each other, as wide as there is room. On a narrow phone each stays as wide as a finger, and the last ones slide in.
class _Strip extends StatefulWidget {
  const _Strip({required this.at, required this.children});

  /// The chosen one, in sight from the start.
  final int at;
  final List<Widget> children;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  // so little that each of seven days is as wide as a finger on a usual phone
  static const _side = 3.0;
  ScrollController? _slide;

  @override
  void dispose() {
    _slide?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = box.maxWidth - 2 * _side, each = math.max(EmdSpace.target, room / widget.children.length);
      final over = math.max(0.0, each * widget.children.length - room);
      _slide ??= ScrollController(initialScrollOffset: ((widget.at + 1) * each - room).clamp(0, over));
      return ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(30)),
        child: SingleChildScrollView(
          controller: _slide,
          scrollDirection: Axis.horizontal,
          physics: over == 0 ? const NeverScrollableScrollPhysics() : null,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: _side, vertical: 5),
          child: Row(
            children: [for (final day in widget.children) SizedBox(width: each, child: day)],
          ),
        ),
      );
    },
  );
}

/// Times of a day to choose from. A time that is taken stays, struck through. With [partOf] they stand behind the sun and the moon of
/// their part of the day.
class EmdTimes<T> extends StatelessWidget {
  const EmdTimes({
    super.key,
    required this.label,
    required this.times,
    required this.chosen,
    required this.onChanged,
    this.partOf,
  });
  final String label;
  final List<({T value, String words, bool off})> times;
  final T? chosen;
  final ValueChanged<T> onChanged;
  final DayPart Function(T value)? partOf;

  @override
  Widget build(BuildContext context) {
    final partOf = this.partOf;
    if (partOf == null) return EmdSlab(label: label, children: [_grid(context, times)]);
    return EmdSlab(
      label: label,
      children: [
        for (final part in DayPart.values)
          if (times.where((t) => partOf(t.value) == part).toList() case final some when some.isNotEmpty)
            Row(
              spacing: 8,
              children: [
                EmdObject(part.obj, size: 30),
                Expanded(child: _grid(context, some)),
              ],
            ),
      ],
    );
  }

  /// As many beside each other as fit with the letters the person has set.
  Widget _grid(BuildContext context, List<({T value, String words, bool off})> times) => LayoutBuilder(
    builder: (context, box) {
      final least = MediaQuery.textScalerOf(context).scale(66),
          count = ((box.maxWidth + 4) / (least + 4)).floor().clamp(1, 4);
      final width = (box.maxWidth - 4 * (count - 1)) / count;
      return Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [for (final t in times) SizedBox(width: width, child: _time(context, t))],
      );
    },
  );

  Widget _time(BuildContext context, ({T value, String words, bool off}) t) {
    final c = context.c, on = t.value == chosen;
    return SoftPress(
      onPressed: t.off ? null : () => onChanged(t.value),
      on: on,
      flat: true,
      held: on,
      deep: 3,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Center(
          heightFactor: 1,
          child: Text(
            t.words,
            textAlign: TextAlign.center,
            style: EmdType.text.digits.copyWith(
              color: on ? c.actionText : (t.off ? c.faint : c.fg),
              fontWeight: on ? FontWeight.w700 : FontWeight.w600,
              decoration: t.off ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Less and more, one at a time. Holding a key goes on by itself, for a count that is far off.
class EmdStepper extends StatefulWidget {
  const EmdStepper({
    super.key,
    required this.value,
    required this.onChanged,
    required this.less,
    required this.more,
    this.min = 0,
    this.max = 99,
    this.step = 1,
    this.words,
  });
  final num value, min, max, step;
  final ValueChanged<num> onChanged;

  /// The spoken names of the two keys: "Less Metformin", "More Metformin".
  final String less, more;

  /// What stands in the middle. Left out, the number.
  final String? words;

  @override
  State<EmdStepper> createState() => _EmdStepperState();
}

class _EmdStepperState extends State<EmdStepper> {
  Timer? _held;

  /// The value one step on. Null at the end. From half a tablet the last step goes to none.
  num? _next(num step) {
    final to = (widget.value + step).clamp(widget.min, widget.max);
    return to == widget.value ? null : to;
  }

  void _hold(num step) {
    _let();
    _held = Timer.periodic(const Duration(milliseconds: 80), (_) {
      final to = _next(step);
      to == null ? _let() : widget.onChanged(to);
    });
  }

  void _let() => _held?.cancel();

  @override
  void dispose() {
    _let();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Relief(
      dent: true,
      deep: 3,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(context.c.well),
      edge: BorderSide(color: context.c.edge),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            _key(context, EmdIcons.dash, widget.less, -widget.step),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: EmdSpace.target),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  widget.words ?? '${widget.value}',
                  textAlign: TextAlign.center,
                  style: EmdType.text.strong.digits.copyWith(color: context.c.fg),
                ),
              ),
            ),
            _key(context, EmdIcons.plus, widget.more, widget.step),
          ],
        ),
      ),
    ),
  );

  Widget _key(BuildContext context, EmdIcon icon, String say, num step) {
    final to = _next(step);
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: (_) => _hold(step),
      onLongPressEnd: (_) => _let(),
      child: SoftPress(
        onPressed: to == null ? null : () => widget.onChanged(to),
        label: say,
        e: 3,
        light: const Color(0x00000000),
        flat: to == null,
        fill: context.c.face,
        child: SizedBox.square(
          dimension: EmdSpace.target,
          child: Center(child: Ic(icon, size: 18, color: to == null ? context.c.faint : context.c.muted)),
        ),
      ),
    );
  }
}

/// A value you slide to, such as how bad a pain is. [say] turns a value into words.
class EmdSlider extends StatelessWidget {
  const EmdSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.say,
    this.min = 0,
    this.max = 10,
    this.steps = 10,
  });
  final double value, min, max;
  final ValueChanged<double> onChanged;
  final String label;
  final String Function(double) say;
  final int steps;

  double _snap(double share) => min + (share.clamp(0, 1) * steps).round() * (max - min) / steps;

  @override
  Widget build(BuildContext context) {
    final c = context.c, share = ((value - min) / (max - min)).clamp(0.0, 1.0), one = (max - min) / steps;
    final more = (value + one).clamp(min, max), less = (value - one).clamp(min, max);
    return Semantics(
      slider: true,
      label: label,
      value: say(value),
      increasedValue: say(more),
      decreasedValue: say(less),
      onIncrease: value < max ? () => onChanged(more) : null,
      onDecrease: value > min ? () => onChanged(less) : null,
      child: LayoutBuilder(
        builder: (context, box) {
          void to(Offset at) => onChanged(_snap((at.dx - 16) / (box.maxWidth - 32)));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (d) => to(d.localPosition),
            onHorizontalDragUpdate: (d) => to(d.localPosition),
            child: SizedBox(
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Relief(
                    dent: true,
                    deep: 2,
                    shape: const ReliefShape.pill(),
                    fill: EmdFill.flat(c.well),
                    edge: BorderSide(color: c.edge),
                    child: const SizedBox(height: 14, width: double.infinity),
                  ),
                  Align(
                    alignment: Alignment(share * 2 - 1, 0),
                    child: const Relief(
                      up: true,
                      e: 3,
                      light: Color(0x00000000),
                      shape: ReliefShape.pill(),
                      fill: EmdColors.knob,
                      child: SizedBox.square(dimension: 32),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
