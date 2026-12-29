import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import 'part_sheets.dart';
import 'tests_sheet.dart';

extension DraftWords on BuildContext {
  /// The app always says next to the name when a diagnosis is only suspected.
  String diagnosisOf(VisitDiagnosis d) => d.suspected ? words.consultSuspected(d.name) : d.name;
  String testsWhen(int? months) => months == null ? words.consultTestsNow : words.consultTestsInMonths(months);
}

/// Everything on the prescription that is not a medicine.
class RestOfDraft extends StatelessWidget {
  const RestOfDraft(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = visit.draft, days = d.nextVisitInDays;
    return EmdSlab(
      label: w.consultAlsoOnIt,
      children: [
        _row(
          context,
          Obj.stethoscope,
          d.diagnoses.map(context.diagnosisOf).join(', '),
          kind: w.consultDiagnosis,
          none: w.consultAddDiagnosis,
          sheet: DiagnosisSheet(visit),
        ),
        _row(
          context,
          Obj.lab,
          d.tests.join(', '),
          kind: context.testsWhen(d.testsInMonths),
          none: w.consultAddTest,
          sheet: TestsSheet(visit),
        ),
        _row(
          context,
          Obj.chat,
          d.advice ?? '',
          kind: w.consultAdvice,
          none: w.consultAddAdvice,
          sheet: AdviceSheet(visit),
        ),
        _row(
          context,
          Obj.calendar,
          days == null ? '' : w.consultNextIn(days),
          kind: d.remindPatient ? w.consultReminderOn : w.consultReminderOff,
          none: w.consultAddNext,
          sheet: NextVisitSheet(visit),
        ),
        EmdRow(
          w.consultPlan,
          obj: Obj.heartmonitor,
          sub: w.consultPlanWhat,
          onPressed: () => context.open('dxPlan', {'id': visit.id}),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    Obj obj,
    String value, {
    required String kind,
    required String none,
    required Widget sheet,
  }) => EmdRow(
    value.isEmpty ? none : value,
    obj: obj,
    sub: value.isEmpty ? null : kind,
    onPressed: () => context.sheet<void>((_) => sheet),
  );
}
