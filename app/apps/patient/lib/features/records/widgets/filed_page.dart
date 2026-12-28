import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';
import '../upload_controller.dart';

/// It is saved: where it is now, and what of it is still a draft.
class FiledPage extends StatelessWidget {
  const FiledPage(this.step, {super.key});
  final FiledStep step;

  @override
  Widget build(BuildContext context) {
    final w = context.words, r = step.record, drafts = r == null ? 0 : _drafts(r);
    return EmdPage(
      head: const SizedBox(),
      foot: EmdFoot(
        children: [
          if (r != null)
            EmdButton(
              w.recordsSeeRecord,
              onPressed: () => context.swap(r.labReport == null ? 'recordDetail' : 'labDetail', {'id': r.id}),
            )
          else
            EmdButton(w.recordsSeeRecords, onPressed: () => context.swap('abhaRecords')),
          EmdButton.quiet(w.recordsDone, onPressed: () => context.back<void>()),
        ],
      ),
      children: [
        EmdMoment(
          r == null ? w.recordsUpToDate : (_paperOnly(r) ? w.recordsPaperSaved : w.recordsSaved),
          obj: Obj.tick,
          words: _where(context),
          children: [if (drafts > 0) EmdStatus(w.recordsDrafts(drafts), tone: Tone.warn)],
        ),
      ],
    );
  }

  static bool _paperOnly(HealthRecord r) => r.state == RecordState.originalOnly;

  String _where(BuildContext context) {
    final w = context.words, r = step.record;
    if (r == null) return w.recordsCameIn(step.fresh, step.place!.name);
    final category = context.categoryName(r.category);
    return _paperOnly(r) ? w.recordsPaperSavedWhere(category) : w.recordsSavedWhere(r.title, category);
  }

  static int _drafts(HealthRecord r) => [
    ...?r.labReport?.values.map((v) => v.entry),
    r.labReport?.noteEntry,
  ].where((e) => e == LabValueEntry.notChecked).length;
}
