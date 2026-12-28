import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/cared_person.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/visit_words.dart';

/// The day of one person as whoever looks after them sees it. The person can open the same view, so both know what is shown. It says
/// what was marked and when that was heard, and never that a dose was not taken.
class CaredDayView extends StatelessWidget {
  const CaredDayView(this.shown, {super.key, required this.now});
  final CaredDay shown;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final p = shown.person, day = shown.day, doses = day?.doses ?? const <CareDose>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CaredDial(p, doses: day?.doses, now: now),
        const Gap(),
        _state(context, doses),
        if (doses.any((d) => d.medicine != null)) ...[
          const Gap.slab(),
          EmdSlab(children: [for (final d in doses) _dose(context, d)]),
        ],
        if (shown.visit != null || (day?.lowStock ?? const []).isNotEmpty) ...[
          const Gap.slab(),
          EmdSlab(
            children: [
              if (shown.visit case final visit?) _visit(context, visit),
              for (final s in day?.lowStock ?? const <CareLowStock>[]) _low(context, s),
            ],
          ),
        ],
        if (day?.readings case final readings? when readings.isNotEmpty) ...[
          EmdSection(context.careItem(CareItem.readings)),
          EmdRings([for (final r in readings) ?_reading(context, r)]),
        ],
      ],
    );
  }

  /// Under the dial: what is not marked, what to do about it, and how old the news is.
  Widget _state(BuildContext context, List<CareDose> doses) {
    final w = context.words, p = shown.person, missed = doses.where((d) => d.isMissed(now)).toList();
    final heard = shown.day?.madeAt ?? p.madeAt, count = missed.isEmpty ? p.dosesMissed ?? 0 : missed.length;
    if (heard == null) return Words(w.familyNothingSent, tone: Tone.muted, center: true);
    // the phone was not heard of since the dose was due, so it may just be off
    final silent = missed.isNotEmpty && heard.isBefore(missed.last.at);
    return Column(
      children: [
        if (count > 0) ...[
          Words.title(w.careNotMarked(count), center: true),
          Words(w.familyAskFirst, center: true), // for a clinician to confirm
        ],
        Words(
          silent ? w.familyNewsSince(context.say.time(heard)) : w.familyAsOf(context.say.time(heard)),
          tone: silent ? Tone.warn : Tone.muted,
          center: true,
        ),
      ],
    );
  }

  Widget _dose(BuildContext context, CareDose d) {
    final w = context.words, taken = d.takenAt, missed = d.isMissed(now);
    return EmdRow(
      d.medicine ?? w.familyADose,
      icon: taken != null ? EmdIcons.checkCircle : (missed ? EmdIcons.exclamationCircle : EmdIcons.clock),
      sub: missed ? w.familyMarkMissing : null,
      subTone: Tone.warn,
      // the time it was marked, else the time it is due: the sign in front tells them apart
      when: context.say.time(taken ?? d.at),
      say: [
        d.medicine ?? w.familyADose,
        if (taken != null) w.familyMarkedAt(context.say.time(taken)) else context.say.time(d.at),
        if (missed) w.familyMarkMissing,
      ].join(', '),
    );
  }

  Widget _visit(BuildContext context, CareVisit v) => EmdRow(
    v.doctorName,
    lead: EmdAvatar(initialsOf(v.doctorName), pic: pictureOf(v.doctorName)),
    sub: [context.say.time(v.startsAt), ?(v.video ? context.words.familyVideo : v.place)].join(', '),
    end: context.leafOf(v.startsAt),
  );

  Widget _low(BuildContext context, CareLowStock s) => EmdRow(
    s.medicine,
    obj: Obj.box,
    sub: context.words.familyLeftOver(
      '${context.say.number(s.left, decimals: 0)} ${context.words.medicineUnit(s.unit.name, s.left)}',
    ),
    subTone: Tone.warn,
  );

  /// The number, its name and when. No target and no colour: it is not checked by anybody. Null for a measure this app does not know.
  RingItem? _reading(BuildContext context, CareReading r) {
    final m = findMeasure(r.measure);
    if (m == null) return null;
    final reading = Reading(measure: m.id, at: r.at, value: r.value, low: r.secondValue, source: Source.person);
    final (number, unit) = context.dialOf(m, reading) ?? (context.valueOf(m, reading), '');
    return RingItem(
      context.nameOf(m),
      number: number,
      unit: unit.isEmpty ? null : unit,
      under: context.say.dayTime(r.at),
      say: [context.nameOf(m), context.fullOf(m, reading), context.say.dayTime(r.at)].join(', '),
    );
  }
}
