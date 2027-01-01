import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/open_steps.dart';
import '../measure_controller.dart';
import 'goal_sheet.dart';
import 'readings_sheet.dart';
import 'source_words.dart';

/// What belongs to a measure: where it comes from, each reading, the goal, its lab test, the meal plan, its place in the body.
class MeasureRows extends ConsumerWidget {
  const MeasureRows(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = now.measure, goal = now.target?.goal, last = now.last, part = bodyPartOf(m);
    final said = m.id == 'sleep' ? ref.watch(measureProvider('sleepSaid')) : null;
    final rows = [
      if (last != null) _source(context, last),
      if (last != null)
        EmdRow(
          w.trackReadings(m.shape.name),
          obj: Obj.clock,
          onPressed: () => context.sheet<void>((_) => ReadingsSheet(m)),
        ),
      if (said?.last case final answer?)
        EmdRow(
          context.nameOf(said!.measure),
          obj: answerObj(said),
          value: context.valueOf(said.measure, answer),
          onPressed: () => context.open('measure', {'id': said.measure.id}),
        ),
      if (canAimFor(m) && now.target?.setBy == null && (goal != null || last != null))
        EmdRow(goal == null ? w.trackSetGoal : w.trackChangeGoal, obj: measureObj(m), onPressed: () => _aim(context)),
      if (m.id == 'glucose') _labTest(context, ref.watch(measureProvider('hba1c'))),
      if (m.id == 'glucose' || m.id == 'weight')
        EmdRow(w.trackMealPlan, obj: Obj.calorie, onPressed: () => context.open('dietSheet')),
      if (part != null)
        EmdRow(w.trackBodyMap, obj: bodyPartObj(part), onPressed: () => context.open('organ', {'id': part.value})),
    ];
    return rows.isEmpty ? const SizedBox() : EmdSlab(children: rows);
  }

  /// "From your watch, 7:02 AM". What came with a record opens it.
  Widget _source(BuildContext context, Reading last) {
    final m = now.measure, record = last.recordId;
    final when = !m.fromLab && last.at.indiaDay == now.now.indiaDay ? context.say.time(last.at) : null;
    return EmdRow(
      context.words.trackFrom(last.source.name),
      obj: sourceObj(last.source),
      value: when ?? context.say.date(last.at.indiaDay),
      onPressed: () => record == null
          ? context.open('sources')
          : context.open(m.fromLab ? 'labDetail' : 'recordDetail', {'id': record}),
    );
  }

  Widget _labTest(BuildContext context, MeasureNow test) {
    final w = context.words, name = context.nameOf(test.measure), due = dueDay(test);
    final when = due == null ? context.neverOf(test.measure) : context.say.date(due);
    final sub = due == null ? when : (test.old ? w.trackWasDue(when) : w.trackDue(when));
    return EmdRow(
      name,
      obj: Obj.lab,
      sub: sub,
      subTone: test.old || due == null ? Tone.warn : Tone.muted,
      end: due == null ? null : EmdLeaf(day: '${due.day}', month: context.say.month(due.month)),
      say: '$name, $sub',
      onPressed: () => context.open('measure', {'id': test.measure.id}),
    );
  }

  Future<void> _aim(BuildContext context) async {
    final done = await context.sheet<String>((_) => GoalSheet(now));
    if (done != null && context.mounted) context.toast(done);
  }
}
