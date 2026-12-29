import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../consult_controller.dart';

/// What was checked and what was not, in short. "No clash" is only said for an allergy whose family is on the list of the server.
/// The list itself, its families and its brands: for a clinician to confirm.
class Checks extends StatelessWidget {
  const Checks(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context) {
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
    if (d.medicines.isEmpty || a.status != AllergyStatus.known) {
      return EmdNote(w.consultClashesNotChecked, tone: Tone.warn);
    }
    final given = d.medicines.where((m) => m.allergyReason != null).map((m) => m.medicine.name);
    final fine = given.isNotEmpty ? const <String>[] : a.names.where((n) => !d.uncheckedAllergies.contains(n));
    return EmdSlab(
      onPressed: () => context.sheet<void>((_) => ChecksSheet(visit.id)),
      label: w.consultWhatChecked,
      children: [
        for (final line in given)
          EmdRow(line, icon: EmdIcons.exclamationTriangle, sub: w.consultInSpite, subTone: Tone.warn),
        if (fine.isNotEmpty) EmdRow(w.consultNoClash(fine.join(', ')), icon: EmdIcons.shieldCheck),
        if (d.uncheckedAllergies.isNotEmpty)
          EmdRow(w.consultNotCheckedFor(d.uncheckedAllergies.join(', ')), icon: EmdIcons.exclamationTriangle)
        else
          EmdRow(w.consultClashesShort, icon: EmdIcons.exclamationTriangle),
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
  bool _looked = false;

  Future<void> _go() async {
    if (!await attempt(() => ref.changeDraft(widget.visitId, (d) => d.uncheckedSeen = true)) || !mounted) return;
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = ref.watch(clinicVisitProvider(widget.visitId)).value;
    if (visit == null) return const SizedBox();
    final d = visit.draft, many = d.medicines.length, open = d.uncheckedAllergies.isNotEmpty && !d.uncheckedSeen;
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
                end: state(!d.uncheckedAllergies.contains(name), w.consultNoClashShort),
              ),
            EmdRow(
              w.consultSameTwice,
              icon: EmdIcons.capsule,
              end: state(true, d.medicines.any((m) => m.bothOnPurpose ?? false) ? w.consultOnPurpose : w.consultNo),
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
