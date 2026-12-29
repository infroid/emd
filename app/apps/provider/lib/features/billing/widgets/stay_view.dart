import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../bills_controller.dart';

/// How much of the approval is gone, in twenty parts.
class UsedBar extends StatelessWidget {
  const UsedBar(this.stay, {super.key});
  final StayBill stay;

  @override
  Widget build(BuildContext context) {
    final part = (stay.used * 20).round().clamp(0, 20);
    return EmdDayBar([
      for (var i = 0; i < 20; i++) i >= part ? BarPart.open : (stay.tight ? BarPart.bad : BarPart.now),
    ], label: context.words.billingUsedSay((stay.used * 100).round()));
  }
}

/// The bill of a stay so far, by kind. The family can ask for it on any day.
class StayView extends ConsumerWidget {
  const StayView(this.bed, {super.key});
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = ref.watch(staysProvider).requireValue.where((s) => s.bed == bed).firstOrNull;
    if (s == null) return EmdEmpty(w.billingNoStays, obj: Obj.bed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow('${s.name}, ${s.age}', obj: Obj.bed, sub: '${w.dayNumber(s.day)}, ${s.why}'),
        const Gap(),
        EmdBig(context.say.rupees(s.sum), over: w.billingSoFar, center: true),
        const Gap(),
        UsedBar(s),
        const Gap(),
        Words.small(
          s.payer == null
              ? w.billingPaidAhead(context.say.rupees(s.limit))
              : w.billingApproved(s.payer!, context.say.rupees(s.limit)),
          center: true,
          tone: s.tight ? Tone.bad : Tone.muted,
        ),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              for (final (part, rupees) in s.lines) FactLine(w.billingPart(part.name), context.say.rupees(rupees)),
            ]),
          ],
        ),
      ],
    );
  }
}

class StayAsk extends ConsumerStatefulWidget {
  const StayAsk(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<StayAsk> createState() => _StayAskState();
}

class _StayAskState extends ConsumerState<StayAsk> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(staysProvider).requireValue.where((s) => s.bed == widget.bed).firstOrNull;
    if (s == null) return const SizedBox();
    if (s.asked) return EmdStateLine(w.billingAsked, icon: EmdIcons.check2, tone: Tone.act);
    final words = s.payer == null ? w.billingAskAhead : w.billingAskMore;
    void ask() => attempt(() => ref.read(staysProvider.notifier).ask(s.bed));
    return s.tight
        ? EmdButton(words, wide: true, onPressed: busy ? null : ask)
        : EmdButton.secondary(words, wide: true, onPressed: busy ? null : ask);
  }
}
