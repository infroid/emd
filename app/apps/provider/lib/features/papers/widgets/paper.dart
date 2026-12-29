import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/signed_rx.dart';
import '../../../shared/vitals.dart';

/// The prescription as it comes out of the printer. What has to stand on it in India is for a lawyer to confirm.
class RxPaper extends StatelessWidget {
  const RxPaper(this.rx, this.version, {super.key, required this.letterhead});
  final SignedRx rx;
  final RxVersion version;

  /// Without: the paper has the name of the clinic printed on it already.
  final bool letterhead;

  @override
  Widget build(BuildContext context) {
    final w = context.words, v = version, day = v.signedAt.indiaDay;
    return EmdSlab.pad(
      children: [
        SideBySide(
          start: letterhead
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Words.head(rx.doctor),
                    Words.small('${rx.clinic}\n${w.papersRegistration(rx.registration)}'),
                  ],
                )
              : const SizedBox(height: 84),
          // the same code as after signing: the app of the patient reads it from the paper
          end: EmdQr('https://example.com/v/${rx.id}', label: w.papersCode, size: 84, onSlab: true),
        ),
        const Gap(),
        SideBySide(
          start: Words([context.patientName(rx.name), ?context.ageAndSex(rx.age, rx.sex)].join(', '), strong: true),
          end: Words.small(context.say.date(day)),
        ),
        Words.small(
          context.allergyLine(rx.allergies),
          tone: rx.allergies.status == AllergyStatus.known ? Tone.bad : Tone.muted,
        ),
        if (_measured(context) case final line when line.isNotEmpty) Words.small(line),
        if (rx.complaint.isNotEmpty) Words.small(rx.complaint),
        if (rx.found.isNotEmpty) Words.small(rx.found),
        const Gap(),
        if (v.diagnoses.isNotEmpty) ...[
          Words([for (final d in v.diagnoses) d.suspected ? w.papersSuspected(d.name) : d.name].join(', ')),
          const Gap.s(),
        ],
        for (final (i, m) in v.medicines.indexed) ...[
          Words('${i + 1}. ${m.fullName}', strong: true),
          Words.small([context.doseOf(m), ?context.lengthOf(m)?.toLowerCase()].join(', ')),
          const Gap.s(),
        ],
        if (v.tests.isNotEmpty) Words.small('${w.papersTests}: ${v.tests.join(', ')}'),
        if (v.advice != null) Words.small(v.advice!),
        if (v.nextVisitInDays != null)
          Words.small('${w.papersNext}: ${context.say.date(day.add(v.nextVisitInDays!), weekday: true)}'),
        const Gap(),
        Words.small(
          v.number == 1
              ? w.papersSignedAt(context.say.dayTime(v.signedAt))
              : w.papersReplaces(v.number, context.say.dayTime(v.signedAt)),
        ),
      ],
    );
  }

  String _measured(BuildContext context) {
    final all = Measured(rx.vitals);
    return [
      if (all.pressure != null) '${context.words.vitalPressure} ${all.pressure}',
      for (final e in rx.vitals.entries)
        if (e.key != Vital.upper && e.key != Vital.lower)
          '${context.vitalName(e.key).toLowerCase()} ${context.vitalShown(e.key, e.value)}',
    ].join(', ');
  }
}
