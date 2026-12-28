import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../../../shared/prescription_words.dart';
import '../consult_controller.dart';
import 'line_form.dart';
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

  Future<void> _confirm(DraftMedicine line) async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.confirm(line))) || !mounted) return;
    context.toast(context.words.consultConfirmed(line.medicine.name));
    context.closeSheet<void>();
  }

  Future<void> _remove(DraftMedicine line) async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.remove(line.id))) || !mounted) return;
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
    if (line == null || (!hit && !line.toConfirm)) return context.closeSheet<void>();
    setState(() {
      _id = line.id;
      _changing = hit;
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
    return _look(context, line, allergic);
  }

  Widget _look(BuildContext context, DraftMedicine line, String? allergic) {
    final w = context.words, m = line.medicine, change = line.change;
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
        else if (allergic == null)
          EmdButton(w.done, onPressed: context.closeSheet<void>),
        EmdButtons([
          EmdButton.secondary(w.consultChange, onPressed: busy ? null : () => setState(() => _changing = true)),
          EmdButton.secondary(w.consultRemove, red: true, onPressed: busy ? null : () => _remove(line)),
        ]),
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
