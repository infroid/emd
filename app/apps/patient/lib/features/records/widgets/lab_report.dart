import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';
import 'lab_line.dart';

/// The values of a lab report, those that need a look first. What they mean is for a doctor to say.
class LabReportView extends StatelessWidget {
  const LabReportView(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context) {
    final w = context.words, report = record.labReport!, lab = LabSummary(report.values);
    final rest = report.values.where((v) => !lab.toLookAt.contains(v)), own = record.source == RecordSource.addedByYou;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title(_title(context, lab)),
        const Gap.s(),
        if (lab.toLookAt.isNotEmpty) Words(w.recordsAskDoctor, tone: Tone.muted),
        if (own) Words(w.recordsOwn, tone: Tone.muted),
        const Gap.slab(),
        EmdSlab(children: [for (final v in lab.toLookAt.followedBy(rest)) LabLine(v)]),
        ..._paper(context, report),
        _details(context, report),
      ],
    );
  }

  String _title(BuildContext context, LabSummary lab) {
    final w = context.words, n = lab.toLookAt.length;
    if (n == 0) return w.recordsInRange;
    if (lab.state == LabState.waiting) return context.remarkOnLab(lab)!.words;
    return n == 1 && lab.all == 1 ? w.recordsThisOne : w.recordsNeedOf(n, '${lab.all}');
  }

  List<Widget> _paper(BuildContext context, LabReport report) {
    final w = context.words,
        lines = [
          if (report.patientName case final name?) FactLine(w.recordsPatient, name),
          if (report.note case final note?) FactLine(w.recordsNote, note),
        ];
    final entry = entryWords(context, report.noteEntry);
    if (lines.isEmpty && entry == null) return const [];
    return [
      EmdSection(w.recordsAlsoOnPaper),
      EmdSlab.pad(
        children: [
          EmdFactLines([...lines, if (report.note == null && entry != null) FactLine(w.recordsNote, entry)]),
          if (report.note != null && entry != null) Words.small(entry),
        ],
      ),
    ];
  }

  Widget _details(BuildContext context, LabReport report) {
    final w = context.words,
        lines = [
          if (report.reviewedBy case final by?) FactLine(w.recordsReviewedBy, by),
          if (report.reference case final number?) FactLine(w.recordsReference, number),
        ];
    if (lines.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.gap),
      child: EmdMore(w.recordsDetails, children: [EmdFactLines(lines)]),
    );
  }
}
