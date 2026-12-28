import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/log_measure.dart';
import '../../shared/measure_words.dart';
import 'track_controller.dart';
import 'widgets/measure_dial.dart';

/// What needs a look? The value that is furthest off stands in front, then what else to look at, then every topic.
class TrackScreen extends ConsumerWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, shelf = ref.watch(shelfProvider), steps = ref.watch(openStepsProvider);
    void open(MeasureNow m) => context.open('measure', {'id': m.measure.id});
    return EmdPage(
      head: EmdHead(
        w.trackTitle,
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.plusLg, label: w.trackLog, onPressed: () => logMeasure(context))],
      ),
      children: [
        if (shelf.isEmpty)
          EmdEmpty(
            w.trackEmpty,
            obj: Obj.heartmonitor,
            action: w.trackLog,
            actionIcon: EmdIcons.plusLg,
            onAction: () => logMeasure(context),
          )
        else if (shelf.hero case final hero?) ...[
          MeasureDial(hero, named: true, onPressed: () => open(hero)),
          UnderDial(hero),
          const Gap.group(),
        ] else ...[
          Words.title(w.trackNeedLook(shelf.needLook)),
          const Gap.slab(),
        ],
        EmdRings([for (final m in shelf.rings) context.measureRing(m, onPressed: () => open(m))]),
        const Gap.group(),
        EmdKeys([
          KeyItem(
            w.trackTodo,
            icon: EmdIcons.check2All,
            sub: steps.isEmpty ? null : w.trackLeft(steps.length),
            tone: steps.any((s) => s.lateOn(context.say.now.indiaDay)) ? Tone.warn : Tone.muted,
            onPressed: () => context.open('todo'),
          ),
          KeyItem(w.trackWeek, icon: EmdIcons.graphUp, onPressed: () => context.open('weekly')),
          KeyItem(w.trackDoctor, icon: EmdIcons.stethoscope, onPressed: () => context.open('doctorView')),
          KeyItem(w.trackSources, icon: EmdIcons.smartwatch, onPressed: () => context.open('sources')),
        ]),
        EmdSection(w.trackTopics, action: w.trackPlan, onAction: () => context.open('trackPlan')),
        EmdKeys.big([for (final t in ref.watch(shownTopicsProvider)) _topic(context, ref, t)]),
      ],
    );
  }

  KeyItem _topic(BuildContext context, WidgetRef ref, TopicNow t) {
    final w = context.words, doses = t.topic == Topic.medicines, late = doses ? ref.watch(lateDosesProvider) : null;
    final (words, tone) = switch (t.look) {
      _ when doses =>
        late == null
            ? (w.trackNotChecked, Tone.muted)
            : late == 0
            ? (null, Tone.muted)
            : (w.trackDosesLate(late), Tone.warn),
      Look.fine => (t.measured.isEmpty ? w.notMeasured : null, Tone.muted),
      _ => (context.remarkOn(t.worst!), Tone.warn),
    };
    return KeyItem(
      w.trackTopic(t.topic.name),
      obj: topicObj(t.topic),
      sub: words,
      tone: tone,
      onPressed: () => doses ? context.open('rx') : context.open('trackTopic', {'id': t.topic.name}),
    );
  }
}
