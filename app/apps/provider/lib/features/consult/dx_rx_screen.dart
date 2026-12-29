import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/patient_words.dart';
import 'consult_controller.dart';
import 'widgets/allergy_sheet.dart';
import 'widgets/medicine_line.dart';
import 'widgets/medicine_sheet.dart';
import 'widgets/rest_of_draft.dart';
import 'widgets/sign_sheet.dart';
import 'widgets/signed.dart';
import 'widgets/unsent_note.dart';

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
    return EmdPage(
      head: EmdHead(context.words.consultPrescription, leading: const BackKey()),
      foot: visit == null ? null : EmdFoot(children: [_next(context, visit)]),
      children: [AsyncView(loaded, onRetry: () => ref.invalidate(clinicVisitProvider(widget.id)), builder: _draft)],
    );
  }

  /// The one next step: the first thing that stops the signature, or the signature.
  Widget _next(BuildContext context, ClinicVisit visit) {
    final w = context.words, problem = whatStops(visit).firstOrNull, line = visit.lineOf(problem?.draftMedicineId);
    if (line != null) {
      return EmdButton(w.consultCheck(line.medicine.name), onPressed: () => openMedicine(context, visit, line));
    }
    if (problem?.code == DraftProblemCode.allergiesNotAsked) {
      return EmdButton(w.consultAskAllergies, onPressed: () => context.sheet<void>((_) => AllergySheet(visit)));
    }
    return EmdButton(w.consultSign, onPressed: problem == null ? () => _sign(visit) : null);
  }

  Widget _draft(BuildContext context, ClinicVisit visit) {
    final w = context.words, a = visit.allergies, lines = visit.draft.medicines, stops = whatStops(visit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const Gap.s(),
        Words.title(_headline(w, stops), center: true),
        Words(_from(w, visit), tone: Tone.muted, center: true),
        UnsentNote(visit.id),
        EmdSection(w.consultMedicines, action: w.consultAdd, onAction: () => openMedicine(context, visit, null)),
        if (lines.isNotEmpty) ...[
          EmdSlab(children: [for (final line in lines) MedicineLine(visit, line)]),
          const Gap(),
        ],
        _NotChecked(visit, stops),
        const Gap.group(),
        RestOfDraft(visit),
      ],
    );
  }

  String _headline(AppWords w, List<DraftProblem> stops) {
    final first = stops.firstOrNull?.code, many = stops.where((p) => p.code == first).length;
    return switch (first) {
      null => w.consultReady,
      DraftProblemCode.nothingWritten => w.consultNothingWritten,
      DraftProblemCode.lineIncomplete => w.consultIncompleteMany(many),
      DraftProblemCode.changeNotConfirmed => w.consultChangedMany(many),
      DraftProblemCode.allergyHit => w.consultCannotStay(many),
      DraftProblemCode.allergiesNotAsked => w.consultAllergiesFirst,
    };
  }

  /// Where the lines come from. The AI only writes down what was said.
  String _from(AppWords w, ClinicVisit visit) {
    if (visit.hasDictated) return w.consultAiDraft;
    return widget.heard && visit.transcript.isEmpty ? w.consultNothingUnderstood : w.consultAiAddsNothing;
  }
}

/// What the app compared, and what it did not. Only names can be compared.
class _NotChecked extends StatelessWidget {
  const _NotChecked(this.visit, this.stops);
  final ClinicVisit visit;
  final List<DraftProblem> stops;

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = visit.allergies;
    final hits = stops.where((p) => p.code == DraftProblemCode.allergyHit).toList();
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
    if (a.status != AllergyStatus.known || visit.draft.medicines.isEmpty) {
      return EmdNote(w.consultClashesNotChecked, tone: Tone.warn);
    }
    return EmdSigns([
      SignItem(w.consultNoneByName(a.names.join(', ')), icon: EmdIcons.search),
      SignItem(w.consultBrandsNotChecked, icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
    ]);
  }
}
