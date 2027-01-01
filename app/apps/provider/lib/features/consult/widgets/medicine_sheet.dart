import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/line_form.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/reason_sheet.dart';
import '../../../shared/rx_ask.dart';
import '../../../shared/rx_check.dart';
import '../consult_controller.dart';
import 'checks.dart';
import 'medicine_line.dart';

/// Opens one line of the draft, or an empty form for another medicine.
void openMedicine(BuildContext context, ClinicVisit visit, DraftMedicine? line) =>
    context.sheet<void>((_) => _MedicineSheet(visit.id, line?.id));

/// First what the line says, for a yes. Then the form, for another dose. A change needs a yes of its own, so the sheet comes back to the
/// line after it and does not close.
class _MedicineSheet extends ConsumerStatefulWidget {
  const _MedicineSheet(this.visitId, this.lineId);
  final String visitId;
  final String? lineId;

  @override
  ConsumerState<_MedicineSheet> createState() => _MedicineSheetState();
}

class _MedicineSheetState extends ConsumerState<_MedicineSheet> with Busy {
  late String? _id = widget.lineId;
  late bool _changing = _id == null;

  /// The form has said once that the patient is allergic to it. Pressed again, the sheet shows the line and what can be done.
  bool _warned = false;
  String _inside = '';

  Future<void> _confirm(DraftMedicine line) async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.confirm(line))) || !mounted) return;
    context.toast(context.words.consultConfirmed(line.medicine.name));
    context.closeSheet<void>();
  }

  /// Only on a line that is there already: the doctor has seen the warning first. For a clinician and a lawyer to confirm.
  Future<void> _giveAllTheSame(DraftMedicine line, String allergy) async {
    final w = context.words;
    final reason = await context.askReason(
      w.consultWhyGive(line.medicine.name),
      offered: [w.consultTookBefore, w.consultNoOther, w.consultDoubtful],
      action: w.consultGiveAllTheSame,
      danger: true,
    );
    if (reason == null || !mounted) return;
    final why = '${firstLetterUp(allergy)}: $reason';
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.giveAllTheSame(line, why))) || !mounted) return;
    context.closeSheet<void>();
  }

  /// More in a day than the limit: the doctor says why, and the reason stays with the line.
  Future<void> _giveThisMuch(DraftMedicine line) async {
    final visit = ref.read(clinicVisitProvider(widget.visitId)).requireValue;
    final why = await context.askWhyHigh(visit.check(line, ref.weightOf(visit, once: true)));
    if (why == null || !mounted) return;
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.giveThisMuch(line, why))) || !mounted) return;
    context.closeSheet<void>();
  }

  /// What is inside goes into the name. Then it is checked like any other.
  Future<void> _sayInside(DraftMedicine line) => _save(line.medicine.named(withInside(line.medicine.name, _inside)));

  Future<void> _keepBoth(DraftMedicine line) async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.keepBoth(line))) || !mounted) return;
    context.closeSheet<void>();
  }

  Future<void> _remove(DraftMedicine line) async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.remove(line.id))) || !mounted) return;
    ref.read(takenOffProvider(widget.visitId).notifier).add(line.medicine.name);
    context.toast(context.words.consultRemoved(line.medicine.name), icon: EmdIcons.trash3);
    context.closeSheet<void>();
  }

  Future<void> _save(PrescribedMedicine medicine) async {
    late VisitDraft now;
    final id = _id,
        before = {
          for (final m
              in ref.read(clinicVisitProvider(widget.visitId)).value?.draft.medicines ?? const <DraftMedicine>[])
            m.id,
        };
    final saved = await attempt(
      () async =>
          now = await ref.changeDraft(widget.visitId, (d) => id == null ? d.add(medicine) : d.replace(id, medicine)),
    );
    if (!saved || !mounted) return;
    final line = now.medicines.where((m) => id == null ? !before.contains(m.id) : m.id == id).firstOrNull;
    final hit = now.problems.any((p) => p.code == DraftProblemCode.allergyHit && p.draftMedicineId == line?.id);
    final visit = await ref.read(clinicVisitProvider(widget.visitId).future);
    if (!mounted) return;
    final stopped = whatStops(
      visit,
      kg: ref.weightOf(visit, once: true),
    ).any((p) => p.draftMedicineId == line?.id && p.code != DraftProblemCode.lineIncomplete);
    if (line == null || !stopped) return context.closeSheet<void>();
    setState(() {
      _id = line.id;
      _changing = hit && id == null && !_warned;
      _warned = hit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.visitId)).value, line = visit?.lineOf(_id);
    if (visit == null) return const SizedBox();
    final hit = visit.draft.problems.where((p) => p.code == DraftProblemCode.allergyHit && p.draftMedicineId == _id);
    final allergic = line == null || hit.isEmpty
        ? null
        : w.consultIsAllergicTo(context.firstNameOf(visit.name, starts: true), hit.first.allergy ?? '');
    if (_changing || line == null) {
      return LineForm(
        title: line?.medicine.fullName ?? w.consultAddMedicine,
        start: line?.medicine,
        busy: busy,
        nameError: allergic,
        action: line == null ? w.consultAddMedicineNow : w.save,
        onSave: _save,
      );
    }
    final twice = visit.draft.problems
        .where((p) => p.code == DraftProblemCode.medicineTwice && p.draftMedicineId == _id)
        .firstOrNull;
    return _look(context, visit, line, allergic, hit.firstOrNull?.allergy, twice);
  }

  Widget _look(
    BuildContext context,
    ClinicVisit visit,
    DraftMedicine line,
    String? allergic,
    String? allergy,
    DraftProblem? twice,
  ) {
    final w = context.words, m = line.medicine, change = line.change, other = visit.lineOf(twice?.otherMedicineId);
    final check = visit.check(line, ref.weightOf(visit)), high = check.tooMuch && line.doseReason == null;
    final ask = allergic == null && !check.known;
    return EmdSheet(
      title: m.fullName,
      sub: switch (line.source) {
        DraftMedicineSource.dictated => line.said == null ? w.consultFromVisit : w.consultYouSaid(line.said!),
        DraftMedicineSource.typed => w.consultYouTyped,
        DraftMedicineSource.lastPrescription => w.consultFromLast,
      },
      foot: [
        if (line.toConfirm)
          EmdButton(w.consultConfirmDose, onPressed: busy ? null : () => _confirm(line))
        else if (allergic == null && other != null)
          EmdButton(w.consultKeepBoth, onPressed: busy ? null : () => _keepBoth(line))
        else if (ask && _inside.trim().isNotEmpty)
          EmdButton(w.checkIt, onPressed: busy ? null : () => _sayInside(line))
        else if (ask && visit.draft.problems.any((p) => p.code == DraftProblemCode.medicineNotChecked))
          EmdButton(w.consultLookUnchecked, onPressed: () => context.sheet<void>((_) => ChecksSheet(visit.id)))
        else if (allergic == null && !high)
          EmdButton(w.done, onPressed: context.closeSheet<void>),
        EmdButtons([
          EmdButton.secondary(w.consultChange, onPressed: busy ? null : () => setState(() => _changing = true)),
          EmdButton.secondary(w.consultRemove, red: true, onPressed: busy ? null : () => _remove(line)),
        ]),
        if (allergy != null)
          EmdButton.quiet(w.consultGiveAllTheSame, onPressed: busy ? null : () => _giveAllTheSame(line, allergy))
        else if (high && !line.toConfirm && other == null)
          EmdButton.quiet(w.checkGive, onPressed: busy ? null : () => _giveThisMuch(line)),
      ],
      children: [
        if (m.parts.isNotEmpty) ...[
          EmdDoseDay(context.dayOf(m), label: context.doseOf(m), names: context.dayPartNames),
          const Gap(),
        ],
        Words(
          [
            context.doseOf(m),
            (context.lengthOf(m) ?? w.consultNoLength).toLowerCase(),
          ].where((x) => x.isNotEmpty).join(', '),
          strong: true,
          center: true,
        ),
        if (allergic != null) ...[const Gap(), EmdNote(w.consultChangeOrRemove, title: allergic, tone: Tone.bad)],
        if (ask) ...[
          const Gap(),
          EmdStateLine(w.checkNotKnown, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
          InsideField(onChanged: (t) => setState(() => _inside = t)),
        ],
        if (check.tooMuch) ...[
          const Gap(),
          EmdNote(
            [context.tooMuch(check.dose!), if (check.perKg != null) context.perKgOf(check)].join('\n'),
            title: line.doseReason ?? w.checkHigh,
            tone: high ? Tone.bad : Tone.warn,
          ),
        ],
        if (line.allergyReason != null) ...[
          const Gap(),
          EmdNote(line.allergyReason!, title: w.consultInSpite, tone: Tone.warn),
        ],
        if (other != null) ...[
          const Gap(),
          EmdNote(
            w.consultAlsoThere('${other.medicine.fullName}, ${context.doseOf(other.medicine)}'),
            title: twice?.perDay == null
                ? w.consultTwice
                : w.consultTogether('${context.say.number(twice!.perDay!.amount, decimals: 3)} ${twice.perDay!.unit}'),
            tone: Tone.warn,
          ),
        ],
        if (change != null) ...[
          const Gap(),
          EmdNote(
            change.against == DoseChangeBase.draft ? w.consultNotAsHeard : w.consultNotAsLast,
            title: context.changeOf(change),
            tone: change.confirmed ? Tone.muted : Tone.warn,
          ),
        ],
      ],
    );
  }
}
