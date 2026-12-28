import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/today_ring.dart';

/// All doses of today. Answers with the dose the person wants to take now.
Future<PlannedDose?> showDosesOf(BuildContext context, DoseDay day) =>
    context.sheet<PlannedDose>((_) => _DosesSheet(day));

/// What is due under the sunrise, the sun, the sunset and the moon. A full ring is taken, a red one late, an empty one still to come.
class _DosesSheet extends StatelessWidget {
  const _DosesSheet(this.day);
  final DoseDay day;

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.homeDosesToday,
    foot: [
      EmdButton.secondary(
        context.words.homeAllMedicines,
        onPressed: () {
          context.closeSheet<PlannedDose>();
          context.open('rx');
        },
      ),
    ],
    children: [
      for (final part in DayPart.values)
        if (day.plan.where((d) => DayPart.of(d.at.minuteOfDay) == part).toList() case final doses when doses.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: EmdSpace.gap),
            child: _group(context, part, doses),
          ),
    ],
  );

  Widget _group(BuildContext context, DayPart part, List<PlannedDose> doses) => Row(
    children: [
      SizedBox(width: 72, child: EmdSigns([SignItem(context.words.dayPart(part.name), obj: part.obj)])),
      Expanded(child: EmdRings(doses.map((d) => _ring(context, d)).toList(), columns: 2, size: 72)),
    ],
  );

  RingItem _ring(BuildContext context, PlannedDose d) {
    final w = context.words, taken = day.takenOf(d), state = day.stateOf(d), time = context.say.time(taken?.at ?? d.at);
    final words = switch (state) {
      DoseState.taken => w.homeDoseTaken(time),
      DoseState.overdue => w.homeDoseLate(time),
      DoseState.later => w.homeDoseLater(time),
    };
    final soon = state != DoseState.taken && d.at.difference(day.now) <= DoseDay.ahead;
    return RingItem(
      d.medicine.name,
      obj: d.medicine.obj,
      fill: RingPieces([day.partOf(d)]),
      tone: state == DoseState.overdue ? RingPart.late : RingPart.done,
      sub: words,
      say: '${d.medicine.name}, $words',
      onPressed: soon ? () => context.closeSheet(d) : null,
    );
  }
}
