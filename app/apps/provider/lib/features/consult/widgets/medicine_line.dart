import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/prescription_words.dart';
import '../consult_controller.dart';
import 'medicine_sheet.dart';

extension LineWords on BuildContext {
  /// "Was 500, now 1,000 mg daily". When the server is not sure of the totals: what it was.
  String changeOf(DoseChange change) {
    final was = change.wasPerDay, now = change.nowPerDay;
    if (was == null || now == null) return words.consultWas('${change.was.fullName}, ${doseOf(change.was)}');
    final same = was.unit == now.unit, from = say.number(was.amount, decimals: 3);
    return words.consultPerDay(same ? from : '$from ${was.unit}', '${say.number(now.amount, decimals: 3)} ${now.unit}');
  }

  /// What the doctor has to know of a line besides its dose: that it is new, that its dose changed, that something is missing.
  List<Widget> marksOf(DraftMedicine line, {required bool complete, bool twice = false}) => [
    if (line.isNew) Words.small(words.consultNew, tone: Tone.warn),
    if (line.change case final change?) Words.small(changeOf(change), tone: change.confirmed ? Tone.muted : Tone.warn),
    if (line.allergyReason != null) Words.small(words.consultInSpite, tone: Tone.warn),
    if (twice) Words.small(words.consultTwice, tone: Tone.warn),
    if (!complete) Words.small(words.consultIncomplete, tone: Tone.warn),
  ];
}

/// One medicine of the draft: when, how long, how much, and what is not as it was. A tap opens it to check or change.
class MedicineLine extends StatelessWidget {
  const MedicineLine(this.visit, this.line, {super.key});
  final ClinicVisit visit;
  final DraftMedicine line;

  @override
  Widget build(BuildContext context) {
    final m = line.medicine;
    final open = whatStops(visit).where((p) => p.draftMedicineId == line.id).map((p) => p.code);
    return EmdRow(
      m.fullName,
      obj: m.obj,
      danger: open.contains(DraftProblemCode.allergyHit),
      under: [
        DoseLine(
          m,
          after: [context.restOf(m), ?context.lengthOf(m)?.toLowerCase()].where((s) => s.isNotEmpty).join(', '),
        ),
        ...context.marksOf(
          line,
          complete: !open.contains(DraftProblemCode.lineIncomplete),
          twice: open.contains(DraftProblemCode.medicineTwice),
        ),
      ],
      onPressed: () => openMedicine(context, visit, line),
    );
  }
}
