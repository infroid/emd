import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../measure_controller.dart';
import 'source_words.dart';

/// Where the values come from and the last four with their times. What came with a report opens it.
class LastReadings extends StatelessWidget {
  const LastReadings(this.now, {super.key});
  final MeasureNow now;

  static const _count = 4;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = now.measure, part = bodyPartOf(m), last = now.last;
    if (last == null) return const SizedBox();
    final record = last.recordId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.trackReadings,
          action: part == null ? null : w.trackBodyMap,
          onAction: part == null ? null : () => context.open('organ', {'id': part.value}),
        ),
        EmdSlab(
          children: [
            EmdRow(
              context.sourceOf(last.source),
              obj: sourceObj(last.source),
              onPressed: () => record == null
                  ? context.open('sources')
                  : context.open(m.fromLab ? 'labDetail' : 'recordDetail', {'id': record}),
            ),
            EmdFactLines([
              for (final r in now.recent(_count).reversed)
                m.shape == Shape.event
                    ? FactLine(context.nameOf(m), context.say.day(r.at))
                    : FactLine(_when(context, r), context.valueOf(m, r)),
            ]),
          ],
        ),
      ],
    );
  }

  /// The time, and who counted it where that is not the one the row names.
  String _when(BuildContext context, Reading r) {
    final m = now.measure, day = context.say.day(r.at);
    final when = m.fromLab || m.shape == Shape.dayTotal ? day : context.say.dayTime(r.at);
    return r.source == now.last!.source ? when : '$when, ${context.sourceOf(r.source)}';
  }
}
