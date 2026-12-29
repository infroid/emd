import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/record_words.dart';

/// How many records of a list need a look. Nothing at all when none does: fine is silent.
class LookDial extends StatelessWidget {
  const LookDial(this.records, {super.key, required this.obj, required this.all});
  final List<HealthRecord> records;
  final Obj obj;

  /// These are all of them. Else the number is only about these.
  final bool all;

  @override
  Widget build(BuildContext context) {
    final w = context.words, look = records.where((r) => _needsLook(context, r)).length, n = records.length;
    if (look == 0) return const SizedBox();
    final disc = [
      EmdObject(obj, size: 52),
      DiscNumber(context.say.number(look)),
      DiscSmall(all ? w.recordsNeeds(look) : w.recordsNeedsOfThese(look, '$n')),
    ];
    return Column(
      children: [
        EmdDial.plain(label: w.recordsNeedOf(look, '$n'), children: disc),
        const Gap.slab(),
      ],
    );
  }

  bool _needsLook(BuildContext context, HealthRecord r) => switch (context.remarkOnRecord(r)?.tone) {
    Tone.warn || Tone.bad => true,
    _ => false,
  };
}
