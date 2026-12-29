import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measures.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/visit_notes.dart';
import '../../../shared/vitals.dart';
import '../consult_controller.dart';

/// What the clinic knows from before, and the way to the page that the patient shares.
class VitalsSheet extends StatelessWidget {
  const VitalsSheet(this.visit, {super.key, required this.onShared, required this.onToday});
  final ClinicVisit visit;
  final VoidCallback onShared, onToday;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.consultVitalsAndHistory,
    foot: [EmdButton.secondary(context.words.done, onPressed: context.closeSheet<void>)],
    children: [
      VitalsView(
        visit,
        sheet: true,
        onToday: onToday,
        onShared: () {
          context.closeSheet<void>();
          onShared();
        },
      ),
    ],
  );
}

/// The last readings, what the patient has and takes, and the way to the page they share.
class VitalsView extends ConsumerWidget {
  const VitalsView(this.visit, {super.key, required this.onShared, required this.onToday, this.sheet = false});
  final ClinicVisit visit;
  final VoidCallback onShared, onToday;

  /// It stands in a sheet, which closes before a page opens.
  final bool sheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, h = visit.history, now = ref.watch(vitalsProvider).value?[visit.id];
    final today = now?.at == null ? null : now, note = ref.watch(visitNotesProvider).value?[visit.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (today != null) ...[
          EmdFactLines([
            if (today.pressure != null) FactLine(w.vitalPressure, '${today.pressure} mmHg'),
            for (final e in today.values.entries)
              if (e.key != Vital.upper && e.key != Vital.lower)
                FactLine(context.vitalName(e.key), context.vitalShown(e.key, e.value)),
            if (note != null && note.complaint.isNotEmpty) FactLine(w.consultComplaint, note.complaint),
            if (note != null && note.found.isNotEmpty) FactLine(w.consultFound, note.found),
          ]),
          const Gap.s(),
          Words.small(w.consultMeasuredBy(today.by ?? '', context.say.time(today.at!))),
          const Gap(),
        ],
        if (!visit.signed) ...[
          EmdButton.secondary(
            today == null ? w.consultWriteToday : w.consultChangeToday,
            icon: EmdIcons.pencil,
            wide: true,
            onPressed: () {
              if (sheet) context.closeSheet<void>();
              onToday();
            },
          ),
          EmdSection(w.consultBeforeToday),
        ],
        if (h == null)
          Words(w.consultNothingRecorded, tone: Tone.muted)
        else ...[
          EmdRings([
            for (final r in h.readings) _reading(context, r),
            if (h.lastVisitOn != null) _lastVisit(context, h.lastVisitOn!),
          ]),
          const Gap(),
          EmdFactLines([
            if (h.conditions.isNotEmpty) FactLine(w.consultHas, h.conditions.join(', ')),
            if (h.medicines.isNotEmpty)
              FactLine(
                w.consultTakes,
                h.medicines.map((m) => '${m.fullName}, ${context.timesOf(m).toLowerCase()}').join('\n'),
              ),
          ]),
        ],
        if (visit.patientId != null) ...[
          const Gap(),
          EmdSlab(
            children: [
              EmdRow(
                w.consultWhatShared(context.firstNameOf(visit.name, starts: true)),
                obj: Obj.records,
                sub: w.consultSharedLogged,
                onPressed: onShared,
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// An older value has its date with it.
  RingItem _reading(BuildContext context, ClinicReading r) {
    final today = r.measuredOn.since(context.say.now.indiaDay) == 0;
    return RingItem(
      context.measureNameOf(r.measure),
      number: context.measured(r.measure, r.value, r.secondValue),
      unit: r.unit,
      sub: today ? null : context.say.date(r.measuredOn),
      tone: RingPart.todo,
    );
  }

  RingItem _lastVisit(BuildContext context, Day day) => RingItem(
    context.words.consultLastVisit,
    number: '${day.day}',
    unit: context.say.month(day.month),
    say: '${context.words.consultLastVisit}, ${context.say.date(day)}',
  );
}
