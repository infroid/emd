import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stay_controller.dart';
import 'widgets/stay_view.dart';

/// The ward round: my patients, who needs me first, what changed since the last time.
class DxRoundScreen extends ConsumerStatefulWidget {
  const DxRoundScreen({super.key});

  @override
  ConsumerState<DxRoundScreen> createState() => _DxRoundScreenState();
}

class _DxRoundScreenState extends ConsumerState<DxRoundScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.patientsRound,
      root: true,
      sub: 'Asha Hospital',
      value: ref.watch(staysProvider),
      retry: () => ref.invalidate(staysProvider),
      numbers: (all) => [
        ('${all.length}', w.patientsBeds),
        ('${all.where((s) => s.seen).length}', w.patientsSeen),
        ('${all.where((s) => s.leaving).length}', w.patientsLeaving),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.patientsNoBeds, obj: Obj.bed)]),
          ];
        }
        final open = all.where((s) => s.bed == picked).firstOrNull ?? all.first;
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
                    end: s.seen ? const EmdTick(on: true) : null,
                    opens: !s.seen,
                    onPressed: () => pick(s.bed, 'dxStay'),
                  ),
              ],
            ),
          ], width: 380),
          Pane([StayView(open.bed)], phone: false, foot: [StayActs(open.bed)]),
        ];
      },
    );
  }
}
