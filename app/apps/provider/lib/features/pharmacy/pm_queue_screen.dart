import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/money_sheets.dart';
import '../../shared/owner_asks.dart';
import 'counter_controller.dart';
import 'wards_controller.dart';
import 'widgets/dispense_view.dart';
import 'widgets/return_sheet.dart';

/// Who stands at the counter, and whose prescription comes next?
class PmQueueScreen extends ConsumerStatefulWidget {
  const PmQueueScreen({super.key});

  @override
  ConsumerState<PmQueueScreen> createState() => _PmQueueScreenState();
}

class _PmQueueScreenState extends ConsumerState<PmQueueScreen> with Picks {
  /// Something comes back: only a sealed box of a sale that is in the book. It does not go to the shelf again, and the owner says yes to
  /// the money. For a lawyer and a pharmacist to confirm.
  Future<void> _takeBack() async {
    final w = context.words, today = context.say.now.indiaDay;
    final book = await ref.read(moneyProvider(Firm.hospital).future);
    if (!mounted) return;
    final sales = [
      for (final t in book.between(today.add(-7), today))
        if (t.part == Part.pharmacy && t.rupees > 0) t,
    ];
    final sale = await context.sheet<Taking>((_) => ReturnSheet(sales));
    if (sale == null || !mounted) return;
    final sum = await context.sheet<int>(
      (_) => GiveBackSheet(who: sale.who, no: sale.no, what: w.pharmacyReturn, paid: sale.rupees, way: sale.way),
    );
    if (sum != null && mounted) context.toast(w.backAsked);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(moneyProvider(Firm.hospital))
      ..watch(asksProvider(Firm.hospital));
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
        Act(w.pharmacySale, EmdIcons.bag, () => context.open('pmSale')),
        Act(w.pharmacyPaper, EmdIcons.fileMedical, () => context.open('pmPaper')),
        Act(w.pharmacyBills, EmdIcons.receipt, () => context.open('pmBills')),
        Act(w.pharmacyReturn, EmdIcons.arrowCounterclockwise, _takeBack),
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
                    // a packed refill waits for the patient, not the patient for it
                    value: v.refill == null ? w.pharmacyMin(v.waits) : w.pharmacyPackedShort,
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
