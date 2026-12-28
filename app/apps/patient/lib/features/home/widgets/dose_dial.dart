import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/dose_sheet.dart';
import '../../../shared/medicine_words.dart';
import 'doses_sheet.dart';

/// The day as a ring with a piece for each dose. A press on the disc takes the dose that is due.
class DoseDial extends StatelessWidget {
  const DoseDial(this.day, {super.key});
  final DoseDay day;

  RingPart _part(PlannedDose d) => switch (day.stateOf(d)) {
    DoseState.taken => RingPart.done,
    DoseState.overdue => RingPart.late,
    DoseState.later => RingPart.todo,
  };

  /// Takes [dose], or the one the person picks from the list of the day.
  Future<void> _take(BuildContext context, ValueChanged<String> say, [PlannedDose? dose]) async {
    final picked = dose ?? await showDosesOf(context, day);
    if (picked == null || !context.mounted) return;
    if (await askDose(context, picked.medicine, planned: picked) && context.mounted) say(context.words.doseTaken);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    if (day.plan.isEmpty) {
      return EmdEmpty(
        w.homeNoDoses,
        obj: Obj.pillbottle,
        action: w.homeAddMedicine,
        onAction: () => context.open('rxNew'),
      );
    }
    return SaidFor(
      builder: (context, said, say) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdDial.parts(
            day.plan.map(_part).toList(),
            size: 248,
            said: said,
            label: _label(context),
            onPressed: () => _take(context, say, day.next),
            children: day.next == null ? _done(context) : _due(context, day.next!),
          ),
          EmdUnder(w.homeTakenOf(day.takenCount, day.plan.length), onPressed: () => _take(context, say)),
          if (day.blocked.isNotEmpty) ...[
            EmdSlab(children: day.blocked.map((d) => _blocked(context, d)).toList()),
            const Gap(),
          ],
        ],
      ),
    );
  }

  String _label(BuildContext context) {
    final w = context.words, d = day.next;
    if (d == null) return w.homeDosesToday;
    final text = day.stateOf(d) == DoseState.overdue ? w.homeSayTakeLate : w.homeSayTake;
    return text(d.medicine.name, d.medicine.strength ?? '', context.say.time(d.at));
  }

  List<Widget> _due(BuildContext context, PlannedDose d) {
    final w = context.words, late = day.stateOf(d) == DoseState.overdue;
    return [
      EmdObject(d.medicine.obj, size: 64),
      DiscTitle(d.medicine.name),
      DiscSmall(
        (late ? w.homeDoseLateAt : w.homeDoseDue)(d.medicine.strength ?? w.notRecorded, context.say.time(d.at)),
        tone: late ? Tone.bad : Tone.muted,
      ),
      DiscAction(w.homeTake),
    ];
  }

  List<Widget> _done(BuildContext context) {
    final w = context.words, later = day.firstOpen;
    return [
      const EmdDone(size: 40),
      DiscTitle(later == null ? w.homeAllDone : w.homeUpToDate),
      if (later != null) DiscSmall(w.homeNextDose(later.medicine.name, context.say.time(later.at))),
    ];
  }

  Widget _blocked(BuildContext context, PlannedDose d) => EmdRow(
    context.words.homeNextDose(d.medicine.name, context.say.time(d.at)),
    obj: d.medicine.obj,
    sub: context.words.homeNoAmount,
    subTone: Tone.warn,
    onPressed: () => context.open('rxDetail', {'id': d.medicine.id}),
  );
}
