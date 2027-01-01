import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'allergy.dart';
import 'medicine_words.dart';

/// The one sheet in front of every dose. Nothing is logged before the person confirms it. True when it was: then `newest` of `doseLog` is
/// this dose, and `takeBack` undoes it. [often] says when a dose without [planned] is due: "Morning and night".
Future<bool> askDose(BuildContext context, Medicine medicine, {PlannedDose? planned, String? often}) async =>
    await context.sheet<bool>((_) => DoseSheet(medicine, planned: planned, often: often)) ?? false;

/// What, how much, how and when. A missing amount or route is never guessed: it says so and nothing can be logged.
class DoseSheet extends ConsumerStatefulWidget {
  const DoseSheet(this.medicine, {super.key, this.planned, this.often});
  final Medicine medicine;

  /// The dose of today's plan this is about. Null for one that has no fixed time.
  final PlannedDose? planned;
  final String? often;

  @override
  ConsumerState<DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends ConsumerState<DoseSheet> {
  /// Minutes since midnight. Null: now, however long the sheet stays open.
  int? _chosen;

  /// The sheet still moves away while a second tap can come: it logs once.
  bool _logged = false;

  /// The question before a dose that the plan does not have.
  bool _asking = false;

  Future<void> _pick(DateTime now) async {
    final minute = await context.askTime(context.words.doseTakenAt, start: _chosen ?? now.minuteOfDay);
    if (mounted && minute != null) setState(() => _chosen = minute);
  }

  /// How many doses of today are taken and planned. Null when this one still fits, or when it has no plan to go beyond.
  (int, int)? _beyond(DateTime at) {
    final day = ref.read(doseDayProvider).value, id = widget.medicine.id;
    if (day == null || at.indiaDay != day.now.indiaDay) return null;
    final taken = day.takenOn(id), planned = day.plannedOn(id);
    return planned > 0 && taken >= planned ? (taken, planned) : null;
  }

  void _log(DateTime at) {
    if (_logged) return;
    if (_beyond(at) != null && !_asking) return setState(() => _asking = true);
    _logged = true;
    ref.read(doseLog).log(widget.medicine, at, planned: widget.planned);
    context.closeSheet(true);
  }

  void _never(TakenDose dose) {
    ref.read(doseLog).takeBack(dose);
    context.toast(context.words.doseRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.medicine, now = ref.watch(nowProvider);
    final at = _chosen == null ? now : takenAt(_chosen!, now), ahead = at.isAfter(now), can = canLogDose(m);
    final today = at.indiaDay == now.indiaDay;
    ref.watch(takenDosesProvider);
    final last = ref.read(doseLog).lately(m.id);
    // kept while the sheet is open, or there is no plan to compare with
    ref.watch(doseDayProvider);
    if (_asking) return _more(_beyond(at)!, at);
    return EmdSheet(
      title: m.name,
      foot: [
        EmdButton(w.doseTook, onPressed: can && !ahead ? () => _log(at) : null),
        EmdButton.quiet(w.cancel, onPressed: () => context.closeSheet(false)),
      ],
      children: [
        AllergyNote(m),
        if (!can) ...[EmdNote(w.doseStopWhy, title: w.doseStop, tone: Tone.warn), const Gap()],
        _Amount(m),
        const Gap(),
        EmdFacts([
          (m.strength ?? w.notRecorded, w.doseStrength),
          (context.routeOf(m) ?? w.notRecorded, w.doseHow),
          if (widget.planned case final due?)
            (context.say.time(due.at), w.doseDue)
          else if (widget.often case final often?)
            (often, w.doseOften),
        ]),
        if (last != null) ...[
          const Gap(),
          EmdNote(
            w.doseAlready(last.at.indiaDay == now.indiaDay ? 'today' : 'yesterday', context.say.time(last.at)),
            tone: Tone.warn,
            action: w.doseNever,
            onAction: () => _never(last),
          ),
        ],
        if (can) ...[
          const Gap(),
          EmdPicker(
            w.doseTakenAt,
            value: today ? context.say.time(at) : context.say.dayTime(at),
            icon: EmdIcons.clock,
            onPressed: () => _pick(now),
          ),
          if (ahead) ...[const Gap.s(), EmdNote(w.doseAhead, tone: Tone.bad, alert: true)],
        ],
      ],
    );
  }

  /// For a clinician to confirm: the words, and for which medicines one dose too many is dangerous at once.
  Widget _more((int, int) today, DateTime at) {
    final w = context.words;
    return EmdSheet(
      title: w.doseMore,
      sub: w.doseMoreTaken(today.$1, today.$2),
      foot: [
        EmdButton(w.doseNever, onPressed: () => context.closeSheet(false)),
        EmdButton.quiet(w.doseTook, red: true, onPressed: () => _log(at)),
      ],
      children: [EmdNote(w.doseMoreWhy, tone: Tone.warn, alert: true)],
    );
  }
}

/// The amount, big enough to compare with what is in the hand.
class _Amount extends StatelessWidget {
  const _Amount(this.medicine);
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final q = medicine.amountPerDose, amount = q == null ? null : context.amount(q), tool = context.toolOf(medicine);
    return Column(
      children: [
        EmdDial.plain(
          size: 168,
          label: '${context.words.doseAmount}: ${amount ?? context.words.notRecorded}',
          children: [
            EmdObject(medicine.obj, size: 60),
            if (amount != null) DiscTitle(amount) else DiscSmall(context.words.notRecorded, tone: Tone.bad),
          ],
        ),
        if (tool != null) ...[const Gap.s(), Words.small(tool, center: true)],
      ],
    );
  }
}
