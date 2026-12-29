import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../group_controller.dart';

/// The one thing to know about a branch today.
String branchNews(BuildContext context, Branch b) {
  final w = context.words;
  if (b.asked) return w.chainAsked;
  return b.late ? w.chainCollects(b.collected) : w.chainVisitsOf(b.visits);
}

/// One branch: what it collects over two weeks, and the few numbers around it.
class BranchView extends ConsumerWidget {
  const BranchView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(groupProvider).requireValue.where((b) => b.id == id).firstOrNull;
    if (b == null) return EmdEmpty(w.chainNone, obj: Obj.hospital);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title(b.name, center: true),
        const Gap(),
        EmdBig('${b.collected}%', over: w.chainCollected, center: true),
        Words.small(w.chainLimit(85), center: true, tone: b.late ? Tone.bad : Tone.muted),
        const Gap(),
        EmdTrend(b.fortnight, label: w.chainFortnight, lo: 85, hi: 100),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.chainVisitsHead, '${b.visits}, ${b.change > 0 ? '+' : '−'}${b.change.abs()}%'),
              FactLine(w.chainMoney, w.chainTookOf(context.say.rupees(b.took), context.say.rupees(b.billed))),
              if (b.beds != null) FactLine(w.chainBeds, w.chainFullOf(b.beds!, b.bedCount)),
              FactLine(w.chainStaff, '${b.people}'),
              FactLine(w.chainOut, '${b.out}', b.out >= 5 ? Tone.bad : Tone.plain),
              FactLine(w.chainOwnRules, '${b.ownRules}'),
            ]),
          ],
        ),
      ],
    );
  }
}

class BranchAsk extends ConsumerStatefulWidget {
  const BranchAsk(this.id, {super.key});
  final String id;

  @override
  ConsumerState<BranchAsk> createState() => _BranchAskState();
}

class _BranchAskState extends ConsumerState<BranchAsk> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(groupProvider).requireValue.where((b) => b.id == widget.id).firstOrNull;
    if (b == null) return const SizedBox();
    if (b.asked) return EmdStateLine(w.chainAsked, icon: EmdIcons.check2, tone: Tone.act);
    void ask() => attempt(() => ref.read(groupProvider.notifier).ask(b.id));
    return b.news
        ? EmdButton(w.chainAsk, wide: true, onPressed: busy ? null : ask)
        : EmdButton.secondary(w.chainAsk, wide: true, onPressed: busy ? null : ask);
  }
}
