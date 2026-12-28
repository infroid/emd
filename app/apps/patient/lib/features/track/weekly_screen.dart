import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import 'week_controller.dart';
import 'widgets/plan_words.dart';

/// How did the last seven days go, and what is one thing to try next?
class WeeklyScreen extends ConsumerStatefulWidget {
  const WeeklyScreen({super.key});

  @override
  ConsumerState<WeeklyScreen> createState() => _WeeklyScreenState();
}

class _WeeklyScreenState extends ConsumerState<WeeklyScreen> {
  WeekChoice? _choice;

  void _set(WeekChoice choice) {
    final w = context.words;
    ref.read(weekPlanner).set(choice, w.trackChange(choice.name));
    context.toast(choice == WeekChoice.nothing ? w.trackNothingSet : w.trackChangeSet);
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay, choice = _choice;
    return EmdPage(
      head: EmdHead(
        w.trackWeek,
        sub: w.targetBetween(context.say.date(today.add(-7)), context.say.date(today.add(-1))),
        leading: const BackKey(),
      ),
      foot: EmdFoot(children: [EmdButton(w.trackSetIt, onPressed: choice == null ? null : () => _set(choice))]),
      children: [
        AsyncView(
          ref.watch(medicinesProvider),
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (context, _) => _doses(context, ref.watch(doseWeekProvider)),
        ),
        const Gap.slab(),
        EmdSlab(children: _changes(context, ref.watch(weekChangesProvider))),
        EmdSection(w.trackOneChange),
        EmdKeys.big([
          for (final c in WeekChoice.values)
            KeyItem(
              w.trackChange(c.name),
              obj: switch (c) {
                WeekChoice.walk => Obj.shoe,
                WeekChoice.bed => Obj.moon,
                WeekChoice.nothing => Obj.clock,
              },
              on: choice == c,
              onPressed: () => setState(() => _choice = c),
            ),
        ]),
      ],
    );
  }

  Widget _doses(BuildContext context, DoseWeek week) {
    final w = context.words;
    if (week.planned == 0) return Words(w.trackNoDoses, tone: Tone.muted, center: true);
    final words = w.trackDosesTaken(week.taken, week.planned);
    return Column(
      spacing: EmdSpace.gap,
      children: [
        EmdBeads(
          week.shares,
          words: [for (final d in week.days) context.weekday(d.day.weekday, letter: true)],
          label: [
            words,
            for (final d in week.days)
              if (d.taken < d.planned) '${context.weekday(d.day.weekday)} ${w.trackOf(d.taken, d.planned)}',
          ].join(', '),
        ),
        ExcludeSemantics(child: Words(words, tone: Tone.muted, center: true)),
      ],
    );
  }

  List<Widget> _changes(BuildContext context, List<WeekChange> all) {
    final w = context.words;
    if (all.isEmpty) return [EmdRow(w.trackSameWeek, obj: Obj.heartmonitor)];
    return [
      for (final c in all)
        EmdRow(
          context.nameOf(c.now.measure),
          obj: measureObj(c.now.measure),
          sub: c.better! ? w.trackBetter : w.trackSlipped,
          subTone: c.better! ? Tone.muted : Tone.warn,
          value: '${c.by < 0 ? '−' : '+'}${context.amountOf(c.now.measure, c.by.abs())}',
          unit: context.unitOf(c.now.measure),
          onPressed: () => context.open('measure', {'id': c.now.measure.id}),
        ),
    ];
  }
}
