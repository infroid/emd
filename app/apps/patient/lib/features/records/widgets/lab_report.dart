import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';
import 'lab_value.dart';

/// The values of a lab report: the one that needs a look most on the large dial, the others small. What they mean is for a doctor to say.
class LabReportView extends StatelessWidget {
  const LabReportView(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        report = record.labReport!,
        lab = LabSummary(report.values),
        top = lab.toLookAt.firstOrNull;
    final rest = [...lab.toLookAt.skip(1), ...report.values.where((v) => !lab.toLookAt.contains(v))];
    final more = lab.toLookAt.where((v) => v.entry == LabValueEntry.notChecked).length;
    final shown = top == null ? report.values : rest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title(_title(context, lab), center: true),
        if (more > 0 && more < lab.toLookAt.length) Words(w.recordsMoreToCompare(more), tone: Tone.muted, center: true),
        const Gap(),
        if (top != null) ...[_Top(top), const Gap.slab()],
        if (shown.isNotEmpty) EmdRings([for (final v in shown) context.labRing(v)], columns: shown.length > 3 ? 2 : 3),
        if (record.source == RecordSource.addedByYou) ...[const Gap(), Words.small(w.recordsOwn, center: true)],
        ..._paper(context, report),
        _details(context, report),
      ],
    );
  }

  /// A value that nobody compared with the paper yet is no question for a doctor.
  String _title(BuildContext context, LabSummary lab) {
    final w = context.words, asks = lab.toLookAt.where((v) => v.entry != LabValueEntry.notChecked).length;
    if (lab.toLookAt.isEmpty) return w.recordsInRange;
    if (asks == 0) return w.recordsCompare;
    if (lab.state == LabState.waiting) return context.remarkOnLab(lab)!.words;
    return lab.all == 1 ? w.recordsAskDoctor : w.recordsResults(asks, '${lab.all}');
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

/// The value to look at first, with the lab's word for it and the lab's range.
class _Top extends StatelessWidget {
  const _Top(this.value);
  final LabValue value;

  @override
  Widget build(BuildContext context) {
    final v = value, range = context.labRange(v), gauge = labGauge(v), remark = context.labRemark(v);
    final disc = [
      DiscSmall(v.name),
      DiscNumber(v.value ?? context.words.recordsBlank),
      if (v.unit case final unit? when v.value != null) DiscSmall(unit),
    ];
    final tone = context.labTone(v), label = context.sayLab(v);
    return Column(
      children: [
        gauge == null
            ? EmdDial.share(0, size: 220, tone: tone, label: label, children: disc)
            : EmdDial.gauge(
                gauge.value,
                min: gauge.min,
                max: gauge.max,
                lo: gauge.lo,
                hi: gauge.hi,
                size: 220,
                tone: tone,
                label: label,
                children: disc,
              ),
        const Gap.s(),
        if (remark != null) Words(remark, tone: flagTone(v.flag) == Tone.bad ? Tone.bad : Tone.warn, strong: true),
        if (range != null) Words(context.words.recordsLabRange(range), tone: Tone.muted),
      ],
    );
  }
}
