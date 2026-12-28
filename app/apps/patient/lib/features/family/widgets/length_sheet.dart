import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../family_words.dart';

/// How much longer, counted from today. Answers with a [CareLength].
class LengthSheet extends StatelessWidget {
  const LengthSheet(this.carer, {super.key});
  final Carer carer;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.familyHowLong,
      sub: w.familyUntil(context.say.date(carer.endsAt.indiaDay, year: true)),
      children: [
        EmdSlab(
          children: [
            for (final l in CareLength.values)
              EmdRow(
                w.familyLength(l.name),
                value: context.say.date(context.endOf(l), year: true),
                onPressed: () => context.closeSheet(l),
              ),
          ],
        ),
      ],
    );
  }
}
