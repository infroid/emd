import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import '../records_controller.dart';

/// Somebody at a glance: what to be careful with, what is followed, what they take, what happened.
class RecordView extends StatelessWidget {
  const RecordView(this.p, {super.key});
  final PatientRecord p;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          '${p.name}, ${p.age}',
          lead: PatientFace(p.name),
          sub: p.about.isEmpty ? w.sex(p.sex) : p.about.join(', '),
          end: p.shares
              ? EmdButton.secondary(
                  w.patientsShared,
                  small: true,
                  onPressed: () => context.open('dxPatientTrack', {'id': 'pt-sunita'}),
                )
              : null,
        ),
        const Gap.s(),
        EmdStateLine(
          p.allergy == null ? w.allergyNone : w.allergyTo(p.allergy!),
          icon: p.allergy == null ? EmdIcons.checkCircle : EmdIcons.exclamationTriangle,
          tone: p.allergy == null ? Tone.muted : Tone.bad,
        ),
        if (p.followed.isNotEmpty) ...[
          const Gap(),
          EmdSlab(
            children: [
              for (final f in p.followed)
                EmdRow(
                  f.name,
                  sub: '${f.value} ${f.unit}',
                  subTone: f.high ? Tone.warn : Tone.muted,
                  end: EmdSpark(f.values, lo: f.lo, hi: f.hi),
                  opens: true,
                  onPressed: () => context.sheet<void>((_) => _TrendSheet(f)),
                ),
            ],
          ),
        ],
        if (p.medicines.isNotEmpty) ...[
          EmdSection(w.patientsTakes),
          EmdSlab(
            children: [for (final (name, how) in p.medicines) EmdRow(name, obj: Obj.tablet, sub: how)],
          ),
        ],
        EmdSection(w.patientsHappened),
        if (p.lines.isEmpty)
          EmdEmpty(w.nothingHere, obj: Obj.records)
        else
          EmdSlab(
            children: [for (final l in p.lines) EmdRow(l.title, obj: l.obj, sub: l.sub, when: l.when)],
          ),
      ],
    );
  }
}

class _TrendSheet extends StatelessWidget {
  const _TrendSheet(this.f);
  final Followed f;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: f.name,
    sub: context.words.patientsLastVisits(f.values.length),
    children: [
      EmdBig(f.value, unit: f.unit, tone: f.high ? Tone.warn : Tone.muted),
      const Gap(),
      EmdTrend(f.values, lo: f.lo, hi: f.hi, label: '${f.name}: ${f.values.join(', ')}'),
    ],
  );
}
