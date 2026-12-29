import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// What can be done with one record.
extension RecordActions on BuildContext {
  void shareRecord(HealthRecord r) => open('share', {'ids': r.id, 'what': r.title});

  /// A PDF made from the record. The phone opens it, and saves it if the person wants that.
  Future<void> downloadPdf(WidgetRef ref, HealthRecord r) => _openFile(ref, r, RecordFileFormat.pdf);
  Future<void> openOriginal(WidgetRef ref, HealthRecord r) => _openFile(ref, r, RecordFileFormat.original);

  Future<void> _openFile(WidgetRef ref, HealthRecord r, RecordFileFormat format) async {
    final phone = ref.read(phoneToolsProvider);
    try {
      final file = await ref.read(recordsRepository).file(r.id, format);
      await phone.openPage(Uri.parse(file.url));
    } on Failure catch (e) {
      if (!mounted) return;
      toastFailure(e, refused: (code) => code == 'no_original' ? words.recordsNoOriginal : null);
    }
  }
}

/// What is rarely done with a lab report.
class RecordMenu extends ConsumerWidget {
  const RecordMenu(this.record, {super.key});
  final HealthRecord record;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      EmdKey(EmdIcons.threeDots, label: context.words.recordsMenu, onPressed: () => _open(context, ref));

  void _open(BuildContext context, WidgetRef ref) {
    final w = context.words, report = record.labReport, speciality = report?.speciality;
    final facts = [
      if (report?.reviewedBy case final by?) FactLine(w.recordsReviewedBy, by),
      if (report?.reference case final number?) FactLine(w.recordsReference, number),
    ];
    showEmdMenu(
      context,
      close: FrameWords.of(context).close,
      items: [
        MenuItem(w.recordsPdf, icon: EmdIcons.download, onPressed: () => context.downloadPdf(ref, record)),
        MenuItem(w.recordsOriginal, icon: EmdIcons.fileEarmarkText, onPressed: () => context.openOriginal(ref, record)),
        MenuItem(
          w.recordsSpecialist,
          icon: EmdIcons.stethoscope,
          onPressed: () => context.open('specialtyDocs', {'id': speciality ?? 'general_medicine'}),
        ),
        if (facts.isNotEmpty)
          MenuItem(w.recordsDetails, icon: EmdIcons.infoCircle, onPressed: () => _details(context, facts)),
      ],
    );
  }

  /// What the lab asks for when somebody calls about the report.
  void _details(BuildContext context, List<FactLine> facts) => context.sheet<void>(
    (sheet) => EmdSheet(
      title: context.words.recordsDetails,
      foot: [EmdButton.secondary(FrameWords.of(context).close, onPressed: sheet.closeSheet<void>)],
      children: [EmdFactLines(facts)],
    ),
  );
}
