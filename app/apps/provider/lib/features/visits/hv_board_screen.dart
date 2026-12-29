import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'area_controller.dart';

/// The desk hands out the visits at home: which ones nobody has yet, and who is where on the round.
class HvBoardScreen extends ConsumerStatefulWidget {
  const HvBoardScreen({super.key});

  @override
  ConsumerState<HvBoardScreen> createState() => _HvBoardScreenState();
}

class _HvBoardScreenState extends ConsumerState<HvBoardScreen> with Busy {
  Future<void> _give(HomeOpen visit, List<OnRoad> team) async {
    final w = context.words;
    final who = await context.askOne(
      w.visitsWhoGoes,
      [...team.where((t) => HomeBoardDesk.fits(t, visit))],
      say: (t) => t.name,
      sub: (t) => w.visitsCount(t.all - t.done),
    );
    if (who == null || !mounted) return;
    if (!await attempt(() => ref.read(homeBoardProvider.notifier).give(visit, who)) || !mounted) return;
    context.toast(w.visitsGivenTo(who.name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.visitsBoard,
      value: ref.watch(homeBoardProvider),
      retry: () => ref.invalidate(homeBoardProvider),
      acts: [Act(w.visitsNew, EmdIcons.plusLg, () => context.open('hvNew'), main: true)],
      panes: (context, b) => [
        Pane([
          if (b.open.isEmpty)
            EmdEmpty(w.visitsAllGiven, obj: Obj.scooter)
          else ...[
            EmdSection(w.visitsNobodyYet, first: true),
            EmdSlab(
              children: [
                for (final v in b.open)
                  EmdRow(
                    v.name,
                    obj: v.work.obj,
                    sub: '${context.say.clock(v.at)}, ${v.area}',
                    end: EmdButton.secondary(
                      w.visitsGive,
                      small: true,
                      label: w.visitsGiveSay(v.name),
                      onPressed: busy ? null : () => _give(v, b.team),
                    ),
                  ),
              ],
            ),
          ],
        ]),
        Pane([
          EmdSection(w.visitsTeam),
          EmdSlab(
            children: [
              for (final t in b.team)
                EmdRow(
                  shortName(t.name),
                  lead: PatientFace(t.name),
                  sub: w.visitsState(t.step.name),
                  value: '${t.done}/${t.all}',
                ),
            ],
          ),
        ]),
      ],
    );
  }
}
