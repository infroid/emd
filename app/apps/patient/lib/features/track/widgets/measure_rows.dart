import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../measure_controller.dart';
import '../plan_controller.dart';
import 'goal_sheet.dart';
import 'measure_dial.dart';

/// What belongs to a measure: its next lab test, the meal plan, the goal and whether it is tracked.
class MeasureRows extends ConsumerWidget {
  const MeasureRows(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = now.measure, target = now.target, goal = target?.goal;
    final deep = ref.watch(measureProvider('sleepDeep')).last;
    final mine = canAimFor(m) && target?.setBy == null && (goal != null || now.last != null);
    return EmdSlab(
      children: [
        if (m.id == 'sleep' && deep != null && deep.at.indiaDay == now.last?.at.indiaDay)
          EmdRow(
            context.nameOf(measureOf('sleepDeep')),
            obj: Obj.moon,
            value: context.valueOf(measureOf('sleepDeep'), deep),
            onPressed: () => context.open('measure', {'id': 'sleepDeep'}),
          ),
        if (m.id == 'glucose') _labTest(context, ref.watch(measureProvider('hba1c'))),
        if (m.id == 'glucose' || m.id == 'weight')
          EmdRow(w.trackMealPlan, obj: Obj.calorie, onPressed: () => context.open('dietSheet')),
        if (mine)
          EmdRow(
            w.trackMyGoal,
            obj: Obj.flag,
            value: goal == null ? w.trackNone : context.targetOf(m, Target(goal: goal)),
            onPressed: () => _setGoal(context),
          ),
        EmdRow(
          w.trackThis,
          obj: Obj.tick,
          end: EmdSwitch(
            on: ref.watch(planItemProvider(m.id))?.on ?? false,
            label: w.trackThis,
            onChanged: (on) => ref.read(planKeeper).track(m, on: on),
          ),
        ),
      ],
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

  Future<void> _setGoal(BuildContext context) async {
    final set = await context.sheet<bool>((_) => GoalSheet(now)) ?? false;
    if (set && context.mounted) context.toast(context.words.trackGoalSet);
  }
}
