import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'bills_controller.dart';
import 'widgets/bill_view.dart';

/// Every bill for medicines. By name, number or batch: when a batch is called back, this finds who has it.
class PmBillsScreen extends ConsumerStatefulWidget {
  const PmBillsScreen({super.key});

  @override
  ConsumerState<PmBillsScreen> createState() => _PmBillsScreenState();
}

class _PmBillsScreenState extends ConsumerState<PmBillsScreen> with Picks {
  String _typed = '';

  bool _fits(MedicineBill b) {
    final t = _typed.trim().toLowerCase();
    return [
      b.who,
      b.no,
      for (final l in b.lines) ...[l.name, l.batch],
    ].any((s) => s.toLowerCase().contains(t));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.pharmacyBills,
      value: ref.watch(medicineBillsProvider),
      retry: () => ref.invalidate(medicineBillsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoBills, obj: Obj.receipt)]),
          ];
        }
        final shown = all.where(_fits).toList();
        final now = shown.where((b) => b.no == picked).firstOrNull ?? shown.firstOrNull;
        return [
          Pane([
            const Center(child: EmdObject(Obj.receipt, size: 92)),
            const Gap(),
            EmdSearch(w.pharmacyBillsHint, onChanged: (t) => setState(() => _typed = t)),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.pharmacyNoBills, obj: Obj.receipt)
            else
              EmdSlab(
                children: [
                  for (final b in shown)
                    EmdRow(
                      b.who.isEmpty ? w.pharmacyWalkIn : b.who,
                      sub: '${b.no}, ${context.say.time(b.at)}',
                      value: context.say.rupees(b.sum),
                      opens: true,
                      onPressed: () => pick(b.no, 'pmBill'),
                    ),
                ],
              ),
          ], width: 340),
          if (now != null) Pane([MedicineBillView(now.no)], phone: false, foot: const [MedicineBillActs()]),
        ];
      },
    );
  }
}
