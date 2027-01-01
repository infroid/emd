import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/log_measure.dart';
import '../../shared/measure_words.dart';
import '../../shared/open_steps.dart';
import 'track_controller.dart';
import 'widgets/measure_dial.dart';
import 'widgets/not_there.dart';

/// How is one part of my health? Its worst value in front, then the others with their age, then what was asked for and never done.
class TrackTopicScreen extends ConsumerWidget {
  const TrackTopicScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = topicOf(id);
    // the medicines have pages of their own
    if (topic == null || topic == Topic.medicines) return const NotThere();
    final w = context.words, labs = topic == Topic.labs;
    return EmdPage(
      head: EmdHead(
        w.trackTopic(topic.name),
        leading: const BackKey(),
        trailing: [
          EmdKey(
            EmdIcons.plusLg,
            label: labs ? w.trackAddReport : w.trackLog,
            onPressed: () => labs ? context.open('upload') : logMeasure(context, topic: topic),
          ),
        ],
      ),
      foot: _next(context, topic),
      children: [
        ..._measures(context, ref.watch(topicsProvider).firstWhere((t) => t.topic == topic)),
        if (topic == Topic.checks) _todo(context, ref.watch(openStepsProvider)),
        if (labs) ...[
          const Gap.group(),
          EmdSlab(
            children: [
              EmdRow(
                w.trackLabReports,
                obj: Obj.report,
                onPressed: () => context.open('catDetail', {'id': RecordCategoryId.labReports.value}),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// The one thing to do here, where another page does it.
  Widget? _next(BuildContext context, Topic topic) {
    final w = context.words;
    final (words, id) = switch (topic) {
      Topic.food => (w.trackMealPlan, 'dietSheet'),
      Topic.mind || Topic.symptoms => (w.trackQuestions, 'briefAsk'),
      Topic.breath => (w.trackMedicines, 'rx'),
      _ => (null, null),
    };
    if (words == null) return null;
    return EmdFoot(children: [EmdButton.secondary(words, onPressed: () => context.open(id!))]);
  }

  List<Widget> _measures(BuildContext context, TopicNow now) {
    final w = context.words, hero = heroOf(now);
    final others = [...now.measured.where((m) => m != hero), ...now.never.where((m) => m.asked)];
    void open(MeasureNow m) => context.open('measure', {'id': m.measure.id});
    return [
      if (hero != null) ...[
        MeasureDial(hero, size: 220, named: true, onPressed: () => open(hero)),
        UnderDial(hero),
        const Gap.group(),
      ] else if (others.isEmpty)
        EmdEmpty(w.trackNever, obj: topicObj(now.topic), action: w.trackPlan, onAction: () => context.open('trackPlan'))
      else
        const Gap(),
      EmdRings([for (final m in others) context.measureRing(m, aged: true, onPressed: () => open(m))]),
    ];
  }

  Widget _todo(BuildContext context, List<Step> open) {
    final w = context.words, late = open.where((s) => s.lateOn(context.say.now.indiaDay)).length;
    if (open.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.group),
      child: EmdSlab(
        children: [
          EmdRow(
            w.trackTodo,
            obj: Obj.tick,
            sub: late > 0 ? w.trackLate(late) : w.trackLeft(open.length),
            subTone: late > 0 ? Tone.warn : Tone.muted,
            onPressed: () => context.open('todo'),
          ),
        ],
      ),
    );
  }
}
