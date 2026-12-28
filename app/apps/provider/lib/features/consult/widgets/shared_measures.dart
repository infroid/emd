import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measures.dart';

const _dosesTaken = 'doses_taken';

/// The first three measures side by side, then the one with a line over time.
class SharedMeasures extends StatelessWidget {
  const SharedMeasures(this.page, {super.key});
  final SharedPatientPage page;

  static const mostRings = 3;

  @override
  Widget build(BuildContext context) {
    final drawn = page.measures.where((m) => (m.trend?.length ?? 0) > 1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRings([for (final m in page.measures.take(mostRings)) _ring(context, m)], size: 96),
        for (final m in drawn) ...[const Gap(), _Line(m)],
      ],
    );
  }

  RingItem _ring(BuildContext context, SharedMeasure m) {
    final doses = m.measure == _dosesTaken, scale = measureBehind(m.measure)?.scale, target = m.target;
    final value = _valueOf(context, m), name = _nameOf(context, m);
    final off = target != null && (m.value < target.low || m.value > target.high);
    return RingItem(
      name,
      number: value,
      tone: off ? RingPart.watch : RingPart.done,
      say: [
        name,
        [value, if (!doses) ?m.unit].join(' '),
        _standsOn(context, m),
      ].join(', '),
      fill: doses
          ? RingShare(m.value.toDouble())
          : (scale == null
                ? null
                : RingGauge(
                    m.value.toDouble(),
                    min: scale.$1.toDouble(),
                    max: scale.$2.toDouble(),
                    lo: target?.low.toDouble(),
                    hi: target?.high.toDouble(),
                  )),
    );
  }
}

String _nameOf(BuildContext context, SharedMeasure m) => switch (m.measure) {
  _dosesTaken => context.words.consultDosesTaken,
  // the full name does not fit under a ring
  'blood_pressure' => context.words.consultPressure,
  final key => context.measureNameOf(key),
};

String _valueOf(BuildContext context, SharedMeasure m) => m.measure == _dosesTaken
    ? '${context.say.number(m.value * 100)}%'
    : context.measured(m.measure, m.value, m.secondValue);

/// "14 readings, was 168".
String _standsOn(BuildContext context, SharedMeasure m) {
  final w = context.words, before = m.valueBefore;
  return [
    m.measure == _dosesTaken ? w.consultOfDoses(m.readings) : w.consultReadings(m.readings),
    if (before != null) before == m.value ? w.consultNoChange : w.consultBefore(context.measured(m.measure, before)),
  ].join(', ');
}

/// Every measure with its unit, and what it stands on.
void openMeasures(BuildContext context, SharedPatientPage page) {
  final w = context.words;
  context.sheet<void>(
    (_) => EmdSheet(
      title: w.consultSince(context.say.date(page.period.from)),
      sub: w.consultMeasuredAtHome,
      children: [
        for (final m in page.measures)
          EmdRow(
            _nameOf(context, m),
            sub: _standsOn(context, m),
            value: _valueOf(context, m),
            unit: m.measure == _dosesTaken ? null : m.unit,
          ),
      ],
    ),
  );
}

/// One measure as a line, with the target as a band.
class _Line extends StatelessWidget {
  const _Line(this.m);
  final SharedMeasure m;

  @override
  Widget build(BuildContext context) {
    final w = context.words, name = context.measureNameOf(m.measure), points = m.trend!, target = m.target;
    String at(num v) => context.measured(m.measure, v);
    final caption = target == null ? name : w.consultBand(name, at(target.low), at(target.high));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdTrend(
          [for (final p in points) p.value.toDouble()],
          lo: target?.low.toDouble(),
          hi: target?.high.toDouble(),
          label: '${w.consultSayLine(name, points.length, at(points.first.value), at(points.last.value))}. $caption',
        ),
        const Gap.s(),
        Words.small(caption),
      ],
    );
  }
}

/// Something the patient wants the doctor to know, or a test that is due.
class SharedNoteRow extends StatelessWidget {
  const SharedNoteRow(this.note, {super.key});
  final SharedNote note;

  @override
  Widget build(BuildContext context) {
    final w = context.words, days = note.days.map((d) => context.say.date(d)).join(', ');
    return switch (note.kind) {
      SharedNoteKind.symptom => EmdRow(
        context.measureNameOf(note.about),
        obj: Obj.dizzy,
        sub: [days, if (note.words != null) note.words!.toLowerCase()].join(', '),
        subTone: Tone.warn,
      ),
      SharedNoteKind.testDue => EmdRow(
        context.measureNameOf(note.about),
        obj: Obj.lab,
        sub: note.days.isEmpty ? w.consultTestDue : w.consultLastTested(days),
      ),
    };
  }
}
