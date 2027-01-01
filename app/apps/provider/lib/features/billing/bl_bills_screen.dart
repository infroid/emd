import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/bills.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/rupees.dart';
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
      acts: [Act(w.billingNew, EmdIcons.plusLg, () => context.open('blNew'))],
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
        if (context.wide) {
          return [
            Pane([
              _table(context, [...owe, ...done], now),
            ], flex: 3),
            Pane([BillView(now.no)], flex: 2, foot: [BillPay(now.no)]),
          ];
        }
        return [
          Pane([
            if (owe.isEmpty) EmdEmpty(w.billingAllPaid, obj: Obj.tick) else _list(context, owe),
            if (done.isNotEmpty) ...[EmdSection(w.billingPaid), _list(context, done)],
          ]),
        ];
      },
    );
  }

  /// On a computer, with the bill beside it.
  Widget _table(BuildContext context, List<Bill> bills, Bill now) {
    final w = context.words;
    String money(int r) => context.say.rupees(r);
    return EmdTable<Bill>(
      rows: bills,
      isOpen: (b) => b == now,
      onOpen: (b) => pick(b.no, 'blBill'),
      columns: [
        EmdCol(w.billingNo, (b) => EmdCell(b.no, strong: true), by: (b) => b.no),
        EmdCol(w.billingWho, (b) => EmdCell(b.name), flex: 2, by: (b) => b.name),
        EmdCol(w.billingAt, (b) => EmdCell(context.say.time(b.at)), from: 700, by: (b) => b.at),
        EmdCol(w.billingTotal, (b) => EmdCell(money(b.total), end: true), end: true, by: (b) => b.total),
        EmdCol(
          w.tillDue,
          (b) => EmdCell(b.due > 0 ? money(b.due) : w.billingPaid, end: true, tone: b.due > 0 ? Tone.warn : Tone.muted),
          end: true,
          by: (b) => b.due,
        ),
      ],
      row: (b) => EmdRow(b.name),
    );
  }

  Widget _list(BuildContext context, List<Bill> bills) => EmdSlab(
    children: [
      for (final b in bills)
        EmdRow(
          b.name,
          lead: PatientFace(b.name),
          sub: context.say.time(b.at),
          value: context.say.rupees(b.due > 0 ? b.due : b.total),
          valueTone: b.due > 0 ? Tone.warn : Tone.muted,
          opens: true,
          onPressed: () => pick(b.no, 'blBill'),
        ),
    ],
  );
}
