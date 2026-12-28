import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import 'new_form.dart';

/// Every so many hours or minutes, day and night. The ring has a piece for each dose of a day, when that comes out even.
class NewInterval extends StatelessWidget {
  const NewInterval(this.form, {super.key});
  final NewForm form;

  @override
  Widget build(BuildContext context) {
    final w = context.words, d = form.draft, words = context.every(d.everyMinutes), hours = d.inHours;
    final pieces = hours && 24 % d.every == 0 ? 24 ~/ d.every : 1, unit = hours ? w.medicinesHours : w.medicinesMinutes;
    return Column(
      children: [
        EmdDial.parts(
          List.filled(pieces, RingPart.done),
          size: 240,
          label: '$words, ${w.medicinesDayNight}',
          children: [const EmdObject(Obj.clock, size: 64), DiscTitle(words), DiscSmall(w.medicinesDayNight)],
        ),
        const Gap.slab(),
        Row(
          spacing: EmdSpace.gap,
          children: [
            EmdStepper(
              value: d.every,
              min: hours ? 1 : 5,
              step: hours ? 1 : 5,
              max: hours ? 24 : (d.every > 120 ? d.every : 120),
              less: '${w.medicinesLess}, $unit',
              more: '${w.medicinesMoreOf}, $unit',
              onChanged: (n) => form.set((d) => d.every = n.toInt()),
            ),
            Expanded(
              child: EmdSeg(
                label: w.medicinesUnit,
                options: [(true, w.medicinesHours), (false, w.medicinesMin)],
                chosen: hours,
                // six hours never turn into six minutes
                onChanged: (inHours) => form.set((d) {
                  if (inHours != d.inHours) d.every = inHours ? 6 : 30;
                  d.inHours = inHours;
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
