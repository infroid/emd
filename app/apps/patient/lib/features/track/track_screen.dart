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

/// What needs a look? How many topics, and a key for each, those to look at in front.
class TrackScreen extends ConsumerWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, topics = ref.watch(topicStatesProvider), late = ref.watch(lateDosesProvider);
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
            EmdKey(
              EmdIcons.heartPulse,
              label: w.trackAllReadings,
              onPressed: () => context.open('catDetail', {'id': RecordCategoryId.vitals.value}),
            ),
            EmdKey(EmdIcons.fileEarmarkPerson, label: w.trackDoctorPage, onPressed: () => context.open('doctorView')),
          ]),
        ],
      ),
      children: [
        if (topics.every((t) => t.now.measured.isEmpty))
          EmdEmpty(w.trackEmpty, obj: Obj.heartmonitor, action: w.trackLog, onAction: () => logMeasure(context))
        else
          _dial(context, topics),
        const Gap.group(),
        EmdRings(size: 80, [
          for (final t in topics) _ring(context, t, late),
          RingItem(w.trackRecords, obj: Obj.records, onPressed: () => context.open('ehr')),
          RingItem(w.trackResearch, obj: Obj.report, onPressed: () => context.open('research')),
        ]),
      ],
    );
  }

  Widget _dial(BuildContext context, List<TopicState> topics) {
    final w = context.words, look = topics.where((t) => t.toLookAt).length;
    return EmdDial.plain(
      size: 160,
      label: w.trackLooks(look, topics.length),
      children: [DiscNumber('$look'), DiscSmall(w.trackToLookAt)],
    );
  }

  RingItem _ring(BuildContext context, TopicState t, int? late) {
    final name = context.words.trackTopic(t.topic.name), sub = _remark(context, t, late);
    return RingItem(
      name,
      obj: topicObj(t.topic),
      sub: sub,
      subTone: t.toLookAt ? Tone.warn : Tone.muted,
      say: '$name, ${sub ?? _spoken(context, t)}',
      onPressed: () => switch (t.topic) {
        Topic.medicines => context.open('rx'),
        Topic.sleep => context.open('measure', const {'id': 'sleep'}),
        _ => context.open('trackTopic', {'id': t.topic.name}),
      },
    );
  }

  /// What to write under the name. Nothing while there is nothing to do.
  String? _remark(BuildContext context, TopicState t, int? late) {
    final w = context.words, worst = t.now.worst;
    return switch (t.look) {
      null => w.trackNotChecked,
      Look.off when worst == null => w.trackDosesLate(late ?? 0),
      Look.old when worst!.measure.shape == Shape.event => w.trackLateCheck(context.nameOf(worst.measure)),
      Look.off || Look.old => context.remarkOn(worst!),
      Look.never when t.now.look == Look.never => context.neverOf(worst!.measure),
      _ => null,
    };
  }

  /// What the colour alone says to those who see it.
  String _spoken(BuildContext context, TopicState t) => switch (t.look) {
    Look.plain => context.words.noTarget,
    Look.never => t.topic == Topic.medicines ? context.words.trackNoDoses : context.words.notMeasured,
    _ => switch (heroOf(t.now)) {
      final lead? => context.sayMeasure(lead),
      null => context.words.trackNoLook,
    },
  };
}
