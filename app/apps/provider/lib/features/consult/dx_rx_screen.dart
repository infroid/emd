import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/danger_line.dart';
import '../../shared/patient_words.dart';
import '../../shared/people.dart';
import '../../shared/vitals.dart';
import 'consult_controller.dart';
import 'widgets/allergy_row.dart';
import 'widgets/checks.dart';
import 'widgets/medicine_line.dart';
import 'widgets/medicine_sheet.dart';
import 'widgets/rest_of_draft.dart';
import 'widgets/sign_sheet.dart';
import 'widgets/signed.dart';
import 'widgets/unsent_note.dart';
import 'widgets/usual_sheet.dart';
import 'widgets/who_sheet.dart';

/// Is every line right? Then the doctor signs. [heard]: it comes from a visit that was recorded.
class DxRxScreen extends ConsumerStatefulWidget {
  const DxRxScreen({super.key, required this.id, required this.heard});
  final String id;
  final bool heard;

  @override
  ConsumerState<DxRxScreen> createState() => _DxRxScreenState();
}

class _DxRxScreenState extends ConsumerState<DxRxScreen> {
  /// The answer to the signature. It counts at once, also when the visit cannot be loaded again.
  ClinicVisit? _signed;

  Future<void> _sign(ClinicVisit visit) async {
    final signed = await context.sheet<ClinicVisit>((_) => SignSheet(visit));
    if (signed != null && mounted) setState(() => _signed = signed);
  }

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(clinicVisitProvider(widget.id)), visit = _signed ?? loaded.value;
    if (visit != null && visit.signed) return SignedPage(visit);
    return CarePage(
      context.words.consultPrescription,
      value: loaded,
      retry: () => ref.invalidate(clinicVisitProvider(widget.id)),
      acts: [
        Act(context.words.consultUsual, EmdIcons.bookmark, () => context.sheet<void>((_) => UsualSheet(widget.id))),
      ],
      panes: (context, visit) => [
        Pane(_medicines(context, visit), flex: 3),
        Pane([RestOfDraft(visit)], flex: 2, foot: [_next(context, visit)]),
      ],
    );
  }

  /// The one next step: the first thing that stops the signature, or the signature.
  Widget _next(BuildContext context, ClinicVisit visit) {
    if (visit.isNameless) {
      return EmdButton(
        context.words.consultWho,
        icon: EmdIcons.personPlus,
        onPressed: () => context.sheet<void>((_) => WhoSheet(visit.id)),
      );
    }
    final kg = ref.weightOf(visit);
    // the dose of a child goes by it, so nothing is signed without. For a clinician to confirm.
    if (visit.isChild && visit.draft.medicines.isNotEmpty && kg == null) {
      return EmdButton(
        context.words.consultWeightFirst,
        icon: EmdIcons.pencil,
        onPressed: () => context.open('dxVitals', {'id': visit.id}),
      );
    }
    final w = context.words,
        problem = whatStops(visit, kg: kg).firstOrNull,
        line = visit.lineOf(problem?.draftMedicineId);
    if (line != null) {
      return EmdButton(w.consultCheck(line.medicine.name), onPressed: () => openMedicine(context, visit, line));
    }
    if (problem?.code == DraftProblemCode.allergyNotChecked) {
      return EmdButton(w.consultLookUnchecked, onPressed: () => context.sheet<void>((_) => ChecksSheet(visit.id)));
    }
    if (problem?.code == DraftProblemCode.allergiesNotAsked) {
      return EmdButton(w.consultAskAllergies, onPressed: () => askAllergies(context, visit));
    }
    return EmdButton(w.consultSign, onPressed: problem == null ? () => _sign(visit) : null);
  }

  List<Widget> _medicines(BuildContext context, ClinicVisit visit) {
    final w = context.words, a = visit.allergies, lines = visit.draft.medicines;
    final kg = ref.weightOf(visit), stops = whatStops(visit, kg: kg);
    return [
      DangerLine(personOf(visit.patientId)),
      EmdRow(
        context.patientName(visit.name),
        lead: PatientFace(visit.name),
        sub: context.allergyLine(a),
        subTone: switch (a.status) {
          AllergyStatus.known => Tone.bad,
          AllergyStatus.notAsked => Tone.warn,
          AllergyStatus.noneKnown => Tone.muted,
        },
      ),
      if (visit.isChild)
        EmdStateLine(
          kg == null ? w.consultNoWeight : w.consultDoseByWeight(context.vitalShown(Vital.weight, kg)),
          icon: EmdIcons.exclamationCircle,
          tone: Tone.warn,
        ),
      const Gap.s(),
      Words.title(visit.isNameless ? w.consultNamelessHead : _headline(w, stops), center: true),
      Words(_from(w, visit), tone: Tone.muted, center: true),
      UnsentNote(visit.id),
      EmdSection(w.consultMedicines, action: w.consultAdd, onAction: () => openMedicine(context, visit, null)),
      if (lines.isNotEmpty) ...[
        EmdSlab(children: [for (final line in lines) MedicineLine(visit, line)]),
        const Gap(),
      ],
      Checks(visit),
    ];
  }

  String _headline(AppWords w, List<DraftProblem> stops) {
    final first = stops.firstOrNull?.code, many = stops.where((p) => p.code == first).length;
    return switch (first) {
      null => w.consultReady,
      DraftProblemCode.nothingWritten => w.consultNothingWritten,
      DraftProblemCode.lineIncomplete => w.consultIncompleteMany(many),
      DraftProblemCode.changeNotConfirmed => w.consultChangedMany(many),
      DraftProblemCode.allergyHit => w.consultCannotStay(many),
      DraftProblemCode.medicineTwice => w.consultTwice,
      DraftProblemCode.doseTooHigh => w.consultTooMuchMany(many),
      DraftProblemCode.allergyNotChecked => w.consultUncheckedMany(many),
      DraftProblemCode.medicineNotChecked => w.consultNotKnownMany(many),
      DraftProblemCode.allergiesNotAsked => w.consultAllergiesFirst,
    };
  }

  /// Where the lines come from. The AI only writes down what was said.
  String _from(AppWords w, ClinicVisit visit) {
    if (visit.hasDictated) return w.consultAiDraft;
    return widget.heard && visit.transcript.isEmpty ? w.consultNothingUnderstood : w.consultAiAddsNothing;
  }
}
