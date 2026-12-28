import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';

/// How many records of a list need a look, with a piece for each. Nothing at all when none does: fine is silent.
class LookDial extends StatelessWidget {
  const LookDial(this.records, {super.key, required this.obj, required this.all});
  final List<HealthRecord> records;
  final Obj obj;

  /// These are all of them. Else the number is only about these.
  final bool all;

  /// More pieces than this are too thin to see.
  static const _most = 24;

  @override
  Widget build(BuildContext context) {
    final w = context.words, parts = [for (final r in records) _part(context, r)];
    final look = parts.where((p) => p == RingPart.watch).length, n = records.length;
    if (look == 0) return const SizedBox();
    final label = w.recordsNeedOf(look, '$n');
    final disc = [
      EmdObject(obj, size: 52),
      DiscNumber(context.say.number(look)),
      DiscSmall(all ? w.recordsNeeds(look) : w.recordsNeedsOfThese(look, '$n')),
    ];
    return Column(
      children: [
        n > _most
            ? EmdDial.share(look / n, tone: RingPart.watch, label: label, size: 208, children: disc)
            : EmdDial.parts(parts, label: label, size: 208, children: disc),
        const Gap.slab(),
      ],
    );
  }

  RingPart _part(BuildContext context, HealthRecord r) => switch (context.remarkOnRecord(r)?.tone) {
    Tone.warn || Tone.bad => RingPart.watch,
    Tone.muted => RingPart.todo,
    _ => RingPart.done,
  };
}
