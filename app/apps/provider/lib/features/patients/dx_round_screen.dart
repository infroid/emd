import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/on_call.dart';
import '../../shared/stays.dart';
import 'ended_stays.dart';
import 'widgets/stay_view.dart';

/// The ward round: my patients, who needs me first, what changed since the last time.
class DxRoundScreen extends ConsumerStatefulWidget {
  const DxRoundScreen({super.key});

  @override
  ConsumerState<DxRoundScreen> createState() => _DxRoundScreenState();
}

class _DxRoundScreenState extends ConsumerState<DxRoundScreen> with Picks {
  Stay? _open(List<Stay>? all) => all?.where((s) => s.bed == picked).firstOrNull ?? all?.firstOrNull;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.patientsRound,
      root: true,
      sub: 'Asha Hospital',
      acts: [
        if (_open(ref.watch(roundProvider).value) case final s? when context.wide)
          Act(w.patientsNext, EmdIcons.arrowRight, () => context.open('dxNext', {'id': s.bed})),
        Act(w.patientsOperations, EmdIcons.scissors, () => context.open('dxOperations')),
      ],
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(roundProvider),
      numbers: (all) => [
        ('${all.length}', w.patientsBeds),
        ('${all.where((s) => s.seen).length}', w.patientsSeen),
        ('${all.where((s) => s.leaving).length}', w.patientsLeaving),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.patientsNoBeds, obj: Obj.bed), const EndedRows()]),
          ];
        }
        final open = _open(all)!;
        return [
          Pane([
            EmdDayBar([
              for (final s in all)
                s.seen
                    ? BarPart.done
                    : s.watch
                    ? BarPart.bad
                    : BarPart.waiting,
            ], label: w.patientsBarSay(all.where((s) => s.seen).length, all.length)),
            const Gap.slab(),
            EmdSlab(
              children: [
                for (final s in all)
                  EmdRow(
                    '${s.name}, ${s.age}',
                    lead: EmdAvatar(s.bed),
                    sub: s.news ?? s.why,
                    subTone: s.watch ? Tone.bad : (s.leaving ? Tone.act : Tone.muted),
                    // on a computer the tick says which one is open
                    end: !s.seen ? null : (context.wide ? EmdStatus(w.patientsSeenDone) : const EmdTick(on: true)),
                    opens: !s.seen && !context.wide,
                    picked: context.wide ? s.bed == open.bed : null,
                    onPressed: () => pick(s.bed, 'dxStay'),
                  ),
              ],
            ),
            const EndedRows(),
            const OnCallRow(),
          ], width: 380),
          Pane(
            [
              EmdRow('${open.name}, ${open.age}', lead: EmdAvatar(open.bed), sub: w.patientsBed(open.bed)),
              const Gap(),
              StayView(open.bed),
            ],
            phone: false,
            foot: [StayActs(open.bed)],
          ),
        ];
      },
    );
  }
}
