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
import '../../shared/visit_words.dart';
import 'widgets/booking.dart';

/// What is left to do, from the doctor and from the check-ups? The late ones first, what is done last.
class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, open = ref.watch(openStepsProvider), today = context.say.now.indiaDay;
    final done = ref.watch(stepsProvider).where((s) => s.done).toList(), all = [...open, ...done];
    final late = open.where((s) => s.lateOn(today)).length;
    final next = open.map(_measureOf).nonNulls.where(context.canBook).firstOrNull;
    return EmdPage(
      head: EmdHead(w.trackTodo, leading: const BackKey()),
      foot: next == null
          ? null
          : EmdFoot(children: [EmdButton(context.bookWords(next), onPressed: () => context.book(next))]),
      children: all.isEmpty
          ? [EmdEmpty(w.trackNoSteps, obj: Obj.tick)]
          : [
              EmdDial.parts(
                [
                  for (final s in [...done, ...open])
                    s.done ? RingPart.done : (s.lateOn(today) ? RingPart.watch : RingPart.todo),
                ],
                size: 200,
                label: [
                  w.trackOf(done.length, all.length),
                  w.trackLeft(open.length),
                  if (late > 0) w.trackLate(late),
                ].join(', '),
                children: open.isEmpty
                    ? [const EmdObject(Obj.tick, size: 72), DiscTitle(w.trackAllDone)]
                    : [DiscNumber(w.trackOf(done.length, all.length)), DiscSmall(w.trackDone.toLowerCase())],
              ),
              const Gap.group(),
              EmdSlab(children: [for (final s in all) _row(context, ref, s, today)]),
            ],
    );
  }

  static Measure? _measureOf(Step s) => s.measure == null ? null : findMeasure(s.measure!);

  Widget _row(BuildContext context, WidgetRef ref, Step s, Day today) {
    final w = context.words, m = _measureOf(s), late = s.lateOn(today), from = s.from, by = s.by;
    final sub = [
      if (from != null) shortName(from),
      if (late) _late(context, today.since(by!)) else if (by != null) w.trackBy(context.say.date(by)),
    ].join(', ');
    return EmdRow(
      // a check-up of our own list has a name in both languages, what a doctor wrote stays as it is
      from == null && m?.shape == Shape.event ? context.nameOf(m!) : s.title,
      obj: m == null ? Obj.tick : measureObj(m),
      sub: s.done
          ? w.trackDone
          : sub.isEmpty
          ? null
          : sub[0].toUpperCase() + sub.substring(1),
      subTone: late ? Tone.warn : Tone.muted,
      picked: s.done,
      many: true,
      onPressed: () => _tick(context, ref, s, m),
    );
  }

  /// "9 days late", "4 months late".
  static String _late(BuildContext context, int days) =>
      days < 45 ? context.words.trackDaysLate(days) : context.words.trackMonthsLate((days / 30.4).round());

  /// A check-up is only done with a day, and that day also counts as the last one.
  Future<void> _tick(BuildContext context, WidgetRef ref, Step s, Measure? m) async {
    final steps = ref.read(stepsProvider.notifier);
    if (!s.done && m != null && m.shape == Shape.event) {
      final saved = await logMeasure(context, measure: m);
      if (!saved || !context.mounted || ref.read(measureProvider(m.id)).old) return;
    }
    steps.setDone(s.id, done: !s.done);
  }
}
