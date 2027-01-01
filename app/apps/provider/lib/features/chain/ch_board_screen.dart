import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'group_controller.dart';
import 'widgets/branch_view.dart';

/// Which branch needs a call? Counts only: who a patient is opens only in the branch.
class ChBoardScreen extends ConsumerStatefulWidget {
  const ChBoardScreen({super.key});

  @override
  ConsumerState<ChBoardScreen> createState() => _ChBoardScreenState();
}

class _ChBoardScreenState extends ConsumerState<ChBoardScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      'Asha Health',
      root: true,
      value: ref.watch(groupProvider),
      retry: () => ref.invalidate(groupProvider),
      acts: [
        Act(w.chainNew, EmdIcons.shop, () => context.open('chNew')),
        Act(w.chainMoves, EmdIcons.ambulance, () => context.open('chMove')),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([
              EmdEmpty(w.chainNone, obj: Obj.hospital, action: w.chainStart, onAction: () => context.open('chNew')),
            ]),
          ];
        }
        final now = all.where((b) => b.id == picked).firstOrNull ?? all.where((b) => b.news).firstOrNull ?? all.first;
        return [
          Pane([
            EmdFacts([
              ('${all.fold(0, (a, b) => a + b.visits)}', w.chainVisits),
              (context.say.rupees(all.fold(0, (a, b) => a + b.took)), w.chainTook),
              ('${all.where((b) => b.news).length}', w.chainNeeds),
            ]),
            const Gap.slab(),
            EmdTable<Branch>(
              rows: all,
              isOpen: context.wide ? (b) => b == now : null,
              onOpen: (b) => pick(b.id, 'chBranch'),
              columns: [
                EmdCol(w.chainBranch, (b) => EmdCell(b.name, strong: true)),
                EmdCol(w.chainVisitsHead, (b) => EmdCell('${b.visits}', end: true), end: true),
                EmdCol(
                  w.chainMoney,
                  (b) => EmdCell(context.say.rupees(b.took), end: true),
                  end: true,
                  flex: 2,
                  from: 620,
                ),
                EmdCol(
                  w.chainBeds,
                  (b) => EmdCell(b.beds == null ? '' : '${b.beds}%', end: true),
                  end: true,
                  from: 520,
                ),
                EmdCol(
                  w.chainCollected,
                  (b) => EmdCell('${b.collected}%', end: true, tone: b.late ? Tone.bad : Tone.plain),
                  end: true,
                ),
                EmdCol(w.chainFortnight, (b) => Center(child: EmdSpark(b.fortnight, lo: 85, hi: 100))),
              ],
              row: (b) => EmdRow(
                b.name,
                obj: b.beds == null ? Obj.stethoscope : Obj.hospital,
                sub: branchNews(context, b),
                subTone: b.news ? Tone.bad : Tone.muted,
                end: EmdSpark(b.fortnight, lo: 85, hi: 100),
                opens: true,
                onPressed: () => pick(b.id, 'chBranch'),
              ),
            ),
          ], flex: 3),
          Pane([BranchView(now.id)], flex: 2, phone: false, foot: [BranchAsk(now.id)]),
        ];
      },
    );
  }
}
