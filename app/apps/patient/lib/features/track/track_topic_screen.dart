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
import 'widgets/doses_topic.dart';
import 'widgets/measure_dial.dart';
import 'widgets/not_there.dart';

/// How is one part of my health? Its worst value in front, then the others, then what was never measured.
class TrackTopicScreen extends ConsumerWidget {
  const TrackTopicScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = topicOf(id);
    if (topic == null) return const NotThere();
    final w = context.words, now = ref.watch(topicsProvider).firstWhere((t) => t.topic == topic);
    return EmdPage(
      head: EmdHead(
        w.trackTopic(topic.name),
        leading: const BackKey(),
        trailing: [
          if (topic == Topic.labs)
            EmdKey(EmdIcons.plusLg, label: w.trackAddReport, onPressed: () => context.open('upload'))
          else if (topic != Topic.medicines)
            EmdKey(
              EmdIcons.plusLg,
              label: w.trackLog,
              onPressed: () => logMeasure(context, topic: topic),
            ),
        ],
      ),
      foot: topic == Topic.checks
          ? EmdFoot(children: [EmdButton(w.trackBook, onPressed: () => context.open('doctors'))])
          : null,
      children: topic == Topic.medicines ? const [DosesTopic()] : _measures(context, now),
    );
  }

  List<Widget> _measures(BuildContext context, TopicNow now) {
    final w = context.words, measured = now.measured;
    final hero = measured.where((m) => m.look == now.look).firstOrNull ?? measured.firstOrNull;
    void open(MeasureNow m) => context.open('measure', {'id': m.measure.id});
    EmdRings rings(Iterable<MeasureNow> all) =>
        EmdRings([for (final m in all) context.measureRing(m, onPressed: () => open(m))]);
    return [
      if (hero == null)
        EmdEmpty(w.trackNever, obj: topicObj(now.topic), action: w.trackPlan, onAction: () => context.open('trackPlan'))
      else ...[
        MeasureDial(hero, named: true, onPressed: () => open(hero)),
        UnderDial(hero),
        if (measured.length > 1) ...[const Gap.group(), rings(measured.where((m) => m != hero))],
      ],
      if (now.never.isNotEmpty) ...[
        if (hero == null)
          const Gap.group()
        else
          EmdSection(w.trackNever, action: w.trackPlan, onAction: () => context.open('trackPlan')),
        rings(now.never),
      ],
    ];
  }
}
