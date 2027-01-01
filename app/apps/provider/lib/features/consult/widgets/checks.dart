import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../consult_controller.dart';

/// What was not checked, in one line: allergies and names that are on no list, doses without a limit, clashes between medicines.
String notChecked(AppWords w, ClinicVisit visit, double? kg) {
  final names = [...visit.draft.uncheckedAllergies.map(firstLetterUp), ...visit.notKnown];
  final doses = visit.doseNotChecked(kg);
  return [
    ...names,
    if (doses.isNotEmpty) w.consultDoseOf(doses.join(', ')),
    if (visit.draft.medicines.length > 1) w.consultClashes,
    if (names.isEmpty && doses.isEmpty && visit.draft.medicines.length < 2) w.consultNone,
  ].join(', ');
}

/// What was checked and what was not, in short. "Nothing found" is only said for an allergy whose family is on the list of the server, and only
/// when every name is known. The list itself, its families and its brands: for a clinician to confirm.
class Checks extends ConsumerWidget {
  const Checks(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, a = visit.allergies, d = visit.draft;
    final hits = d.problems.where((p) => p.code == DraftProblemCode.allergyHit);
    if (hits.isNotEmpty) {
      return Column(
        spacing: EmdSpace.gap,
        children: [
          for (final hit in hits)
            EmdNote(
              w.consultChangeOrRemove,
              title: w.consultHit(visit.lineOf(hit.draftMedicineId)?.medicine.name ?? '', hit.allergy ?? ''),
              tone: Tone.bad,
              alert: true,
            ),
        ],
      );
    }
    if (d.medicines.isEmpty) return const SizedBox();
    final given = d.medicines.where((m) => m.allergyReason != null).map((m) => m.medicine.name);
    final fine = given.isNotEmpty || visit.notKnown.isNotEmpty
        ? const <String>[]
        : a.names.where((n) => !d.uncheckedAllergies.contains(n));
    final not = notChecked(w, visit, ref.weightOf(visit));
    return EmdSlab(
      onPressed: () => context.sheet<void>((_) => ChecksSheet(visit.id)),
      label: w.consultWhatChecked,
      children: [
        for (final line in given)
          EmdRow(line, icon: EmdIcons.exclamationTriangle, sub: w.consultInSpite, subTone: Tone.warn),
        if (fine.isNotEmpty) EmdRow(w.consultNoClash(fine.join(', ')), icon: EmdIcons.shieldCheck),
        if (not != w.consultNone) EmdRow(w.consultNotChecked, icon: EmdIcons.exclamationTriangle, sub: not),
      ],
    );
  }
}

/// Line by line what the app compared. Where an allergy is on no list, the doctor says that they looked themselves.
class ChecksSheet extends ConsumerStatefulWidget {
  const ChecksSheet(this.visitId, {super.key});
  final String visitId;

  @override
  ConsumerState<ChecksSheet> createState() => _ChecksSheetState();
}

class _ChecksSheetState extends ConsumerState<ChecksSheet> with Busy {
  static const _unseen = {DraftProblemCode.allergyNotChecked, DraftProblemCode.medicineNotChecked};
  bool _looked = false;

  Future<void> _go() async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.uncheckedSeen = true)) || !mounted) return;
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.visitId)).value;
    if (visit == null) return const SizedBox();
    final d = visit.draft, many = d.medicines.length, kg = ref.weightOf(visit);
    final open = d.problems.any((p) => _unseen.contains(p.code)), unknown = visit.notKnown;
    final doses = visit.doseNotChecked(kg);
    EmdStatus state(bool ok, String good) => ok ? EmdStatus(good) : EmdStatus(w.consultNotChecked, tone: Tone.warn);
    return EmdSheet(
      title: w.consultWhatChecked,
      sub: '${context.patientName(visit.name)}, ${w.consultMedicinesMany(many)}',
      foot: [
        EmdButton(
          open ? w.continueOn : w.done,
          onPressed: busy || (open && !_looked) ? null : (open ? _go : context.closeSheet<void>),
        ),
      ],
      children: [
        EmdSlab(
          children: [
            for (final name in visit.allergies.names)
              EmdRow(
                firstLetterUp(name),
                obj: Obj.allergy,
                sub: d.uncheckedAllergies.contains(name) ? w.consultNotOnList : w.consultFamilyAndBrands,
                end: state(!d.uncheckedAllergies.contains(name) && unknown.isEmpty, w.consultNoClashShort),
              ),
            for (final name in unknown)
              EmdRow(name, icon: EmdIcons.capsule, sub: w.consultNotKnown, end: state(false, '')),
            EmdRow(
              w.consultSameTwice,
              icon: EmdIcons.capsule,
              end: state(true, d.medicines.any((m) => m.bothOnPurpose ?? false) ? w.consultOnPurpose : w.consultNo),
            ),
            EmdRow(
              w.checkDayDose,
              icon: EmdIcons.capsule,
              sub: doses.isEmpty ? null : doses.join(', '),
              end: state(doses.isEmpty && unknown.isEmpty, w.consultWithin),
            ),
            EmdRow(w.consultClashes, icon: EmdIcons.exclamationTriangle, end: state(false, '')),
          ],
        ),
        if (open) ...[
          const Gap(),
          EmdSlab(
            children: [EmdCheck(w.consultLooked, on: _looked, onChanged: (on) => setState(() => _looked = on))],
          ),
        ],
      ],
    );
  }
}
