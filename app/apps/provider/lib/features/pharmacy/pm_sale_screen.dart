import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'bills_controller.dart';
import 'stock_controller.dart';
import 'widgets/till_sheet.dart';

/// Sells simple things without a prescription. Everything else is not on this page at all.
class PmSaleScreen extends ConsumerStatefulWidget {
  const PmSaleScreen({super.key});

  @override
  ConsumerState<PmSaleScreen> createState() => _PmSaleScreenState();
}

class _PmSaleScreenState extends ConsumerState<PmSaleScreen> with Busy {
  final _count = <String, int>{};
  String _typed = '';

  double _sum(List<StockItem> all) => all.fold(0, (n, s) => n + s.price * (_count[s.id] ?? 0));

  Future<void> _sell(List<StockItem> all) async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, sum = _sum(all).round();
    final way = await context.sheet<PayWay>((_) => TillSheet(sum));
    if (way == null || !mounted) return;
    var bill = '';
    final ok = await attempt(() async {
      final lines = <BilledMedicine>[];
      for (final s in all) {
        final n = _count[s.id] ?? 0;
        if (n == 0) continue;
        final from = s.take(n);
        lines.addAll(s.billed(from, (s.price * n).round()));
        await ref.read(stockProvider.notifier).use(s.name, from);
      }
      bill = await ref.read(medicineBillsProvider.notifier).add('', lines, way, by: by, what: w.pharmacyWalkIn);
    });
    if (!ok || !mounted) return;
    context
      ..toast(w.pharmacySold)
      ..swap('pmBill', {'id': bill});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref
      ..watch(moneyProvider(Firm.hospital))
      ..watch(medicineBillsProvider);
    return CarePage(
      w.pharmacySale,
      value: ref.watch(stockProvider),
      retry: () => ref.invalidate(stockProvider),
      panes: (context, stock) {
        final free = [
          for (final s in stock)
            if (s.free) s,
        ];
        final shown = [
          for (final s in free)
            if (s.name.toLowerCase().contains(_typed.trim().toLowerCase())) s,
        ];
        final sum = _sum(free);
        return [
          Pane(
            [
              EmdSearch(w.pharmacySaleHint, onChanged: (t) => setState(() => _typed = t)),
              const Gap(),
              if (shown.isEmpty)
                EmdEmpty(w.pharmacyNeedsRx, obj: Obj.report, words: w.pharmacyNeedsRxWhat)
              else
                EmdSlab(
                  children: [
                    for (final s in shown)
                      EmdRow(
                        s.name,
                        // the two keys need the room on a phone, so the picture goes once something is taken
                        obj: !context.wide && (_count[s.id] ?? 0) > 0 ? null : s.obj,
                        sub: s.have == 0 ? w.pharmacyOut : w.pharmacyEach(context.say.rupees(s.price.round())),
                        subTone: s.have == 0 ? Tone.warn : Tone.muted,
                        end: s.have == 0
                            ? null
                            : (_count[s.id] ?? 0) == 0
                            ? EmdKey(
                                EmdIcons.plusLg,
                                kind: KeyKind.flat,
                                label: '${w.pharmacyMore}, ${s.name}',
                                onPressed: () => setState(() => _count[s.id] = 1),
                              )
                            : EmdStepper(
                                value: _count[s.id] ?? 0,
                                max: s.have.clamp(0, 50),
                                less: '${w.pharmacyFewer}, ${s.name}',
                                more: '${w.pharmacyMore}, ${s.name}',
                                onChanged: (n) => setState(() => _count[s.id] = n.toInt()),
                              ),
                      ),
                  ],
                ),
              const Gap(),
              Words.small(w.pharmacyOnlySimple, center: true),
            ],
            foot: [
              EmdButton(
                w.pharmacyTake(context.say.rupees(sum.round())),
                onPressed: busy || sum == 0 ? null : () => _sell(free),
              ),
            ],
          ),
        ];
      },
    );
  }
}
