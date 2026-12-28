import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'counter_controller.dart';
import 'stock_controller.dart';
import 'widgets/dispense_view.dart';

/// Who stands at the counter, and whose prescription comes next?
class PmQueueScreen extends ConsumerStatefulWidget {
  const PmQueueScreen({super.key});

  @override
  ConsumerState<PmQueueScreen> createState() => _PmQueueScreenState();
}

class _PmQueueScreenState extends ConsumerState<PmQueueScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words, asks = ref.watch(wardAsksProvider).value?.where((a) => !a.sent).length ?? 0;
    return CarePage(
      w.pharmacyCounter,
      root: true,
      sub: 'Asha Pharmacy',
      value: ref.watch(counterProvider),
      retry: () => ref.invalidate(counterProvider),
      acts: [
        Act(asks == 0 ? w.pharmacyWards : w.pharmacyWardsAsk(asks), EmdIcons.hospital, () => context.open('pmWard')),
        Act(w.pharmacyScanRx, EmdIcons.qrCodeScan, () => pick('A9', 'pmDispense')),
      ],
      panes: (context, all) {
        final wait = [
          for (final v in all)
            if (!v.given) v,
        ];
        if (wait.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNobody, obj: Obj.pillbottle)]),
          ];
        }
        final now = wait.where((v) => v.token == picked).firstOrNull ?? wait.first;
        return [
          Pane([
            const Center(child: EmdObject(Obj.pillbottle, size: 92)),
            const Gap(),
            EmdSlab(
              children: [
                for (final v in wait)
                  EmdRow(
                    v.name,
                    lead: EmdAvatar(v.token),
                    sub: w.pharmacyLines(v.lines.length),
                    value: w.pharmacyMin(v.waits),
                    opens: true,
                    onPressed: () => pick(v.token, 'pmDispense'),
                  ),
              ],
            ),
          ], width: 340),
          Pane([DispenseView(now.token)], phone: false, foot: [DispenseActs(now.token)]),
        ];
      },
    );
  }
}
