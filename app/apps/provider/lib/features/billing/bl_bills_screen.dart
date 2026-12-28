import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/rupees.dart';
import 'bills_controller.dart';
import 'widgets/bill_view.dart';

/// Who still owes, on top. Then who has paid.
class BlBillsScreen extends ConsumerStatefulWidget {
  const BlBillsScreen({super.key});

  @override
  ConsumerState<BlBillsScreen> createState() => _BlBillsScreenState();
}

class _BlBillsScreenState extends ConsumerState<BlBillsScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.billingBills,
      root: true,
      value: ref.watch(billsProvider),
      retry: () => ref.invalidate(billsProvider),
      numbers: (all) => [
        (context.say.rupees(all.fold(0, (a, b) => a + b.paid)), w.billingIn),
        (context.say.rupees(all.fold(0, (a, b) => a + b.due)), w.billingDue),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.billingNone, obj: Obj.receipt)]),
          ];
        }
        final owe = [
              for (final b in all)
                if (b.due > 0) b,
            ],
            done = [
              for (final b in all)
                if (b.due <= 0) b,
            ];
        final now = all.where((b) => b.no == picked).firstOrNull ?? owe.firstOrNull ?? all.first;
        return [
          Pane([
            if (owe.isEmpty) EmdEmpty(w.billingAllPaid, obj: Obj.tick) else _list(context, owe),
            if (done.isNotEmpty) ...[EmdSection(w.billingPaid), _list(context, done)],
          ], width: 360),
          Pane([BillView(now.no)], phone: false, foot: [BillPay(now.no)]),
        ];
      },
    );
  }

  Widget _list(BuildContext context, List<Bill> bills) => EmdSlab(
    children: [
      for (final b in bills)
        EmdRow(
          b.name,
          lead: PatientFace(b.name),
          sub: b.at,
          value: context.say.rupees(b.due > 0 ? b.due : b.total),
          valueTone: b.due > 0 ? Tone.warn : Tone.muted,
          opens: true,
          onPressed: () => pick(b.no, 'blBill'),
        ),
    ],
  );
}
