import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';

/// Where a paper is kept. Null: closed without a choice.
Future<RecordCategoryId?> askCategory(BuildContext context, {RecordCategoryId? chosen, RecordCategoryId? suggested}) {
  EmdRow row(BuildContext sheet, RecordCategoryId id) => EmdRow(
    context.categoryName(id),
    obj: categoryObj(id),
    sub: id == suggested ? context.words.recordsSuggested : null,
    picked: id == chosen,
    onPressed: () => sheet.closeSheet(id),
  );
  final first = {?suggested, ?chosen, ..._usual}, rest = _rare.where((id) => !first.contains(id));
  return context.sheet<RecordCategoryId>(
    (sheet) => EmdSheet(
      title: context.words.recordsSaveUnder,
      sub: context.words.recordsSaveUnderSub,
      children: [
        for (final id in first) row(sheet, id),
        EmdMore(context.words.recordsMore, children: [for (final id in rest) row(sheet, id)]),
      ],
    ),
  );
}

const _usual = [
  RecordCategoryId.labReports,
  RecordCategoryId.prescriptions,
  RecordCategoryId.imaging,
  RecordCategoryId.visitNotes,
  RecordCategoryId.vaccinations,
];

/// The rest of what the server takes a paper for. The others have pages of their own.
const _rare = [
  RecordCategoryId.dischargeSummaries,
  RecordCategoryId.biopsies,
  RecordCategoryId.admissions,
  RecordCategoryId.surgeries,
  RecordCategoryId.dentalAndVision,
  RecordCategoryId.mentalHealth,
  RecordCategoryId.therapy,
  RecordCategoryId.directives,
  RecordCategoryId.consentForms,
];
