import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/claims.dart';
import '../../shared/rupees.dart';
import 'widgets/claim_view.dart';

/// The claims that wait for us on top. The others wait for the insurer.
class BlClaimsScreen extends ConsumerStatefulWidget {
  const BlClaimsScreen({super.key});

  @override
  ConsumerState<BlClaimsScreen> createState() => _BlClaimsScreenState();
}

class _BlClaimsScreenState extends ConsumerState<BlClaimsScreen> with Picks {
  bool _mine = true;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.billingClaims,
      root: true,
      value: ref.watch(claimsProvider),
      retry: () => ref.invalidate(claimsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.billingNoClaims, obj: Obj.insurance)]),
          ];
        }
        final mine = [
              for (final c in all)
                if (c.mine) c,
            ],
            theirs = [
              for (final c in all)
                if (!c.mine) c,
            ];
        final shown = _mine ? mine : theirs;
        final now = all.where((c) => c.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane([
            EmdSeg(
              label: w.billingShow,
              options: [(true, w.billingMine(mine.length)), (false, w.billingTheirs(theirs.length))],
              chosen: _mine,
              onChanged: (m) => setState(() => _mine = m),
            ),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.billingNoClaims, obj: Obj.tick)
            else
              EmdTable<Claim>(
                rows: shown,
                isOpen: context.wide ? (c) => c == now : null,
                onOpen: (c) => pick(c.id, 'blClaim'),
                columns: [
                  EmdCol(w.billingWho, (c) => EmdCell(c.name, strong: true), by: (c) => c.name),
                  EmdCol(w.billingPayer, (c) => EmdCell(c.payer), from: 560, by: (c) => c.payer),
                  EmdCol(
                    w.billingSum,
                    (c) => EmdCell(context.say.rupees(c.rupees), end: true),
                    end: true,
                    by: (c) => c.rupees,
                  ),
                  EmdCol(w.billingSteps, ClaimWay.new, by: (c) => c.stage.index),
                  EmdCol(w.billingNext, (c) => EmdCell(claimNews(context, c), tone: claimTone(c)), flex: 3),
                ],
                row: (c) => EmdRow(
                  c.name,
                  sub: claimNews(context, c),
                  subTone: claimTone(c),
                  under: [const Gap(), ClaimWay(c)],
                  value: context.say.rupees(c.rupees),
                  opens: true,
                  onPressed: () => pick(c.id, 'blClaim'),
                ),
              ),
          ], flex: 3),
          Pane([ClaimView(now.id)], flex: 2, phone: false, foot: [ClaimAct(now.id)]),
        ];
      },
    );
  }
}
