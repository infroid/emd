import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/log_measure.dart';
import '../../shared/measure_words.dart';
import 'track_controller.dart';

/// What needs a look? Those values stand on top, the most urgent first. Then the last values of three other topics, and a key for every topic.
class TrackScreen extends ConsumerWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, look = ref.watch(needLookProvider), latest = ref.watch(latestProvider);
    return EmdPage(
      head: EmdHead(
        w.trackTitle,
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.plusLg, label: w.trackLog, onPressed: () => logMeasure(context))],
      ),
      foot: EmdFoot(
        children: [
          EmdButtons([
            EmdButton.secondary(w.trackPlan, onPressed: () => context.open('trackPlan')),
            EmdKey(EmdIcons.fileEarmarkPerson, label: w.trackDoctorPage, onPressed: () => context.open('doctorView')),
          ]),
        ],
      ),
      children: [
        if (look.isEmpty && latest.isEmpty)
          EmdEmpty(w.trackEmpty, obj: Obj.heartmonitor, action: w.trackLog, onAction: () => logMeasure(context)),
        if (look.isNotEmpty) ...[EmdSection(w.trackNeedLook, first: true), _values(context, look)],
        if (latest.isNotEmpty) ...[
          EmdSection(
            w.trackLatest,
            first: look.isEmpty,
            action: w.trackAll,
            say: w.trackAllReadings,
            onAction: () => context.open('catDetail', {'id': RecordCategoryId.vitals.value}),
          ),
          _values(context, latest.take(3)),
        ],
        EmdSection(w.trackTopics),
        EmdKeys([
          for (final t in ref.watch(topicStatesProvider)) _topic(context, t),
          KeyItem(w.trackWeek, obj: Obj.calendar, onPressed: () => context.open('weekly')),
          KeyItem(w.trackResearch, obj: Obj.report, onPressed: () => context.open('research')),
        ]),
      ],
    );
  }

  Widget _values(BuildContext context, Iterable<MeasureNow> values) => EmdRings([
    for (final m in values) context.measureRing(m, onPressed: () => context.open('measure', {'id': m.measure.id})),
  ]);

  /// No colour here: what needs a look stands on top. Words only where nobody knows: the doses, when the medicines did not load.
  KeyItem _topic(BuildContext context, TopicState t) {
    final w = context.words, name = w.trackTopic(t.topic.name);
    return KeyItem(
      name,
      obj: topicObj(t.topic),
      sub: t.look == null ? w.trackNotChecked : null,
      say: t.look == Look.never ? '$name, ${t.topic == Topic.medicines ? w.trackNoDoses : w.notMeasured}' : null,
      onPressed: () => switch (t.topic) {
        Topic.medicines => context.open('rx'),
        Topic.sleep => context.open('measure', const {'id': 'sleep'}),
        _ => context.open('trackTopic', {'id': t.topic.name}),
      },
    );
  }
}
