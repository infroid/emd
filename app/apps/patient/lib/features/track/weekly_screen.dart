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
    choice == WeekChoice.nothing
        ? context.toast(w.trackNothingSet, kind: ToastKind.news)
        : context.toast(w.trackChangeSet);
    context.back<void>();
  }

  /// "5 to 11 Jun", "28 May to 3 Jun".
  String _days(Day today) {
    final first = today.add(-7), last = today.add(-1);
    return context.words.targetBetween(
      first.month == last.month ? '${first.day}' : context.say.date(first),
      context.say.date(last),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, choice = _choice, changes = ref.watch(weekChangesProvider);
    return EmdPage(
      head: EmdHead(w.trackWeek, sub: _days(context.say.now.indiaDay), leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.trackSetIt, onPressed: choice == null ? null : () => _set(choice))]),
      children: [
        AsyncView(
          ref.watch(medicinesProvider),
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (context, _) => _doses(context, ref.watch(doseWeekProvider)),
        ),
        if (changes.isNotEmpty) ...[
          const Gap.slab(),
          EmdSlab(children: [for (final c in changes) _change(context, c)]),
        ],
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

  /// How much more or less a day than the week before.
  Widget _change(BuildContext context, WeekChange c) {
    final w = context.words, m = c.measure, amount = context.amountOf(m, c.by.abs()), name = context.nameOf(m);
    final same = amount == context.amountOf(m, 0);
    return EmdRow(
      name,
      obj: measureObj(m),
      value: same ? w.trackSame : '${c.by < 0 ? '−' : '+'}$amount',
      unit: same || m.shape == Shape.span ? null : w.trackADay,
      say: '$name, ${same ? w.trackSameWeek : w.trackThanWeek(amount, c.by > 0 ? 'more' : 'less')}',
      onPressed: () => context.open('measure', {'id': m.id}),
    );
  }
}
