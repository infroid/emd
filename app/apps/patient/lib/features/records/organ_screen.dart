import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import '../../shared/record_row.dart';
import 'body_controller.dart';
import 'widgets/body_words.dart';
import 'widgets/part_menu.dart';

/// One part of the body: its score, the values and the records behind it, and the doctor to ask.
class OrganScreen extends ConsumerWidget {
  const OrganScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, part = BodyPartId.fromJson(id), loaded = ref.watch(bodyPartProvider(part));
    final p = loaded.value;
    return EmdPage(
      head: EmdHead(w.bodyPart(part.name), leading: const BackKey(), trailing: [if (p != null) PartMenu(p)]),
      foot: p == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(w.recordsSpecialist, onPressed: () => context.open('specialtyDocs', {'id': p.speciality})),
              ],
            ),
      children: [AsyncView(loaded, onRetry: () => ref.invalidate(bodyPartProvider(part)), builder: (_, p) => _Part(p))],
    );
  }
}

class _Part extends ConsumerWidget {
  const _Part(this.part);
  final BodyPart part;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, p = part, readings = ref.watch(partReadingsProvider(p.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdDial.share(
          p.score / 100,
          size: 248,
          tone: p.watched ? RingPart.watch : RingPart.done,
          label: context.sayPart(p),
          children: [
            EmdObject(bodyPartObj(p.id), size: 56),
            DiscNumber(context.say.number(p.score)),
            DiscSmall(w.recordsOf100),
          ],
        ),
        const Gap(),
        if (p.watched) Words(w.recordsWatch, tone: Tone.warn, strong: true, center: true),
        if (p.toAsk.isNotEmpty || !p.watched)
          Words(p.toAsk.isEmpty ? w.recordsNothingFound : context.askAbout(p), tone: Tone.muted, center: true),
        const Gap.slab(),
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
        Words.small(w.recordsScoreNote, center: true),
      ],
    );
  }
}
