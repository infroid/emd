import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/record_words.dart';
import 'widgets/lab_report.dart';
import 'widgets/paper.dart';
import 'widgets/record_actions.dart';

/// One record: a paper with where it is from, or a lab report with its values.
class RecordDetailScreen extends ConsumerWidget {
  const RecordDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = recordProvider(id), record = ref.watch(provider), r = record.value;
    final lab = r?.labReport?.values.isNotEmpty ?? false;
    return EmdPage(
      head: EmdHead(
        r == null ? '' : (lab ? r.title : context.categoryName(r.category)),
        sub: lab ? [?r!.issuer, if (r.date != null) context.say.onDay(r.date!)].join(', ') : null,
        leading: const BackKey(),
        trailing: [if (lab) RecordMenu(r!)],
      ),
      foot: r == null
          ? null
          : EmdFoot(
              children: [
                EmdButtons([
                  EmdButton(w.recordsShareDoctor, onPressed: () => context.shareRecord(r)),
                  if (!lab)
                    EmdKey(EmdIcons.download, label: w.recordsPdf, onPressed: () => context.downloadPdf(ref, r)),
                ]),
              ],
            ),
      children: [
        AsyncView(
          record,
          rows: 4,
          onRetry: () => ref.invalidate(provider),
          builder: (_, r) => lab ? LabReportView(r) : PaperView(r),
        ),
      ],
    );
  }
}
