import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/body_health.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/record_row.dart';
import 'body_words.dart';

/// The values and the records behind a part of the body, and what to ask a doctor. Its score only once a clinician has approved how it is
/// worked out.
class PartValues extends ConsumerWidget {
  const PartValues(this.part, {super.key});
  final BodyPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = part, readings = ref.watch(partReadingsProvider(p.id));
    if (readings.isEmpty && p.values.isEmpty && p.records.isEmpty) return const NoValues();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (context.partScore(p) case final score?) Words(score, strong: true, center: true),
        if (p.score != null && p.watched) Words(w.recordsWatch, tone: Tone.warn, strong: true, center: true),
        if (p.toAsk.isNotEmpty)
          Words(context.askAbout(p), tone: Tone.warn, strong: p.score == null, center: true)
        else if (p.score != null && !p.watched)
          Words(w.recordsNothingFound, tone: Tone.muted, center: true),
        const Gap(),
        if (readings.isNotEmpty) ...[
          EmdRings([
            for (final m in readings)
              context.measureRing(m, onPressed: () => context.open('measure', {'id': m.measure.id})),
          ]),
          const Gap(),
        ],
        // the paper gives no range for these, so they are plain facts and no rings
        for (var i = 0; i < p.values.length; i += 3) ...[
          EmdFacts([
            for (final v in p.values.skip(i).take(3)) (v.value, [v.name, ?v.unit].join(', ')),
          ]),
          const Gap(),
        ],
        if (p.records.isNotEmpty) ...[
          EmdSection(
            w.recordsBehind,
            action: w.recordsAllTests,
            onAction: () => context.open('catDetail', {'id': RecordCategoryId.labReports.value}),
          ),
          EmdSlab(children: [for (final r in p.records) RecordRow.ref(r, from: false)]),
        ],
        const Gap(),
        Words.small(p.score == null ? w.recordsValuesNote : w.recordsScoreNote, center: true),
      ],
    );
  }
}

/// Nobody has recorded anything for this part. It says so and does not look as if all were well.
class NoValues extends StatelessWidget {
  const NoValues({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Words.head(context.words.recordsNoParts, center: true),
      const Gap(),
      EmdButton.secondary(context.words.recordsAdd, onPressed: () => context.open('upload')),
    ],
  );
}
