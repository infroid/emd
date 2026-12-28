import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/log_measure.dart';
import '../../shared/measure_words.dart';
import '../../shared/visit_words.dart';
import 'track_controller.dart';

/// What is left to do, from the doctor and from the check-ups? The late ones first, what is done last.
class TodoScreen extends ConsumerWidget {
  const TodoScreen({super.key});

  /// Who does a check-up. For a clinician to confirm.
  static const _specialities = {'eyeCheck': 'ophthalmology', 'dentist': 'dentistry'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, open = ref.watch(openStepsProvider), today = context.say.now.indiaDay;
    final done = ref.watch(stepsProvider).where((s) => s.done).toList(), all = [...open, ...done];
    final late = open.where((s) => s.lateOn(today)).toList();
    final checkUp = late.map(_checkUpOf).nonNulls.firstOrNull;
    return EmdPage(
      head: EmdHead(w.trackTodo, leading: const BackKey()),
      foot: checkUp == null
          ? null
          : EmdFoot(
              children: [
                EmdButton(w.trackBookThe(_inside(context, checkUp)), onPressed: () => _book(context, checkUp)),
              ],
            ),
      children: all.isEmpty
          ? [EmdEmpty(w.trackNoSteps, obj: Obj.tick)]
          : [
              EmdDial.parts(
                [
                  for (final s in [...done, ...open])
                    s.done ? RingPart.done : (s.lateOn(today) ? RingPart.watch : RingPart.todo),
                ],
                size: 236,
                label: [
                  w.trackOf(done.length, all.length),
                  w.trackLeft(open.length),
                  if (late.isNotEmpty) w.trackLate(late.length),
                ].join(', '),
                children: open.isEmpty
                    ? [const EmdObject(Obj.tick, size: 72), DiscTitle(w.trackAllDone)]
                    : [DiscNumber('${open.length}'), DiscSmall(w.trackLeftWord)],
              ),
              const Gap.slab(),
              EmdSlab(children: [for (final s in all) _row(context, ref, s, today)]),
            ],
    );
  }

  /// The check-up a step is about. Null for anything else.
  static Measure? _checkUpOf(Step s) {
    final m = s.measure == null ? null : findMeasure(s.measure!);
    return m?.shape == Shape.event ? m : null;
  }

  /// "Book the eye check": a name in the middle of a sentence. ECG stays as it is.
  static String _inside(BuildContext context, Measure m) {
    final name = context.nameOf(m);
    return name == name.toUpperCase() ? name : name.toLowerCase();
  }

  static void _book(BuildContext context, Measure m) {
    final speciality = _specialities[m.id];
    speciality == null ? context.open('doctors') : context.open('specialtyDocs', {'id': speciality});
  }

  Widget _row(BuildContext context, WidgetRef ref, Step s, Day today) {
    final w = context.words, m = s.measure == null ? null : findMeasure(s.measure!), by = s.by, from = s.from;
    final late = s.lateOn(today);
    final when = s.done
        ? (s.doneOn == today ? w.trackDoneToday : w.trackDone(context.say.date(s.doneOn!)))
        : late
        ? w.trackDaysLate(today.since(by!))
        : by == null
        ? null
        : w.trackBy(context.say.date(by));
    return EmdRow(
      // a check-up of our own list has a name in both languages, what a doctor wrote stays as it is
      from == null && _checkUpOf(s) != null ? context.nameOf(m!) : s.title,
      obj: m == null ? Obj.flag : measureObj(m),
      sub: [if (from != null && !s.done) shortName(from), ?when].join(', '),
      subTone: late ? Tone.warn : Tone.muted,
      picked: s.done,
      many: true,
      onPressed: () => _tick(context, ref, s),
    );
  }

  /// A check-up is only done with a day, and that day also counts as the last one.
  Future<void> _tick(BuildContext context, WidgetRef ref, Step s) async {
    final steps = ref.read(stepsProvider.notifier), checkUp = _checkUpOf(s);
    if (!s.done && checkUp != null) {
      final saved = await logMeasure(context, measure: checkUp);
      if (!saved || !context.mounted || ref.read(measureProvider(checkUp.id)).old) return;
    }
    steps.setDone(s.id, done: !s.done);
  }
}
