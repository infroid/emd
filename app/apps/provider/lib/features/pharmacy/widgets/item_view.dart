import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../stock_controller.dart';

/// One medicine on the shelf, batch by batch, the one that ends first on top.
class ItemView extends ConsumerStatefulWidget {
  const ItemView(this.id, {super.key});
  final String id;

  @override
  ConsumerState<ItemView> createState() => _ItemViewState();
}

class _ItemViewState extends ConsumerState<ItemView> with Busy {
  Future<void> _hold(StockItem s, Batch b) async {
    final w = context.words;
    final sure = await context.sure(w.pharmacyHoldSure(b.no), sub: w.pharmacyHoldWhat, action: w.pharmacyHold);
    if (!sure || !await attempt(() => ref.read(stockProvider.notifier).hold(s.id, b.no)) || !mounted) return;
    context.toast(w.pharmacyIsHeld(b.no));
  }

  Future<void> _order(StockItem s) async {
    if (!await attempt(() => ref.read(stockProvider.notifier).order([s.id])) || !mounted) return;
    context.toast(context.words.pharmacyOrdered(1));
  }

  /// "4 less, Broken strip, Vaishali More": only when the last count did not fit.
  static String? _count(AppWords w, ShelfCount? c) => c == null || c.gap == 0
      ? null
      : [
          c.gap < 0 ? w.pharmacyCountLess(-c.gap) : w.pharmacyCountMore(c.gap),
          if (c.why case final why?) w.pharmacyGapReason(why),
          c.by,
        ].join(', ');

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(stockProvider).requireValue.where((s) => s.id == widget.id).firstOrNull;
    if (s == null) return EmdEmpty(w.pharmacyNoStock, obj: Obj.box);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.pillbottle, size: 92)),
        const Gap(),
        Words.title(s.name, center: true),
        Words.small(w.pharmacyShelf(s.shelf), center: true),
        const Gap(),
        EmdFacts([
          ('${s.have}', w.pharmacyOnShelf),
          (context.say.number(s.aDay, decimals: 1), w.pharmacyADay),
          (s.days > 90 ? '90+' : '${s.days}', w.pharmacyDays),
        ]),
        const Gap.slab(),
        if (s.batches.isNotEmpty)
          EmdSlab(
            children: [
              for (final b in s.batches)
                EmdRow(
                  b.no,
                  sub: [b.held ? w.pharmacyHeldBack : w.pharmacyEnds(b.ends), ?_count(w, b.counted)].join(', '),
                  subTone: b.held
                      ? Tone.bad
                      : b.months <= 2
                      ? Tone.warn
                      : Tone.muted,
                  value: '${b.have}',
                  onPressed: b.held || busy ? null : () => _hold(s, b),
                ),
            ],
          ),
        const Gap.slab(),
        if (s.ordered > 0)
          EmdStateLine(w.pharmacyOnItsWay(s.ordered), icon: EmdIcons.truckFront, tone: Tone.act)
        else
          EmdButton.secondary(
            w.pharmacyOrderMonth,
            icon: EmdIcons.plus,
            wide: true,
            onPressed: busy ? null : () => _order(s),
          ),
      ],
    );
  }
}
