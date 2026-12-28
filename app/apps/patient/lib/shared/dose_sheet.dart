import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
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

  Future<void> _pick(DateTime now) async {
    final minute = await context.askTime(context.words.doseTakenAt, start: _chosen ?? now.minuteOfDay);
    if (mounted && minute != null) setState(() => _chosen = minute);
  }

  void _log(DateTime at) {
    if (_logged) return;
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
    final today = at.indiaDay == now.indiaDay, person = ref.watch(personProvider).value?.name.split(' ').first ?? '';
    ref.watch(takenDosesProvider);
    final last = ref.read(doseLog).lately(m.id);
    return EmdSheet(
      title: person.isEmpty ? m.name : w.doseTitle(m.name, person),
      foot: [
        EmdButton(w.doseTook, onPressed: can && !ahead ? () => _log(at) : null),
        EmdButton.quiet(w.cancel, onPressed: () => context.closeSheet(false)),
      ],
      children: [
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
}

/// The amount on a dial, big enough to compare with what is in the hand.
class _Amount extends StatelessWidget {
  const _Amount(this.medicine);
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final q = medicine.amountPerDose, amount = q == null ? null : context.amount(q), tool = context.toolOf(medicine);
    return Column(
      children: [
        EmdDial.parts(
          const [RingPart.todo],
          size: 190,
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
