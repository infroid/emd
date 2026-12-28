import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'medicine_words.dart';

/// The one sheet in front of every dose. Nothing is logged before the person confirms it. True when it was.
Future<bool> askDose(BuildContext context, Medicine medicine, {PlannedDose? planned}) async =>
    await context.sheet<bool>((_) => DoseSheet(medicine, planned: planned)) ?? false;

/// What, how much, how and when. A missing amount or route is never guessed: it says so and nothing can be logged.
class DoseSheet extends ConsumerStatefulWidget {
  const DoseSheet(this.medicine, {super.key, this.planned});
  final Medicine medicine;

  /// The dose of today's plan this is about. Null for one that has no fixed time.
  final PlannedDose? planned;

  @override
  ConsumerState<DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends ConsumerState<DoseSheet> {
  /// Minutes since midnight. Null: now, however long the sheet stays open.
  int? _chosen;

  Future<void> _pick(DateTime now) async {
    final minute = await context.askTime(context.words.doseTakenAt, start: _chosen ?? now.minuteOfDay);
    if (mounted && minute != null) setState(() => _chosen = minute);
  }

  void _log(DateTime at) {
    ref.read(doseLog).log(widget.medicine, at, planned: widget.planned);
    context.closeSheet(true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = widget.medicine, now = ref.watch(nowProvider);
    final at = _chosen == null ? now : now.indiaDay.at(_chosen!), ahead = at.isAfter(now), can = canLogDose(m);
    final person = ref.watch(personProvider).value?.name.split(' ').first ?? '',
        last = ref.read(doseLog).lastToday(m.id);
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
          if (widget.planned != null) (context.say.time(widget.planned!.at), w.doseDue),
        ]),
        if (last != null) ...[const Gap(), EmdNote(w.doseAlready(context.say.time(last)), tone: Tone.warn)],
        if (can) ...[
          const Gap(),
          EmdPicker(w.doseTakenAt, value: context.say.time(at), icon: EmdIcons.clock, onPressed: () => _pick(now)),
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
