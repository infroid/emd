import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// How a measured value is written and drawn everywhere in the app.
extension MeasureWords on BuildContext {
  String nameOf(Measure m) => m.name.of(say.locale);

  /// The value alone: "124/79", "6,420", "6 h 42 min", "Good", "12 Jun".
  String valueOf(Measure m, Reading r) => switch (m.shape) {
    Shape.pair => '${say.number(r.value)}/${say.number(r.low ?? 0)}',
    Shape.span => say.span(Duration(minutes: r.value.round())),
    Shape.choice => m.choices[r.value.round().clamp(0, m.choices.length - 1)].of(say.locale),
    Shape.event => say.day(r.at),
    _ => say.number(r.value, decimals: m.decimals),
  };

  /// What to say about it next to the value: against the target, how old it is, or that there is no target. Null when all is well.
  String? remarkOn(MeasureNow m) => switch (m.look) {
    Look.never => words.notMeasuredYet,
    Look.old => words.daysOld(m.age!.inDays < 1 ? 1 : m.age!.inDays),
    Look.off => m.against == Against.above ? words.aboveTarget : words.belowTarget,
    Look.plain when m.target != null || !m.measure.canHaveTarget => null,
    Look.plain => words.noTarget,
    Look.fine => null,
  };

  /// The whole of it for a screen reader: "Fasting sugar, 112 mg/dL, Above target".
  String sayMeasure(MeasureNow m) => [
    nameOf(m.measure),
    if (m.last != null) '${valueOf(m.measure, m.last!)} ${m.measure.unit}'.trim(),
    ?remarkOn(m),
  ].join(', ');

  /// A small dial for [EmdRings].
  RingItem measureRing(MeasureNow m, {VoidCallback? onPressed}) {
    final last = m.last, plain = last == null || m.measure.shape == Shape.choice || m.measure.shape == Shape.event;
    return RingItem(
      nameOf(m.measure),
      number: plain ? null : valueOf(m.measure, last),
      unit: plain || m.measure.unit.isEmpty ? null : m.measure.unit,
      obj: plain ? measureObj(m.measure) : null,
      fill: ringOf(m),
      tone: toneOf(m),
      sub: remarkOn(m),
      say: sayMeasure(m),
      onPressed: onPressed,
    );
  }

  /// The colour of its ring. Without a target it has none.
  RingPart toneOf(MeasureNow m) => switch (m.look) {
    Look.off => RingPart.watch,
    Look.plain => RingPart.todo,
    _ => RingPart.done,
  };

  /// How full the ring is: a share of the goal, else the place on the scale with the target marked. Null without a value or a scale.
  RingFill? ringOf(MeasureNow m) {
    final value = m.last?.value, goal = m.target?.goal, scale = m.measure.scale;
    if (value == null) return null;
    if (goal != null && m.measure.shape == Shape.dayTotal) return RingShare((value / goal).clamp(0, 1).toDouble());
    if (scale == null) return null;
    return RingGauge(
      value.toDouble(),
      min: scale.$1.toDouble(),
      max: scale.$2.toDouble(),
      lo: m.target?.low?.toDouble(),
      hi: m.target?.high?.toDouble(),
    );
  }
}
