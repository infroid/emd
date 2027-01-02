import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/next_visit.dart';
import '../../../shared/open_steps.dart';
import '../../../shared/research_fit.dart';
import '../../../shared/visit_words.dart';
import '../home_controller.dart';
import 'first_day.dart';
import 'news_row.dart';
import 'read_row.dart';

/// What comes next, the most pressing first: the prescription of today, the next visit, what has to be ordered again, what is left to do,
/// and last the read of the day. Nothing at all when nothing waits.
class NextSteps extends ConsumerWidget {
  const NextSteps({super.key, this.given});

  /// The visit of today with a prescription that was not opened yet.
  final Visit? given;

  /// So many things to do stand here, the others are on their own page.
  static const _most = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, visit = ref.watch(nextVisitProvider), low = ref.watch(runningLowProvider);
    final todo = ref.watch(openStepsProvider), first = ref.watch(nextStepProvider);
    final read = ref.watch(newReadProvider(context.say.locale)).value, today = context.say.now.indiaDay;
    final rows = [
      if (given case final given?) PrescriptionRow(given),
      if (visit != null) VisitRow(visit),
      if (low.isNotEmpty) LowRow(low),
      if (first != null) FirstStepRow(first),
      for (final s in todo.take(_most)) _TodoRow(s, today),
      if (read != null) ReadRow(read) else if (ref.watch(offersReadsProvider)) const ReadOffer(),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    final more = todo.length > _most;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.homeNext,
          action: more ? w.homeAllOf(todo.length) : null,
          say: more ? w.homeSayTodo(todo.length) : null,
          onAction: more ? () => context.open('todo') : null,
        ),
        EmdSlab(children: rows),
      ],
    );
  }
}

class _TodoRow extends StatelessWidget {
  const _TodoRow(this.step, this.today);
  final Step step;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final m = measureOfStep(step);
    return EmdRow(
      context.stepName(step),
      obj: m == null ? Obj.tick : measureObj(m),
      sub: context.stepWhen(step, today),
      subTone: step.lateOn(today) ? Tone.warn : Tone.muted,
      onPressed: () => context.open('todo'),
    );
  }
}
