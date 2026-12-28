import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../doctor_controller.dart';

/// The page as the doctor sees it: the values, one line with its target, what to talk about.
class OnePageView extends StatelessWidget {
  const OnePageView(this.page, {super.key});
  final OnePage page;

  @override
  Widget build(BuildContext context) {
    final w = context.words, doses = page.doses, line = page.line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRings(size: 96, [
          for (final m in page.measures) _ring(context, m),
          if (doses != null)
            RingItem(
              w.trackDoses,
              number: w.trackShare(100 * doses.taken ~/ doses.planned),
              fill: RingShare(doses.taken / doses.planned),
              say: w.trackDosesTaken(doses.taken, doses.planned),
            ),
        ]),
        if (line != null) ...[const Gap(), ..._line(context, line)],
        const Gap(),
        EmdNote(w.trackAtHome, icon: EmdIcons.house),
        if (page.notes.isNotEmpty) ...[
          EmdSection(w.trackTalk),
          EmdSlab(children: [for (final n in page.notes) _note(context, n)]),
        ],
      ],
    );
  }

  RingItem _ring(BuildContext context, PageMeasure m) {
    final w = context.words, now = m.now, dial = context.dialOf(now.measure, m.last);
    return RingItem(
      context.nameOf(now.measure),
      number: dial?.$1,
      fill: context.ringOf(now),
      tone: context.toneOf(now),
      say: [
        context.nameOf(now.measure),
        context.fullOf(now.measure, m.last),
        if (now.off) context.remarkOn(now)!,
        w.trackLast('readings', m.readings.length),
      ].join(', '),
    );
  }

  List<Widget> _line(BuildContext context, PageMeasure m) {
    final w = context.words, measure = m.now.measure, target = m.now.target;
    final values = [for (final r in m.readings) r.value]..sort();
    // what the server gets as a target is only the one a doctor set
    final aim = target?.setBy == null ? null : target;
    // the name of this one says "fasting" already
    final said = measure.id == 'glucose' && aim != null ? Target(low: aim.low, high: aim.high) : aim;
    final words = [context.nameOf(measure), if (said != null) w.trackAim(context.targetOf(measure, said))].join(', ');
    final span = w.trackSpan(context.amountOf(measure, values.first), context.amountOf(measure, values.last));
    return [
      EmdTrend(
        [for (final r in m.readings) r.value.toDouble()],
        lo: aim?.low?.toDouble(),
        hi: aim?.high?.toDouble(),
        label: '$words, ${w.trackLast('readings', m.readings.length)}, $span',
      ),
      const Gap.s(),
      ExcludeSemantics(child: Words.small(words)),
    ];
  }

  Widget _note(BuildContext context, PageNote n) {
    final w = context.words, name = context.nameOf(n.measure);
    final sub = switch (n.kind) {
      DoctorViewNoteKind.symptom => n.days.map(context.say.date).join(', '),
      DoctorViewNoteKind.testDue when n.days.isEmpty => w.notTested,
      DoctorViewNoteKind.testDue => w.trackLastOn(context.say.date(n.days.single)),
    };
    return EmdRow(name, obj: measureObj(n.measure), sub: sub, subTone: Tone.warn);
  }
}
