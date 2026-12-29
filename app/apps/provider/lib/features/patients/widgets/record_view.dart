import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/allergy_sheet.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/result_range.dart';
import '../records_controller.dart';

/// Somebody at a glance: what to be careful with, what is followed, what they take, what happened. Every line opens.
class RecordView extends ConsumerStatefulWidget {
  const RecordView(this.p, {super.key});
  final PatientRecord p;

  @override
  ConsumerState<RecordView> createState() => _RecordViewState();
}

class _RecordViewState extends ConsumerState<RecordView> with Busy {
  PatientRecord get p => widget.p;

  void _allergies() => context.sheet<void>(
    (_) => AllergySheet(p.name, p.allergies, save: (now) => ref.read(recordsProvider.notifier).setAllergies(p.id, now)),
  );

  void _open(RecordLine l) =>
      l.rx == null ? context.sheet<void>((_) => _LineSheet(l)) : context.open('dxSigned', {'id': l.rx!});

  @override
  Widget build(BuildContext context) {
    final w = context.words, known = p.allergies.status == AllergyStatus.known, who = {'id': p.id, 'name': p.name};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          '${p.name}, ${p.age}',
          lead: PatientFace(p.name),
          sub: [w.sex(p.sex), ...p.about].join(', '),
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
          context.allergyLine(p.allergies),
          icon: p.allergies.status == AllergyStatus.noneKnown ? EmdIcons.checkCircle : EmdIcons.exclamationTriangle,
          tone: known ? Tone.bad : (p.allergies.status == AllergyStatus.notAsked ? Tone.warn : Tone.muted),
          action: p.allergies.status == AllergyStatus.notAsked ? w.patientsAsk : w.change,
          onAction: _allergies,
        ),
        const Gap(),
        EmdKeys([
          KeyItem(
            w.callVerb,
            icon: EmdIcons.telephone,
            onPressed: busy ? null : () => attempt(() => ref.read(phoneToolsProvider).call(p.phone)),
          ),
          KeyItem(w.patientsWrite, icon: EmdIcons.chatDots, onPressed: () => context.open('dxWrite', who)),
          KeyItem(w.patientsLetter, icon: EmdIcons.envelope, onPressed: () => context.open('dxLetters', who)),
          if (p.isChild)
            KeyItem(w.patientsGrowth, icon: EmdIcons.graphUp, onPressed: () => context.open('dxChild', {'id': p.id})),
        ]),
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
            children: [
              for (final l in p.lines) EmdRow(l.title, obj: l.obj, sub: l.sub, when: l.when, onPressed: () => _open(l)),
            ],
          ),
      ],
    );
  }
}

/// A report with its values, or what the doctor wrote.
class _LineSheet extends StatelessWidget {
  const _LineSheet(this.l);
  final RecordLine l;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: l.title,
    sub: '${l.sub}, ${l.when}',
    children: [
      if (l.note != null) Words(l.note!),
      for (final (i, r) in l.results.indexed) ...[if (i > 0) const Gap(), ResultRange(r)],
    ],
  );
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
