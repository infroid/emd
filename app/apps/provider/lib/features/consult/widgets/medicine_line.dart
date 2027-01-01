import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/prescription_words.dart';
import '../../../shared/rx_check.dart';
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

  /// What the doctor has to know of a line besides its dose: that it is new, that its dose changed, that something is missing or was not
  /// checked.
  List<Widget> marksOf(DraftMedicine line, RxCheck check, {required bool complete, bool twice = false}) => [
    if (line.isNew) Words.small(words.consultNew, tone: Tone.warn),
    if (line.change case final change?) Words.small(changeOf(change), tone: change.confirmed ? Tone.muted : Tone.warn),
    if (line.allergyReason != null) Words.small(words.consultInSpite, tone: Tone.warn),
    if (twice) Words.small(words.consultTwice, tone: Tone.warn),
    ...checkMarks(check, reason: line.doseReason),
    if (!complete) Words.small(words.consultIncomplete, tone: Tone.warn),
  ];
}

/// One medicine of the draft: when, how long, how much, and what is not as it was. A tap opens it to check or change.
class MedicineLine extends ConsumerWidget {
  const MedicineLine(this.visit, this.line, {super.key});
  final ClinicVisit visit;
  final DraftMedicine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = line.medicine, kg = ref.weightOf(visit);
    final open = whatStops(visit, kg: kg).where((p) => p.draftMedicineId == line.id).map((p) => p.code);
    return EmdRow(
      m.fullName,
      obj: m.obj,
      danger: open.contains(DraftProblemCode.allergyHit) || open.contains(DraftProblemCode.doseTooHigh),
      under: [
        DoseLine(
          m,
          after: [context.restOf(m), ?context.lengthOf(m)?.toLowerCase()].where((s) => s.isNotEmpty).join(', '),
        ),
        ...context.marksOf(
          line,
          visit.check(line, kg),
          complete: !open.contains(DraftProblemCode.lineIncomplete),
          twice: open.contains(DraftProblemCode.medicineTwice),
        ),
      ],
      onPressed: () => openMedicine(context, visit, line),
    );
  }
}
