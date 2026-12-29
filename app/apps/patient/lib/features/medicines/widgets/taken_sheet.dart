import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';

/// The last 14 full days of one medicine, a bead for each, and the missed days by name.
class TakenSheet extends ConsumerWidget {
  const TakenSheet(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, history = ref.watch(doseHistoryProvider(id));
    final days = history == null ? const <DosesOfDay>[] : dosesByDay(history);
    return EmdSheet(
      title: w.medicinesTakenTitle(history?.taken ?? 0, history?.planned ?? 0),
      sub: w.medicinesLast14((history?.planned ?? 0) - (history?.taken ?? 0)),
      foot: [EmdButton.quiet(w.close, onPressed: context.closeSheet<void>)],
      children: [
        if (days.isNotEmpty) ...[
          _week(context, days.skip(7).toList(), first: true),
          _week(context, days.take(7).toList()),
        ],
      ],
    );
  }

  Widget _week(BuildContext context, List<DosesOfDay> days, {bool first = false}) {
    final said = _said(context, days), say = context.say;
    final span = context.words.medicinesSpan(say.date(days.first.day), say.date(days.last.day));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(span, first: first),
        EmdBeads(
          [for (final d in days) d.share],
          words: [for (final d in days) context.dayLetter(d.day.weekday)],
          label: '$span. $said',
        ),
        const Gap(),
        ExcludeSemantics(child: Words.small(said)),
      ],
    );
  }

  String _said(BuildContext context, List<DosesOfDay> days) {
    final w = context.words;
    if (days.every((d) => d.planned == 0)) return w.medicinesNotStarted;
    final missed = [
      for (final d in days)
        if (d.taken < d.planned) _missed(context, d),
    ];
    return missed.isEmpty ? w.medicinesAllTaken : w.medicinesMissed(missed.join(', '));
  }

  String _missed(BuildContext context, DosesOfDay d) {
    final day = context.say.date(d.day, weekday: true);
    return d.taken == 0 ? day : context.words.medicinesMissedSome(day, d.planned - d.taken, d.planned);
  }
}
