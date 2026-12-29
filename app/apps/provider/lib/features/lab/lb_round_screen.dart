import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'round_controller.dart';
import 'widgets/collect_card.dart';

/// The way with the box: to whom next, in the ward and at home.
class LbRoundScreen extends ConsumerStatefulWidget {
  const LbRoundScreen({super.key});

  @override
  ConsumerState<LbRoundScreen> createState() => _LbRoundScreenState();
}

class _LbRoundScreenState extends ConsumerState<LbRoundScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labRound,
      root: true,
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(roundProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.labNoRound, obj: Obj.scooter)]),
          ];
        }
        final next = all.where((c) => !c.isDone).firstOrNull;
        final now = all.where((c) => c.id == picked).firstOrNull ?? next ?? all.first;
        return [
          Pane([
            EmdDayBar([
              for (final c in all)
                c.isDone
                    ? BarPart.done
                    : c == next
                    ? BarPart.now
                    : BarPart.waiting,
            ], label: w.labRoundSay(all.where((c) => c.isDone).length, all.length)),
            const Gap.slab(),
            EmdSlab(
              children: [
                for (final c in all)
                  EmdRow(
                    c.name,
                    lead: c.id.startsWith('h') ? const EmdAvatar('', icon: EmdIcons.house) : EmdAvatar(c.id),
                    sub: c.place,
                    when: c.isDone ? null : context.say.clock(c.at),
                    end: c.isDone ? const EmdTick(on: true) : null,
                    onPressed: () => pick(c.id, 'lbCollect'),
                  ),
              ],
            ),
            const Gap(),
            EmdStateLine(w.labBox, icon: EmdIcons.boxSeam),
          ], width: 400),
          Pane([CollectCard(now.id)], phone: false),
        ];
      },
    );
  }
}
