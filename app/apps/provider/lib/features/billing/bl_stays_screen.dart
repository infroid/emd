import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/bills.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'widgets/stay_view.dart';

/// Whose bill on the ward comes close to what is approved or paid ahead? The closest first.
class BlStaysScreen extends ConsumerStatefulWidget {
  const BlStaysScreen({super.key});

  @override
  ConsumerState<BlStaysScreen> createState() => _BlStaysScreenState();
}

class _BlStaysScreenState extends ConsumerState<BlStaysScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.billingStays,
      root: true,
      value: ref.watch(staysProvider),
      retry: () => ref.invalidate(staysProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.billingNoStays, obj: Obj.bed)]),
          ];
        }
        final sorted = [...all]..sort((a, b) => b.used.compareTo(a.used));
        final now = all.where((s) => s.bed == picked).firstOrNull ?? sorted.first;
        return [
          Pane([
            EmdTable<StayBill>(
              rows: sorted,
              isOpen: context.wide ? (s) => s == now : null,
              onOpen: (s) => pick(s.bed, 'blStay'),
              columns: [
                EmdCol(w.billingBed, (s) => EmdCell(s.bed, strong: true), flex: 1, by: (s) => s.bed),
                EmdCol(w.billingWho, (s) => EmdCell(s.name), by: (s) => s.name),
                EmdCol(w.billingPayer, (s) => EmdCell(s.payer ?? w.billingFamily), by: (s) => s.payer ?? ''),
                EmdCol(
                  w.billingSoFar,
                  (s) => EmdCell(context.say.rupees(s.sum), end: true),
                  end: true,
                  by: (s) => s.sum,
                ),
                EmdCol(w.billingUsed, UsedBar.new, by: (s) => s.used),
              ],
              row: (s) => EmdRow(
                s.name,
                lead: EmdAvatar(s.bed),
                sub: s.payer ?? w.billingFamily,
                under: [const Gap(), UsedBar(s)],
                value: context.say.rupees(s.sum),
                opens: true,
                onPressed: () => pick(s.bed, 'blStay'),
              ),
            ),
          ], flex: 3),
          Pane([StayView(now.bed)], flex: 2, phone: false, foot: [StayAsk(now.bed)]),
        ];
      },
    );
  }
}
