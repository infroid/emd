import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'stock_controller.dart';
import 'widgets/item_view.dart';

enum _Show { low, ending, all }

/// What runs out, and what expires before it is sold?
class PmStockScreen extends ConsumerStatefulWidget {
  const PmStockScreen({super.key});

  @override
  ConsumerState<PmStockScreen> createState() => _PmStockScreenState();
}

class _PmStockScreenState extends ConsumerState<PmStockScreen> with Picks, Busy {
  _Show _show = _Show.low;

  Future<void> _order(List<StockItem> items) async {
    final done = await attempt(() => ref.read(stockProvider.notifier).order([for (final s in items) s.id]));
    if (done && mounted) context.toast(context.words.pharmacyOrdered(items.length));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.pharmacyStock,
      root: true,
      value: ref.watch(stockProvider),
      retry: () => ref.invalidate(stockProvider),
      acts: [Act(w.pharmacyCount, EmdIcons.clipboardCheck, () => context.open('pmCount'))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoStock, obj: Obj.box)]),
          ];
        }
        final low = [
              for (final s in all)
                if (s.low) s,
            ],
            ending = [
              for (final s in all)
                if (s.ending) s,
            ];
        final shown = switch (_show) {
          _Show.low => low,
          _Show.ending => ending,
          _Show.all => all,
        };
        final toOrder = [
          for (final s in low)
            if (s.ordered == 0) s,
        ];
        final now = all.where((s) => s.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane(
            [
              EmdSeg(
                label: w.pharmacyShow,
                options: [
                  (_Show.low, w.pharmacyLow(low.length)),
                  (_Show.ending, w.pharmacyEnding(ending.length)),
                  (_Show.all, w.pharmacyAll),
                ],
                chosen: _show,
                onChanged: (s) => setState(() => _show = s),
              ),
              const Gap(),
              if (shown.isEmpty)
                EmdEmpty(w.pharmacyAllGood, obj: Obj.tick)
              else
                EmdSlab(children: [for (final s in shown) _row(context, s)]),
            ],
            flex: 3,
            foot: [
              if (_show == _Show.low && toOrder.isNotEmpty)
                EmdButton(w.pharmacyOrder(toOrder.length), wide: true, onPressed: busy ? null : () => _order(toOrder)),
            ],
          ),
          Pane([ItemView(now.id)], flex: 2, phone: false),
        ];
      },
    );
  }

  Widget _row(BuildContext context, StockItem s) {
    final w = context.words, ends = s.batches.where((b) => !b.held).firstOrNull;
    return EmdRow(
      s.name,
      lead: EmdAvatar(s.shelf.length > 2 ? '' : s.shelf, icon: s.shelf.length > 2 ? EmdIcons.thermometerHalf : null),
      sub: s.ordered > 0
          ? w.pharmacyOnItsWay(s.ordered)
          : _show == _Show.ending && ends != null
          ? w.pharmacyEnds(ends.ends)
          : s.have == 0
          ? w.pharmacyOut
          : w.pharmacyHave(s.have),
      subTone: s.ordered > 0
          ? Tone.act
          : s.have == 0
          ? Tone.bad
          : Tone.muted,
      value: _show == _Show.ending ? null : (s.days > 90 ? '90+' : '${s.days}'),
      unit: _show == _Show.ending ? null : w.pharmacyDays,
      valueTone: s.low ? Tone.warn : Tone.plain,
      opens: true,
      onPressed: () => pick(s.id, 'pmItem'),
    );
  }
}
