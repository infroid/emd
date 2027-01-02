import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/dose_sheet.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/today_ring.dart';
import 'doses_sheet.dart';

/// The dose that is due, with the day as a ring around it: a piece for each dose. "Take" is the one filled button of Home. A press on the
/// row shows all doses of the day, the word above it all medicines.
class DoseNow extends StatelessWidget {
  const DoseNow(this.day, {super.key});
  final DoseDay day;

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
      return EmdSlab(
        children: [
          EmdRow(w.homeNoDosesToday, obj: Obj.pillbottle, sub: w.homeAllMedicines, onPressed: () => _all(context)),
        ],
      );
    }
    return SaidFor(
      builder: (context, said, say) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdSection(
            day.counted.isEmpty ? w.homeDosesToday : w.dosesTakenOf(day.takenCount, day.counted.length),
            first: true,
            action: w.homeMedicines,
            onAction: () => _all(context),
          ),
          EmdSlab(
            children: [
              if (day.counted.isNotEmpty)
                switch (day.next) {
                  final dose? when said == null => _due(context, dose, say),
                  _ => _done(context, said, say),
                },
              for (final d in day.blocked) _blocked(context, d),
            ],
          ),
        ],
      ),
    );
  }

  void _all(BuildContext context) => context.open('rx');

  Widget _ring(Obj obj) =>
      EmdMiniDial(fill: RingPieces(day.counted.map(day.partOf).toList()), obj: obj, size: 56, flat: true);

  Widget _due(BuildContext context, PlannedDose d, ValueChanged<String> say) {
    final w = context.words, late = day.stateOf(d) == DoseState.overdue, time = context.say.time(d.at);
    final strength = d.medicine.strength;
    return SideBySide(
      start: EmdRow(
        d.medicine.name,
        lead: _ring(d.medicine.obj),
        sub: (late ? w.homeDoseLateAt : w.homeDoseDue)(strength ?? w.notRecorded, time),
        subTone: late ? Tone.bad : Tone.muted,
        opens: false,
        say: w.homeDosesToday,
        onPressed: () => _take(context, say),
      ),
      end: EmdButton(
        w.homeTake,
        small: true,
        label: (late ? w.homeSayTakeLate : w.homeSayTake)(d.medicine.name, strength ?? '', time),
        onPressed: () => _take(context, say, d),
      ),
    );
  }

  /// "Taken" for a moment after a press, then what comes next.
  Widget _done(BuildContext context, String? said, ValueChanged<String> say) {
    final w = context.words, later = day.firstOpen;
    return EmdRow(
      said ?? (later == null ? w.homeAllDone : w.homeUpToDate),
      lead: _ring(Obj.tick),
      sub: later == null ? null : w.homeNextDose(later.medicine.name, context.say.time(later.at)),
      onPressed: () => _take(context, say),
    );
  }

  Widget _blocked(BuildContext context, PlannedDose d) => EmdRow(
    context.words.homeNextDose(d.medicine.name, context.say.time(d.at)),
    obj: d.medicine.obj,
    sub: context.words.homeNoAmount,
    subTone: Tone.warn,
    onPressed: () => context.open('rxDetail', {'id': d.medicine.id}),
  );
}
