import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'visit_words.dart';

/// The measure with this id. Null when an old link asks for one that does not exist.
Measure? findMeasure(String id) => catalogue.where((m) => m.id == id).firstOrNull;

/// How a measured value is written and drawn everywhere in the app.
extension MeasureWords on BuildContext {
  String nameOf(Measure m) => m.name.of(say.locale);

  /// The value alone: "124/79", "6,420", "6 h 42 min", "Good", "12 Jun".
  String valueOf(Measure m, Reading r) => switch (m.shape) {
    Shape.pair => '${say.number(r.value)}/${say.number(r.low ?? 0)}',
    Shape.choice => m.choices[r.value.round().clamp(0, m.choices.length - 1)].of(say.locale),
    Shape.event => say.day(r.at),
    _ => amountOf(m, r.value),
  };

  /// One number of this measure: "112", "78.0", "7 h 30 min".
  String amountOf(Measure m, num value) => m.shape == Shape.span
      ? say.span(
          Duration(minutes: value.round()),
          hours: words.hourShort,
          minutes: words.minuteShort,
        )
      : say.number(value, decimals: m.decimals, exact: true);

  /// The value with its unit: "112 mg/dL".
  String fullOf(Measure m, Reading r) => '${valueOf(m, r)} ${unitOf(m)}'.trim();
  String unitOf(Measure m) => words.measureUnit(m.unit);

  /// The number on a dial and its unit. A length of time is short there: "6:42", "hours". Null for an answer in words and for a day.
  (String, String)? dialOf(Measure m, Reading r) => switch (m.shape) {
    Shape.choice || Shape.event => null,
    Shape.span => ('${r.value ~/ 60}:${'${r.value.round() % 60}'.padLeft(2, '0')}', words.hours),
    _ => (valueOf(m, r), unitOf(m)),
  };

  /// "9 days ago", "15 months ago". From 62 days on it is two months in every calendar.
  String agoOf(DateTime at) {
    final now = say.now.indiaDay, then = at.indiaDay, days = now.since(then);
    if (days < 62) return words.daysOld(days < 1 ? 1 : days);
    return words.monthsOld((now.year - then.year) * 12 + now.month - then.month - (now.day < then.day ? 1 : 0));
  }

  /// What to say about it next to the value: against the target, how old it is, or that there is no target. Null when all is well.
  String? remarkOn(MeasureNow m) => switch (m.look) {
    _ when m.danger != null => words.dangerSide(m.danger!.side.name),
    Look.never => neverOf(m.measure),
    Look.old => agoOf(m.last!.at),
    Look.off => m.against == Against.above ? words.aboveTarget : words.belowTarget,
    Look.plain when m.target != null || !m.measure.canHaveTarget => null,
    Look.plain => words.noTarget,
    Look.fine => null,
  };

  /// "Not measured", and for what a lab or a doctor does "Never done".
  String neverOf(Measure m) => switch (m.shape) {
    Shape.choice => words.notAnswered,
    Shape.event => words.notTested,
    _ => m.fromLab ? words.notTested : words.notMeasured,
  };

  /// "80 to 110, fasting", "below 130/85", "75 kg by 1 Aug". A band only means something for the state it was set for, so it says which.
  String targetOf(Measure m, Target t) {
    String write(num n) => m.shape == Shape.span ? amountOf(m, n) : say.number(n, decimals: m.decimals);
    final goal = t.goal, by = t.goalBy, low = t.low, high = t.high;
    final band = switch ((low, high)) {
      _ when !t.isBand && goal != null => '${write(goal)} ${unitOf(m)}'.trim(),
      (_, final high?) when m.shape == Shape.pair => words.targetBelow('${write(high)}/${write(t.secondHigh ?? 0)}'),
      (final low?, final high?) => words.targetBetween(write(low), write(high)),
      (final low?, null) => words.targetFrom(write(low)),
      (null, final high?) => words.targetUpTo(write(high)),
      _ => '',
    };
    return [
      if (by != null && !t.isBand) words.targetBy(band, say.date(by.indiaDay)) else band,
      if (t.fasting) words.targetFasting,
      if (t.atRest) words.targetAtRest,
    ].join(', ');
  }

  /// Whose target it is, then the target: "Dr. Rao's target, 80 to 110, fasting", "Your goal is 8,000 steps". Null without one.
  String? aimOf(MeasureNow m) {
    final target = m.target;
    if (target == null) return null;
    final aim = targetOf(m.measure, target);
    return switch (target.setBy) {
      final doctor? => words.targetOfDoctor(shortName(doctor), aim),
      _ when !target.isBand => words.targetGoal(aim),
      // nobody types a target for a lab value: it was printed on the report
      _ => m.measure.fromLab ? words.targetOfLab(aim) : words.targetOwn(aim),
    };
  }

  /// The whole of it for a screen reader: "Fasting sugar, 112 mg/dL, Above target".
  String sayMeasure(MeasureNow m) => [
    nameOf(m.measure),
    if (m.last != null) fullOf(m.measure, m.last!) else neverOf(m.measure),
    if (m.last != null) ?remarkOn(m),
  ].join(', ');

  /// A small dial for [EmdRings]. What needs a look is amber and says why. A value from a report or a visit says its day, and with [aged]
  /// every other one too.
  RingItem measureRing(MeasureNow m, {bool aged = false, VoidCallback? onPressed}) {
    final last = m.last, dial = last == null ? null : dialOf(m.measure, last), shape = m.measure.shape;
    final fine = last == null
        ? neverOf(m.measure)
        : shape == Shape.choice || shape == Shape.event
        ? valueOf(m.measure, last)
        : aged || m.measure.fromLab
        ? say.day(last.at)
        : null;
    // a face would look like an answer
    final open = last == null && shape == Shape.choice;
    return RingItem(
      nameOf(m.measure),
      number: dial?.$1,
      unit: (dial?.$2 ?? '').isEmpty ? null : dial!.$2,
      obj: dial != null || open ? null : answerObj(m) ?? measureObj(m.measure),
      icon: open ? EmdIcons.questionCircle : null,
      fill: ringOf(m),
      tone: toneOf(m),
      sub: remarkOn(m) ?? fine,
      say: sayMeasure(m),
      onPressed: onPressed,
    );
  }

  /// The colour of its ring and of the words under it. Without a target it has none.
  RingPart toneOf(MeasureNow m) => switch (m.look) {
    Look.off || Look.old => RingPart.watch,
    Look.plain || Look.never => RingPart.todo,
    Look.fine => RingPart.done,
  };

  /// How much of the goal of the day is done, else where the value lies against its target. Null without a value or a target: then there is
  /// nothing to compare, and no ring.
  RingFill? ringOf(MeasureNow m) {
    final value = m.last?.value, goal = m.target?.goal, scale = m.measure.scale;
    if (value == null) return null;
    if (goal != null && goal > 0 && m.measure.onceADay) {
      return RingShare((value / goal).clamp(0, 1).toDouble());
    }
    if (scale == null || m.target?.low == null && m.target?.high == null) return null;
    return RingGauge(
      value.toDouble(),
      min: scale.$1.toDouble(),
      max: scale.$2.toDouble(),
      lo: m.target?.low?.toDouble(),
      hi: m.target?.high?.toDouble(),
    );
  }
}

/// The face for the last answer in words, the best first. Null for anything else, and while there is no answer.
Obj? answerObj(MeasureNow m) => m.measure.shape == Shape.choice && m.last != null
    ? choiceObj(m.last!.value.round(), m.measure.choices.length)
    : null;

/// The face for answer [i] of [count], the best first.
Obj choiceObj(int i, int count) => i == 0 ? Obj.smile : (i >= count - 1 ? Obj.sad : Obj.neutral);
