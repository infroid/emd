import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/people.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/records.dart';
import '../../../shared/signed_rx.dart';
import '../../../shared/visit_notes.dart';
import '../../../shared/vitals.dart';
import '../consult_controller.dart';
import '../listening.dart';
import 'medicine_line.dart';
import 'rest_of_draft.dart';

/// Everything once more, in words, before the name of the doctor stands under it. It answers with the signed visit.
///
/// What a prescription has to hold in India, and whether this counts as a signature, is for a lawyer to confirm.
class SignSheet extends ConsumerStatefulWidget {
  const SignSheet(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  ConsumerState<SignSheet> createState() => _SignSheetState();
}

class _SignSheetState extends ConsumerState<SignSheet> with Busy {
  /// One for this sheet: a second tap, or a try after a lost answer, is the same signature.
  final _key = newKey();
  ClinicVisit get _visit => widget.visit;

  /// The version is the one on this sheet. If somebody changed the draft in the meantime, the server says no, and the doctor reads again.
  Future<void> _sign() async {
    late ClinicVisit signed;
    final w = context.words;
    final done = await attempt(
      () async => signed = await ref.read(clinicRepository).sign(_visit.id, version: _visit.draft.version, key: _key),
      refused: (code) => switch (code) {
        'draft_changed' => w.consultLookAgain,
        'not_the_doctor' => w.consultNotTheDoctor,
        _ => w.consultNotSigned,
      },
    );
    if (!done || !mounted) return;
    await ref.read(listeningProvider(_visit.id).notifier).forget();
    await _keep(signed);
    if (mounted) context.closeSheet(signed);
  }

  /// What the patient takes until now and is not on this prescription: taken off by the doctor, or going on as it was.
  ({List<Taken> stops, List<Taken> goOn}) _before(PatientRecord? file) {
    final lines = _visit.draft.medicines, off = ref.read(takenOffProvider(_visit.id).notifier).outOf(lines);
    bool isIn(Iterable<String> names, Taken t) => names.any((n) => sameMedicine(n, t.medicine.name));
    final rest = [...?file?.taken.where((t) => !isIn(lines.map((l) => l.medicine.name), t))];
    return (
      stops: [
        for (final t in rest)
          if (isIn(off, t)) t,
      ],
      goOn: [
        for (final t in rest)
          if (!isIn(off, t)) t,
      ],
    );
  }

  /// Puts it with the other prescriptions, to open, print and correct. It is signed already, whether this works or not.
  Future<void> _keep(ClinicVisit signed) async {
    final measured = ref.read(vitalsProvider).value?[signed.id], note = ref.read(visitNotesProvider).value?[signed.id];
    final rx = SignedRx.of(
      signed,
      vitals: measured?.at == null ? const {} : measured!.values,
      complaint: note?.complaint ?? '',
      found: note?.found ?? '',
    );
    final file = ref.read(recordsProvider).value?.where((p) => p.id == rx.person).firstOrNull,
        files = ref.read(filesProvider.notifier);
    for (final t in _before(file).stops) {
      await files.stop(rx.person, t.medicine.name).onError((_, _) {});
    }
    await ref.read(signedRxProvider.notifier).add(rx).onError((_, _) {});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = _visit.draft, next = d.nextVisitInDays;
    final before = _before(ref.recordOf(personOf(_visit.patientId)));
    String names(List<Taken> all) => all.map((t) => t.medicine.fullName).join(', ');
    return EmdSheet(
      title: w.consultSignFor(_visit.name ?? w.thePatient),
      foot: [
        EmdButton(w.consultSignAndSend(context.firstNameOf(_visit.name)), onPressed: busy ? null : _sign),
        EmdButton.quiet(w.notYet, onPressed: busy ? null : () => context.closeSheet<ClinicVisit>()),
      ],
      children: [
        for (final line in d.medicines)
          EmdRow(
            line.medicine.fullName,
            obj: line.medicine.obj,
            sub: [context.doseOf(line.medicine), context.lengthOf(line.medicine)!.toLowerCase()].join(', '),
            under: context.marksOf(line, complete: true),
          ),
        const Gap.s(),
        EmdFactLines([
          if (before.stops.isNotEmpty) FactLine(w.consultStops, names(before.stops), Tone.warn),
          if (before.goOn.isNotEmpty) FactLine(w.consultGoesOn, names(before.goOn)),
          FactLine(w.consultAllergies, context.allergyLine(_visit.allergies)),
          for (final m in d.medicines)
            if (m.allergyReason case final reason?) FactLine(m.medicine.name, reason, Tone.warn),
          if (d.uncheckedAllergies.isNotEmpty)
            FactLine(w.consultNotChecked, d.uncheckedAllergies.map(firstLetterUp).join(', '), Tone.warn),
          if (d.diagnoses.isNotEmpty) FactLine(w.consultDiagnosis, d.diagnoses.map(context.diagnosisOf).join(', ')),
          if (d.tests.isNotEmpty) FactLine(context.testsWhen(d.testsInMonths), d.tests.join(', ')),
          if (d.advice != null) FactLine(w.consultAdvice, d.advice!),
          FactLine(
            w.consultNextVisit,
            next == null
                ? w.consultNone
                : [
                    context.say.date(context.say.now.indiaDay.add(next), weekday: true),
                    (d.remindPatient ? w.consultReminderOn : w.consultReminderOff).toLowerCase(),
                  ].join(', '),
          ),
        ]),
        if (d.medicines.length > 1) ...[const Gap.s(), Words.small(w.consultClashesNotChecked, tone: Tone.warn)],
        const Gap(),
        Words.small('${_visit.doctor.name}, ${_visit.registrationNumber}'),
      ],
    );
  }
}
